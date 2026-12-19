import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'campsite_repository.g.dart';

@Riverpod(keepAlive: true)
CampsiteRepository campsiteRepository(Ref ref) =>
    CampsiteRepository(rootBundle);

class CampsiteRepository {
  CampsiteRepository(this._bundle);

  static const path = 'assets/camp/campsite.json';

  final AssetBundle _bundle;

  Future<String> load() => _bundle.loadString(path, cache: false);
}
