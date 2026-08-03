package com.jarvis.assistant.jarvis

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.SearchManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.MediaStore
import android.util.Base64
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.io.BufferedReader
import java.io.InputStreamReader
import java.net.HttpURLConnection
import java.net.URL
import java.net.URLEncoder
import java.security.MessageDigest
import java.security.SecureRandom

class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.jarvis.assistant/intent"
    private val CLIENT_ID = "5b1abe1e02b242c1b798a52df3303024"
    private val REDIRECT_URI = "jarvis://spotify-callback"
    private val PREFS_NAME = "jarvis_spotify"
    private val KEY_ACCESS_TOKEN = "access_token"
    private val KEY_TOKEN_EXPIRY = "token_expiry"
    private val KEY_CODE_VERIFIER = "pkce_code_verifier"
    private val KEY_REFRESH_TOKEN = "refresh_token"

    private var pendingLoginResult: MethodChannel.Result? = null
    private var intentChannel: MethodChannel? = null

    private val prefs: SharedPreferences by lazy {
        getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleSpotifyCallback(intent)
        handleDebugSimulateVoice(intent)
    }

    // ─── Debug-only test hook ──────────────────────────────────────────────
    // Lets `adb shell am start -a android.intent.action.VIEW -d
    // "jarvis://simulate-voice?text=..."` feed text into the exact same
    // pipeline a real finished speech-recognition result would, so voice
    // command behavior can be verified on a real device without a physical
    // tap or spoken audio. Stripped out of release builds.
    private fun handleDebugSimulateVoice(intent: Intent) {
        if (!BuildConfig.DEBUG) return
        val data = intent.data ?: return
        if (data.scheme != "jarvis" || data.host != "simulate-voice") return
        val text = data.getQueryParameter("text") ?: return
        Log.d("JARVIS", "[DEBUG] Simulating voice command: \"$text\"")
        intentChannel?.invokeMethod("simulateVoiceCommand", mapOf("text" to text))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        intentChannel = channel
        channel
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playSpotifyQuery" -> {
                        val query = call.argument<String>("query") ?: ""
                        val artist = call.argument<String>("artist")
                        val track = call.argument<String>("track")
                        playSpotifyQuerySmart(query, artist, track, result)
                    }
                    "openAppPackage" -> {
                        val packageName = call.argument<String>("packageName") ?: ""
                        result.success(openAppPackage(packageName))
                    }
                    "spotifyLogin" -> {
                        pendingLoginResult = result
                        triggerPkceLogin()
                    }
                    "hasSpotifyToken" -> {
                        // Connected as long as we hold a refresh token — the access token
                        // itself is refreshed silently in the background when it expires.
                        result.success(getValidToken() != null || prefs.getString(KEY_REFRESH_TOKEN, null) != null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // ─── PKCE Token Management ────────────────────────────────────────────────

    private fun getValidToken(): String? {
        val token = prefs.getString(KEY_ACCESS_TOKEN, null) ?: return null
        val expiry = prefs.getLong(KEY_TOKEN_EXPIRY, 0L)
        return if (System.currentTimeMillis() < expiry - 30_000) token else null
    }

    private fun saveToken(token: String, expiresIn: Int, refreshToken: String? = null) {
        val editor = prefs.edit()
            .putString(KEY_ACCESS_TOKEN, token)
            .putLong(KEY_TOKEN_EXPIRY, System.currentTimeMillis() + expiresIn * 1000L)
        // Spotify doesn't always rotate the refresh token on refresh calls — only
        // overwrite it when a new one is actually provided, so we never drop it.
        if (refreshToken != null) editor.putString(KEY_REFRESH_TOKEN, refreshToken)
        editor.apply()
        Log.d("JARVIS", "Token saved. Expires in ${expiresIn}s")
    }

    /// Exchanges the stored refresh token for a new access token. Returns the
    /// fresh access token on success, or null if the refresh token itself is
    /// no longer valid (rare — user revoked access), in which case the caller
    /// should fall back to intent-based playback rather than force a re-login.
    private fun refreshAccessToken(refreshToken: String): String? {
        return try {
            val url = URL("https://accounts.spotify.com/api/token")
            val conn = url.openConnection() as HttpURLConnection
            conn.requestMethod = "POST"
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
            conn.doOutput = true
            conn.connectTimeout = 8000
            conn.readTimeout = 8000

            val body = "grant_type=refresh_token" +
                "&refresh_token=${URLEncoder.encode(refreshToken, "UTF-8")}" +
                "&client_id=$CLIENT_ID"

            conn.outputStream.write(body.toByteArray(Charsets.UTF_8))
            conn.outputStream.flush()

            val responseCode = conn.responseCode
            val stream = if (responseCode in 200..299) conn.inputStream else conn.errorStream
            val response = BufferedReader(InputStreamReader(stream)).readText()
            conn.disconnect()

            if (responseCode !in 200..299) {
                Log.w("JARVIS", "Token refresh failed ($responseCode): $response")
                return null
            }

            val json = JSONObject(response)
            val newToken = json.getString("access_token")
            val expiresIn = json.getInt("expires_in")
            val newRefreshToken = if (json.has("refresh_token")) json.getString("refresh_token") else null
            saveToken(newToken, expiresIn, newRefreshToken)
            Log.d("JARVIS", "Access token refreshed silently.")
            newToken
        } catch (e: Exception) {
            Log.e("JARVIS", "Token refresh exception: ${e.message}", e)
            null
        }
    }

    // ─── PKCE Helpers ─────────────────────────────────────────────────────────

    private fun generateCodeVerifier(): String {
        val bytes = ByteArray(64)
        SecureRandom().nextBytes(bytes)
        return Base64.encodeToString(bytes, Base64.URL_SAFE or Base64.NO_WRAP or Base64.NO_PADDING)
    }

    private fun generateCodeChallenge(verifier: String): String {
        val digest = MessageDigest.getInstance("SHA-256")
        val hash = digest.digest(verifier.toByteArray(Charsets.US_ASCII))
        return Base64.encodeToString(hash, Base64.URL_SAFE or Base64.NO_WRAP or Base64.NO_PADDING)
    }

    // ─── PKCE OAuth Browser Login ─────────────────────────────────────────────

    private fun triggerPkceLogin() {
        val verifier = generateCodeVerifier()
        val challenge = generateCodeChallenge(verifier)

        // Save verifier to use later in token exchange
        prefs.edit().putString(KEY_CODE_VERIFIER, verifier).apply()

        val scopes = "streaming user-read-playback-state user-modify-playback-state user-read-currently-playing"
        val encodedScopes = URLEncoder.encode(scopes, "UTF-8")
        val encodedRedirect = URLEncoder.encode(REDIRECT_URI, "UTF-8")

        val authUrl = "https://accounts.spotify.com/authorize" +
            "?client_id=$CLIENT_ID" +
            "&response_type=code" +
            "&redirect_uri=$encodedRedirect" +
            "&code_challenge_method=S256" +
            "&code_challenge=$challenge" +
            "&scope=$encodedScopes"

        Log.d("JARVIS", "Opening PKCE auth URL in browser")

        val browserIntent = Intent(Intent.ACTION_VIEW, Uri.parse(authUrl)).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(browserIntent)
    }

    private fun handleSpotifyCallback(intent: Intent?) {
        val data = intent?.data ?: return
        if (data.scheme != "jarvis" || data.host != "spotify-callback") return

        val code = data.getQueryParameter("code")
        val error = data.getQueryParameter("error")

        if (error != null) {
            Log.e("JARVIS", "Spotify callback error: $error")
            pendingLoginResult?.success(false)
            pendingLoginResult = null
            return
        }

        if (code != null) {
            Log.d("JARVIS", "Got auth code, exchanging for token...")
            val verifier = prefs.getString(KEY_CODE_VERIFIER, null)
            if (verifier == null) {
                Log.e("JARVIS", "Code verifier missing!")
                pendingLoginResult?.success(false)
                pendingLoginResult = null
                return
            }

            Thread {
                val ok = exchangeCodeForToken(code, verifier)
                runOnUiThread {
                    pendingLoginResult?.success(ok)
                    pendingLoginResult = null
                    if (ok) Log.d("JARVIS", "PKCE login complete!")
                }
            }.start()
        }
    }

    private fun exchangeCodeForToken(code: String, verifier: String): Boolean {
        return try {
            val url = URL("https://accounts.spotify.com/api/token")
            val conn = url.openConnection() as HttpURLConnection
            conn.requestMethod = "POST"
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded")
            conn.doOutput = true
            conn.connectTimeout = 8000
            conn.readTimeout = 8000

            val body = "grant_type=authorization_code" +
                "&code=${URLEncoder.encode(code, "UTF-8")}" +
                "&redirect_uri=${URLEncoder.encode(REDIRECT_URI, "UTF-8")}" +
                "&client_id=$CLIENT_ID" +
                "&code_verifier=${URLEncoder.encode(verifier, "UTF-8")}"

            conn.outputStream.write(body.toByteArray(Charsets.UTF_8))
            conn.outputStream.flush()

            val responseCode = conn.responseCode
            val stream = if (responseCode in 200..299) conn.inputStream else conn.errorStream
            val response = BufferedReader(InputStreamReader(stream)).readText()
            conn.disconnect()

            Log.d("JARVIS", "Token exchange response ($responseCode): $response")

            if (responseCode in 200..299) {
                val json = JSONObject(response)
                val token = json.getString("access_token")
                val expiresIn = json.getInt("expires_in")
                val refreshToken = if (json.has("refresh_token")) json.getString("refresh_token") else null
                saveToken(token, expiresIn, refreshToken)
                true
            } else {
                Log.e("JARVIS", "Token exchange failed: $response")
                false
            }
        } catch (e: Exception) {
            Log.e("JARVIS", "Token exchange exception: ${e.message}", e)
            false
        }
    }

    // ─── Play Dispatcher ──────────────────────────────────────────────────────
    // Result is a status string, not a plain boolean, so the Dart side can tell
    // a *confirmed* autoplay ("played") apart from a best-effort app/search
    // launch ("opened_only") that still requires the user to tap play manually.

    private fun playSpotifyQuerySmart(query: String, artist: String?, track: String?, result: MethodChannel.Result) {
        if (query.isBlank()) { result.success("failed"); return }

        val cachedToken = getValidToken()
        if (cachedToken != null) {
            Log.d("JARVIS", "Web API play: '$query'")
            Thread {
                val status = playViaWebApi(cachedToken, query, artist, track)
                runOnUiThread { result.success(status) }
            }.start()
            return
        }

        // Access token expired/missing — try a silent refresh before ever asking
        // the user to reconnect. The user only has to log in once; after that the
        // refresh token keeps the connection alive indefinitely in the background.
        val refreshToken = prefs.getString(KEY_REFRESH_TOKEN, null)
        if (refreshToken != null) {
            Log.d("JARVIS", "Access token expired — refreshing silently for: '$query'")
            Thread {
                val refreshed = refreshAccessToken(refreshToken)
                val status = if (refreshed != null) {
                    playViaWebApi(refreshed, query, artist, track)
                } else {
                    Log.w("JARVIS", "Silent refresh failed — intent fallback for: '$query'")
                    playViaIntent(query)
                }
                runOnUiThread { result.success(status) }
            }.start()
            return
        }

        Log.d("JARVIS", "No token — intent fallback for: '$query'")
        result.success(playViaIntent(query))
    }

    // ─── Spotify Web API ──────────────────────────────────────────────────────

    private fun findActiveDeviceId(token: String): String? {
        return try {
            val dc = URL("https://api.spotify.com/v1/me/player/devices").openConnection() as HttpURLConnection
            dc.setRequestProperty("Authorization", "Bearer $token")
            dc.connectTimeout = 6000; dc.readTimeout = 6000
            val devicesJson = JSONObject(BufferedReader(InputStreamReader(dc.inputStream)).readText())
            dc.disconnect()
            val devices = devicesJson.getJSONArray("devices")
            if (devices.length() == 0) return null
            // Prefer the currently active device, otherwise take the first available one.
            for (i in 0 until devices.length()) {
                val d = devices.getJSONObject(i)
                if (d.optBoolean("is_active", false)) return d.getString("id")
            }
            devices.getJSONObject(0).getString("id")
        } catch (e: Exception) {
            Log.w("JARVIS", "Device list error: ${e.message}")
            null
        }
    }

    private fun playViaWebApi(token: String, query: String, artist: String? = null, track: String? = null): String {
        return try {
            // When the caller already knows the artist/song split (e.g. the user
            // typed/said "spotify - artist - song"), use Spotify's field-scoped
            // search syntax for a far more precise match than a freeform query.
            val searchTerm = if (!artist.isNullOrBlank() && !track.isNullOrBlank()) {
                "track:\"$track\" artist:\"$artist\""
            } else {
                query
            }
            val encoded = URLEncoder.encode(searchTerm, "UTF-8")
            val searchUrl = URL("https://api.spotify.com/v1/search?q=$encoded&type=track&limit=1&market=TR")
            val sc = searchUrl.openConnection() as HttpURLConnection
            sc.setRequestProperty("Authorization", "Bearer $token")
            sc.connectTimeout = 6000; sc.readTimeout = 6000
            val searchJson = JSONObject(BufferedReader(InputStreamReader(sc.inputStream)).readText())
            sc.disconnect()

            val items = searchJson.getJSONObject("tracks").getJSONArray("items")
            if (items.length() == 0) { Log.w("JARVIS", "No results for: $query"); return "failed" }

            val trackUri = items.getJSONObject(0).getString("uri")
            val trackName = items.getJSONObject(0).getString("name")
            Log.d("JARVIS", "Found: $trackName ($trackUri)")

            // Start playback, optionally targeting a specific device id.
            fun doPlay(deviceId: String?): Int {
                val urlStr = if (deviceId != null)
                    "https://api.spotify.com/v1/me/player/play?device_id=${URLEncoder.encode(deviceId, "UTF-8")}"
                else
                    "https://api.spotify.com/v1/me/player/play"
                val pc = URL(urlStr).openConnection() as HttpURLConnection
                pc.requestMethod = "PUT"
                pc.setRequestProperty("Authorization", "Bearer $token")
                pc.setRequestProperty("Content-Type", "application/json")
                pc.doOutput = true; pc.connectTimeout = 6000; pc.readTimeout = 6000
                val body = """{"uris":["$trackUri"]}""".toByteArray(Charsets.UTF_8)
                pc.outputStream.write(body); pc.outputStream.flush()
                val code = pc.responseCode
                if (code >= 400) {
                    val err = (pc.errorStream ?: pc.inputStream)?.let { BufferedReader(InputStreamReader(it)).readText() }
                    Log.w("JARVIS", "Play error body ($code): $err")
                }
                pc.disconnect()
                return code
            }

            var deviceId = findActiveDeviceId(token)
            var code = doPlay(deviceId)
            Log.d("JARVIS", "Play response: $code (device=$deviceId)")

            if (code == 404) {
                // No active device — open Spotify and poll for a device to appear.
                // Measured on a real device: a fully cold-started Spotify app takes
                // ~7s to register as a Connect device, so poll generously (up to
                // 15s) and stop the moment one shows up instead of a fixed wait.
                openAppPackage("com.spotify.music")
                var waited = 0
                while (deviceId == null && waited < 15000) {
                    Thread.sleep(1000)
                    waited += 1000
                    deviceId = findActiveDeviceId(token)
                }
                if (deviceId != null) {
                    code = doPlay(deviceId)
                    Log.d("JARVIS", "Retry play response: $code (device=$deviceId, waited=${waited}ms)")
                }
            }

            when {
                code in 200..204 -> "played"
                code == 403 -> "premium_required"
                code == 404 -> {
                    // Still no device — best-effort intent fallback so the user
                    // at least lands on the right search results.
                    Log.w("JARVIS", "No Spotify device available after retry.")
                    playViaIntent(query)
                }
                else -> "failed"
            }
        } catch (e: Exception) {
            Log.e("JARVIS", "Web API error: ${e.message}", e)
            "failed"
        }
    }

    // ─── Intent Fallback ──────────────────────────────────────────────────────
    // NOTE: modern Spotify builds only pre-fill the search screen for this
    // intent, they do not auto-play the top result. This is a best-effort
    // "open + search" action, never a confirmed play — status is "opened_only".

    private fun playViaIntent(query: String): String {
        val q = query.trim()
        // Attempt 1: MediaStore PLAY_FROM_SEARCH
        try {
            val i = Intent(MediaStore.INTENT_ACTION_MEDIA_PLAY_FROM_SEARCH).apply {
                setPackage("com.spotify.music")
                putExtra(SearchManager.QUERY, q)
                putExtra(MediaStore.EXTRA_MEDIA_FOCUS, "vnd.android.cursor.item/*")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            }
            startActivity(i)
            Log.d("JARVIS", "Intent play ok (opened_only): '$q'")
            return "opened_only"
        } catch (e: Exception) { Log.w("JARVIS", "Intent play failed: ${e.message}") }

        // Attempt 2: open.spotify.com web search
        try {
            val i = Intent(Intent.ACTION_VIEW, Uri.parse("https://open.spotify.com/search/${Uri.encode(q)}")).apply {
                setPackage("com.spotify.music")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(i)
            return "opened_only"
        } catch (e: Exception) { Log.w("JARVIS", "Spotify web intent failed: ${e.message}") }
        return "failed"
    }

    // ─── App Package Launcher ─────────────────────────────────────────────────

    private fun openAppPackage(packageName: String): Boolean {
        if (packageName.isBlank()) return false
        return try {
            val i = packageManager.getLaunchIntentForPackage(packageName) ?: return false
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(i); true
        } catch (e: Exception) { false }
    }

    // ─── Notification Channel ─────────────────────────────────────────────────

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val ch = NotificationChannel(
                "jarvis_background_channel",
                "JARVIS Arka Plan Servisi",
                NotificationManager.IMPORTANCE_LOW
            ).apply { description = "JARVIS sesli asistan arka plan servisi" }
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(ch)
        }
    }
}
