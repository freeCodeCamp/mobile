import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/learn/controllers/curriculum_controller.dart';
import 'package:freecodecamp/learn/services/quote_service.dart';
import 'package:freecodecamp/learn/utils/course_progress.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'landing_viewmodel.g.dart';

@riverpod
Future<MotivationalQuote> motivationalQuote(Ref ref) =>
    ref.watch(learnQuoteServiceProvider).getRandomQuote();

// Null without progress, so courses only load once there is some.
@Riverpod(retry: noRetry)
Future<int?> coursePercentage(Ref ref, String dashedName) async {
  final completed = ref.watch(
    authProvider.select(
      (s) => <String>{...?s.value?.completedChallenges.map((c) => c.id)},
    ),
  );
  if (completed.isEmpty) return null;
  final superBlock = await ref.watch(superBlockProvider(dashedName).future);
  return coursePercent(superBlock, completed);
}
