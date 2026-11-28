import 'dart:async';
import '../../../../core/l10n/cubit_message_codes.dart';
// lib/features/memorization_plus/presentation/pages/v2_session_page.dart
//
// V2 session orchestrator — owns the BlocProvider and the phase router.
// All phase UI widgets live in the v2/ subdirectory.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/icons/talia_icons.dart';
import '../../../../core/l10n/localization_helpers.dart';
import '../../../../core/memorization/learning_launch_context.dart';
import '../../../../core/memorization/v2/session_phase.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/fallback_pop_scope.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../app_review/presentation/cubits/review_prompt_cubit.dart';
import '../../../certificate/presentation/widgets/certificate_celebration_dialog.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../domain/usecases/get_next_practice_passage_usecase.dart';
import '../cubits/memorization_session_cubit.dart';
import 'v2/v2_block_review_page.dart';
import 'v2/v2_recitation_result_sheet.dart';
import 'v2/v2_completion_page.dart';
import 'v2/v2_learning_page.dart';
import 'v2/v2_memorizing_page.dart';
import 'v2/v2_recitation_page.dart';
import 'v2/v2_remediation_page.dart';

export 'v2/v2_block_review_page.dart'
    show V2BlockReviewPendingPage, V2BlockReviewPage;
export 'v2/v2_completion_page.dart' show V2CompletionPage;
export 'v2/v2_learning_page.dart' show V2LearningPage;
export 'v2/v2_memorizing_page.dart' show V2MemorizingPage;
export 'v2/v2_recitation_page.dart' show V2RecitationPage;
export 'v2/v2_remediation_page.dart' show V2RemediationPage;

/// Entry-point widget for the V2 memorization session.
///
/// Creates the [MemorizationSessionCubit] and starts the session.
/// Delegates phase rendering to the dedicated page widgets in `v2/`.
class V2SessionPage extends StatelessWidget {
  V2SessionPage({
    super.key,
    required this.surahId,
    required this.startAyah,
    this.blockSize = 5,
    LearningLaunchContext? launchContext,
    this.cubitOverride,
  }) : launchContext =
           launchContext ??
           LearningLaunchContext(
             ayah: AyahReference(surahId: surahId, ayahNumber: startAyah),
             intent: LearningIntent.memorize,
             origin: LearningOrigin.unknown,
           );

  final int surahId;
  final int startAyah;
  final int blockSize;
  final LearningLaunchContext launchContext;
  final MemorizationSessionCubit? cubitOverride;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          (cubitOverride ?? getIt<MemorizationSessionCubit>())..startSession(
            surahId: surahId,
            startAyah: startAyah,
            blockSize: blockSize,
            launchContext: launchContext,
          ),
      child: _V2SessionView(
        surahId: surahId,
        startAyah: startAyah,
        blockSize: blockSize,
        launchContext: launchContext,
      ),
    );
  }
}

class _V2SessionView extends StatefulWidget {
  const _V2SessionView({
    required this.surahId,
    required this.startAyah,
    required this.blockSize,
    required this.launchContext,
  });

  final int surahId;
  final int startAyah;
  final int blockSize;
  final LearningLaunchContext launchContext;

  @override
  State<_V2SessionView> createState() => _V2SessionViewState();
}

class _V2SessionViewState extends State<_V2SessionView> {
  /// Set after the user confirms leave so [PopScope] allows the route pop.
  var _forceAllowPop = false;

  /// Guards against re-showing the same result sheet while it is open.
  V2EvaluationFeedback? _presentedFeedback;

