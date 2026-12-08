import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../pages/advanced_page.dart';
import '../pages/content_page.dart';
import '../pages/device_page.dart';
import '../pages/eac_page.dart';
import '../pages/epd_page.dart';
import '../pages/front_light_page.dart';
import '../pages/home_page.dart';
import '../pages/pen_page.dart';
import '../pages/power_page.dart';
import '../pages/system_page.dart';
import '../pages/web_view_page.dart';

part 'router.g.dart';

/// Root router for the example app.
///
/// Transitions are disabled globally by the E-ink theme; go_router only manages the stack.
final GoRouter router = GoRouter(
  initialLocation: HomeRoute().location,
  debugLogDiagnostics: kDebugMode,
  routes: $appRoutes,
);

@TypedGoRoute<HomeRoute>(path: '/')
@immutable
class HomeRoute extends GoRouteData with $HomeRoute {
  const HomeRoute();

  @override
  Widget build(_, _) => const HomePage();
}

@TypedGoRoute<DeviceRoute>(path: '/device')
@immutable
class DeviceRoute extends GoRouteData with $DeviceRoute {
  const DeviceRoute();

  @override
  Widget build(_, _) => const DevicePage();
}

@TypedGoRoute<EpdRoute>(path: '/epd')
@immutable
class EpdRoute extends GoRouteData with $EpdRoute {
  const EpdRoute();

  @override
  Widget build(_, _) => const EpdPage();
}

@TypedGoRoute<FrontLightRoute>(path: '/front-light')
@immutable
class FrontLightRoute extends GoRouteData with $FrontLightRoute {
  const FrontLightRoute();

  @override
  Widget build(_, _) => const FrontLightPage();
}

@TypedGoRoute<SystemRoute>(path: '/system')
@immutable
class SystemRoute extends GoRouteData with $SystemRoute {
  const SystemRoute();

  @override
  Widget build(_, _) => const SystemPage();
}

@TypedGoRoute<ContentRoute>(path: '/content')
@immutable
class ContentRoute extends GoRouteData with $ContentRoute {
  const ContentRoute();

  @override
  Widget build(_, _) => const ContentPage();
}

@TypedGoRoute<EacRoute>(path: '/eac')
@immutable
class EacRoute extends GoRouteData with $EacRoute {
  const EacRoute();

  @override
  Widget build(_, _) => const EacPage();
}

@TypedGoRoute<PenRoute>(path: '/pen')
@immutable
class PenRoute extends GoRouteData with $PenRoute {
  const PenRoute();

  @override
  Widget build(_, _) => const PenPage();
}

@TypedGoRoute<WebViewRoute>(path: '/web-view')
@immutable
class WebViewRoute extends GoRouteData with $WebViewRoute {
  const WebViewRoute();

  @override
  Widget build(_, _) => const WebViewPage();
}

@TypedGoRoute<PowerRoute>(path: '/power')
@immutable
class PowerRoute extends GoRouteData with $PowerRoute {
  const PowerRoute();

  @override
  Widget build(_, _) => const PowerPage();
}

@TypedGoRoute<AdvancedRoute>(path: '/advanced')
@immutable
class AdvancedRoute extends GoRouteData with $AdvancedRoute {
  const AdvancedRoute();

  @override
  Widget build(_, _) => const AdvancedPage();
}
