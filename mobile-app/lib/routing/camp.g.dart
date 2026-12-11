// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camp.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$campRoute];

RouteBase get $campRoute => GoRouteData.$route(
  path: '/camp',
  hasOverriddenOnExit: false,
  factory: $CampRoute._fromState,
);

mixin $CampRoute on GoRouteData {
  static CampRoute _fromState(GoRouterState state) => const CampRoute();

  @override
  String get location => GoRouteData.$location('/camp');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