  /// Opens the recitation result sheet for a newly arrived evaluation
  /// feedback. Presentation only — every action maps to an existing Cubit
  /// call (retry → remediation retry path, review → remediation page).
  Future<void> _maybeShowResultSheet(
    BuildContext sheetContext,
    V2EvaluationFeedback feedback,
  ) async {
    if (identical(_presentedFeedback, feedback)) return;
    _presentedFeedback = feedback;

    final activeCubit = context.read<MemorizationSessionCubit>();
    final action = await showV2RecitationResultSheet(
      sheetContext, feedback,
      isCurrent: () => activeCubit.isFeedbackCurrent(feedback),
      expiry: activeCubit.stream.where((state) =>
        state is MSInitial ||
        (state is MSError && state.message == CubitMessageCodes.v2AccountChanged)
      ).map((_) {}),
    );
    if (!mounted) return;
    final cubit = context.read<MemorizationSessionCubit>();
    switch (action) {
      case V2RecitationResultAction.compareAyahs:
        final current = cubit.state;
        final match = feedback.confusionMatch;
        if (current is MSActive &&
            identical(current.lastEvaluation, feedback) &&
            match != null) {
          final target = match.targetKey.split(':');
          final other = match.otherKey.split(':');
          // The router validates these; invalid values open the plain list.
          await context.push(
            Uri(
              path: AppRoutes.similarAyahTrainer,
              queryParameters: target.length == 2 && other.length == 2
                  ? {
                      'surahId': target[0],
                      'ayah': target[1],
                      'otherSurahId': other[0],
                      'otherAyah': other[1],
                    }
                  : null,
            ).toString(),
          );
        }
      case V2RecitationResultAction.retryNow:
        // A near miss stays in reciting: record again right away. After a
        // real failure the engine sits in remediation — jump back to reciting.
        final current = cubit.state;
        if (current is MSActive &&
            current.sessionState.phase == V2SessionPhase.reciting) {
          await cubit.startRecording();
        } else {
          await cubit.retryRecitationFromRemediation();
        }
      case V2RecitationResultAction.reviewAyah:
      case V2RecitationResultAction.dismiss:
      case null:
        // Dismissed (barrier/route pop) or explicit review — the remediation
        // page (or the next phase, on pass) is already in front.
        break;
    }
  }

