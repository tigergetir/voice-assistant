import 'package:go_router/go_router.dart';
import '../../presentation/design_system/views/design_system_view.dart';
import '../../presentation/details/views/details_view.dart';
import '../../presentation/home/views/home_view.dart';

abstract final class AppRouter {
  static const String home = '/';
  static const String details = '/details';
  static const String designSystem = '/design-system';

  static final router = GoRouter(
    initialLocation: home,
    routes: [
      GoRoute(
        path: home,
        builder: (context, state) => const HomeView(),
      ),
      GoRoute(
        path: details,
        builder: (context, state) => const DetailsView(),
      ),
      GoRoute(
        path: designSystem,
        builder: (context, state) => const DesignSystemView(),
      ),
    ],
  );
}
