import 'package:flutter/material.dart';
import 'package:freecodecamp/camp/ui/camp/camp_view.dart';
import 'package:go_router/go_router.dart';

part 'camp.g.dart';

const campPath = '/camp';

@TypedGoRoute<CampRoute>(path: campPath)
class CampRoute extends GoRouteData with $CampRoute {
  const CampRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const CampView();
}