  Future<void> _onPopInvoked({
    required bool didPop,
    required bool sessionAllowsPop,
  }) async {
    if (didPop || sessionAllowsPop || _forceAllowPop) return;
    await context.read<MemorizationSessionCubit>().waitForEvaluation();
    if (!mounted) return;
    final l10n = context.l10n;
    final action = await showDialog<_V2SessionExitAction>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.memorizationExitSessionTitle),
        content: Text(l10n.memorizationExitSessionMessage),
        actionsOverflowDirection: VerticalDirection.up,
        actionsOverflowButtonSpacing: 4,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          // Discarding is destructive: it is visually distinct from saving.
          TextButton(
            key: const Key('v2_exit_discard_button'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, _V2SessionExitAction.discard),
            child: Text(l10n.memorizationDiscardSession),
          ),
          FilledButton(
            key: const Key('v2_exit_save_button'),
            onPressed: () =>
                Navigator.pop(dialogContext, _V2SessionExitAction.saveAndLeave),
            child: Text(l10n.memorizationSaveAndLeave),
          ),
        ],
      ),
    );
    if (action == null || !mounted) return;
    await context.read<MemorizationSessionCubit>().waitForEvaluation();
    if (!mounted) return;
    if (action == _V2SessionExitAction.discard) {
      final discarded = await context
          .read<MemorizationSessionCubit>()
          .discardSession();
      if (!discarded || !mounted) return;
    }
    setState(() => _forceAllowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _leave();
    });
  }

  /// Leaves the session. Without history (the session was opened with
  /// `context.go`, e.g. right after saving a plan) it goes to the hub:
  /// `/memorization-plus` would redirect straight back into a session.
  void _leave() {
    if (FallbackPopScope.hasHistory(context)) {
      context.pop();
    } else {
      context.go(AppRoutes.memorizationHub);
    }
  }

  /// Nudges the store review sheet at this positive moment; the review
  /// policy decides whether the quota-protected prompt actually fires.
  void _requestAppReview() {
    if (!getIt.isRegistered<ReviewPromptCubit>()) return;
    unawaited(getIt<ReviewPromptCubit>().onPositiveMoment());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MemorizationSessionCubit, MemorizationSessionState>(
      listenWhen: (previous, current) {
        if (current is MSError) return true;
        if (current is MSCompleted && previous is! MSCompleted) return true;
        final prevActive = previous is MSActive ? previous : null;
        final currActive = current is MSActive ? current : null;
        if (currActive != null &&
            currActive.lastEvaluation != null &&
            !identical(currActive.lastEvaluation, prevActive?.lastEvaluation)) {
          return true;
        }
        return currActive != null &&
            ((currActive.audioFailed && prevActive?.audioFailed != true) ||
                (currActive.persistenceIssue != null &&
                    currActive.persistenceIssue !=
                        prevActive?.persistenceIssue));
      },
      listener: (context, state) {
        if (state is MSError) {
          context.showSnackBar(
            context.localizedCubitMessage(state.message),
            isError: true,
          );
          return;
        }
        if (state is MSActive && state.audioFailed) {
          context.showSnackBar(
            context.l10n.v2AudioPlaybackFailed,
            isError: true,
          );
          return;
        }
        if (state is MSActive && state.persistenceIssue != null) {
          context.showSnackBar(
            context.localizedCubitMessage(state.persistenceIssue!),
            isError: true,
          );
          return;
        }
        if (state is MSActive && state.lastEvaluation != null) {
          unawaited(_maybeShowResultSheet(context, state.lastEvaluation!));
          return;
        }
        if (state is MSCompleted && state.awards.isNotEmpty) {
          unawaited(showCertificateCelebrationDialog(context, state.awards));
        }
        if (state is MSCompleted) _requestAppReview();
      },
      builder: (context, state) {
        final sessionAllowsPop = state is! MSActive;
        final allowPop = sessionAllowsPop || _forceAllowPop;
        // Popping the only route would close the app instead of leaving the
        // session, so without history every exit goes through [_leave].
        final hasHistory = FallbackPopScope.hasHistory(context);
        return PopScope(
          canPop: allowPop && hasHistory,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && allowPop) {
              _leave();
              return;
            }
            unawaited(
              _onPopInvoked(didPop: didPop, sessionAllowsPop: sessionAllowsPop),
            );
          },
          child: Scaffold(
            backgroundColor: context.tokens.background,
            appBar: AppBar(
              leading: hasHistory
                  ? null
                  : IconButton(
                      key: const Key('v2_session_close_button'),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      icon: const Icon(TaliaIcons.close),
                      onPressed: () {
                        if (allowPop) {
                          _leave();
                        } else {
                          unawaited(
                            _onPopInvoked(
                              didPop: false,
                              sessionAllowsPop: sessionAllowsPop,
                            ),
                          );
                        }
                      },
                    ),
              title: Text(
                state is MSActive && state.sessionState.isReview
                    ? context.l10n.v2ReviewSessionTitle
                    : context.l10n.memorizationSessionTitle,
              ),
            ),
            body: _buildBody(context, state),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, MemorizationSessionState state) {
    if (state is MSLoading || state is MSInitial) {
      return const Center(child: LoadingWidget());
    }
    if (state is MSError) {
      return ErrorStateWidget(
        message: context.localizedCubitMessage(state.message),
        // Retry the failed session start itself. Navigating away would
        // re-enter the adult entry resolver, which can bounce the user
        // straight back into the same failing session.
        onRetry: () => context.read<MemorizationSessionCubit>().startSession(
          surahId: widget.surahId,
          startAyah: widget.startAyah,
          blockSize: widget.blockSize,
          launchContext: widget.launchContext,
        ),
      );
    }
    if (state is MSCompleted) {
      final isSurahPractice =
          widget.launchContext.origin == LearningOrigin.surahPractice;
      return V2CompletionPage(
        finalState: state.finalState,
        isSurahPractice: isSurahPractice,
        nextStepLoader: isSurahPractice
            ? () => GetNextPracticePassageUseCase(getIt<QuranRepository>())(
                surahId: state.finalState.surahId,
                completedThroughAyah:
                    state.finalState.blockAyahs.last.numberInSurah,
                passageSize: widget.blockSize,
              )
            : null,
      );
    }
    if (state is! MSActive) return const SizedBox.shrink();

    return switch (state.sessionState.phase) {
      V2SessionPhase.created ||
      V2SessionPhase.learning => V2LearningPage(state: state),
      V2SessionPhase.memorizing => V2MemorizingPage(state: state),
      V2SessionPhase.reciting => V2RecitationPage(state: state),
      V2SessionPhase.remediation => V2RemediationPage(state: state),
      V2SessionPhase.blockReviewPending => V2BlockReviewPendingPage(
        state: state,
      ),
      V2SessionPhase.blockReview => V2BlockReviewPage(state: state),
      V2SessionPhase.completed => const Center(child: LoadingWidget()),
    };
  }
}

enum _V2SessionExitAction { saveAndLeave, discard }
