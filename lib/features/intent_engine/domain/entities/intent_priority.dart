enum IntentPriority {
  deepLink(1, 'Deep Link'),
  explicitIntent(2, 'Explicit Intent'),
  implicitIntent(3, 'Implicit Intent'),
  shareIntent(4, 'Share Intent'),
  browser(5, 'Web Browser Fallback');

  final int priority;
  final String label;

  const IntentPriority(this.priority, this.label);
}
