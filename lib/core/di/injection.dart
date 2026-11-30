import 'dart:async';
import 'reading_checkpoint_injection.dart';
import 'data_protection_injection.dart';
import '../../features/quran/domain/repositories/reading_checkpoint_repository.dart';
import 'prayer_review_injection.dart';
import 'hands_free_injection.dart';
import 'home_widget_injection.dart';
import 'group_khatmah_injection.dart';
import 'app_review_injection.dart';
import 'share_good_injection.dart';
import '../sync/group_khatmah_environment.dart';
import '../../features/group_khatmah/domain/repositories/group_khatmah_repository.dart';
import '../home_widget/home_widget_publisher.dart';
import '../home_widget/platform_home_widget_bridge.dart';
import '../home_widget/widget_playback_binder.dart';
import 'kids_remote_plan_injection.dart';
import 'kids_encouragement_injection.dart';
import '../../features/memorization_plus/data/repositories/kids_legacy_split_recovery_repository_impl.dart';
import '../../features/memorization_plus/domain/usecases/recover_kids_session_split.dart';
import '../prayer_review/prayer_review_notification_text.dart';
import 'dart:ui' show Locale;
import 'package:flutter/services.dart' show rootBundle;

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:isar_community/isar.dart';
import '../constants/surah_names.dart';
import '../../features/quran_study/data/datasources/study_asset_source.dart';
import '../../features/quran_study/data/repositories/quran_study_repository_impl.dart';
import '../../features/quran_study/domain/repositories/quran_study_repository.dart';
import '../../features/quran_study/domain/usecases/get_ayah_study.dart';
import 'package:path_provider/path_provider.dart';

import '../services/audio_cache_service.dart';
import '../services/device_resource_probe.dart';
import '../services/quran_audio_download_manager.dart';
import '../progress/hijri_year_recap_loader.dart';
import '../../features/progress/presentation/cubits/hijri_year_recap_cubit.dart';
import '../services/audio_lifecycle_manager.dart';
import '../privacy/recitation_voice_consent.dart';
import '../router/app_router.dart';
import '../services/app_session_service.dart';
import '../widgets/recitation_voice_disclosure_dialog.dart';
import '../services/app_version_service.dart';
import '../../features/app_update/data/repositories/google_play_app_update_repository.dart';
import '../../features/app_update/domain/repositories/app_update_repository.dart';
import '../../features/app_update/domain/usecases/google_play_update_usecase.dart';
import '../../features/app_update/presentation/cubits/app_update_cubit.dart';
import '../services/hifz_migration_service.dart';
import '../services/notification_service.dart';
import '../services/notification_scheduler.dart';
import '../services/khatmah_reminder_sync.dart';
import '../services/quran_continuous_player_service.dart';
import '../services/quran_media_metadata.dart';
import '../services/quran_reciter_service.dart';
import '../../features/quran/presentation/cubits/quran_audio_player_cubit.dart';
import '../services/streak_reader.dart';
import '../services/streak_service.dart';
import '../services/xp_service.dart';
import 'family_activity_inputs_loader.dart';
import '../services/daily_reading_log_service.dart';
import '../services/audio_resume_store.dart';
import '../storage/app_isar.dart';
import '../storage/data_admission.dart';
import '../services/streak_risk_evaluator.dart';
import '../services/get_daily_wird_usecase.dart';
import '../services/prayer_times_service.dart';
import '../services/prayer_serenity_watcher.dart';
import '../l10n/app_localizations.dart';
import '../services/activity_event_recorder.dart';
import '../services/achievement_service.dart';
import '../theme/theme_cubit.dart';
import '../theme/pure_black_cubit.dart';
import '../l10n/locale_cubit.dart';
import '../memorization/learning_launch_context.dart';
import '../memorization/review_record_audience_scope.dart';
import '../memorization/kids_enrichment_feature_flags.dart';
import '../../features/adult_journey/adult_journey_feature_flags.dart';
import '../../features/seasons/data/season_flag_store.dart';
import '../../features/seasons/data/tarawih_log_store.dart';
import '../accessibility/clarity_mode.dart';
import '../backup/backup_collector.dart';
import '../backup/backup_restorer.dart';
import '../experience/experience_feature_flags.dart';
import '../experience/feature_preferences.dart';
import '../seasons/season_preferences.dart';
import '../../features/adult_journey/application/adult_journey_launch_resolver.dart';
import '../../features/memorization_plus/domain/navigation/memorization_navigation_resolver.dart';
import '../../features/adult_journey/application/adult_journey_usecases.dart';
import '../../features/adult_journey/data/adult_journey_repository_impl.dart';
import '../../features/adult_journey/domain/repositories/adult_journey_repository.dart';
import '../../features/adult_journey/presentation/cubits/adult_journey_cubit.dart';
import '../memorization/kids_hifz_feature_flags.dart';
import '../memorization/memorization_path_resolver.dart';
import '../memorization/pending_ayah_resolver.dart';
import '../memorization/smart_coach_engine.dart';
import '../memorization/usecases/get_smart_coach_recommendation_usecase.dart';
import '../memorization/memorization_progress_reader.dart';
import '../memorization/progress_metrics_service.dart';
import '../../features/memorization_plus/domain/usecases/get_plan_details_usecase.dart';
import '../../features/memorization_plus/presentation/cubits/plan_details_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/memorization_tab_cubit.dart';
import '../memorization/usecases/get_memorization_snapshot_usecase.dart';
import '../memorization/v2/session_adapters.dart';
import '../memorization/v2/recitation_evaluator.dart';
import '../../features/memorization_plus/domain/entities/kids_child_policy.dart';
import '../../features/memorization_plus/domain/entities/kids_journey_path_definition.dart';
import '../../features/memorization_plus/domain/entities/kids_session_log.dart';
import '../memorization/v2/review_effect_outbox_processor.dart';
import '../memorization/v2/kids_review_outcome_committer.dart';
import '../memorization/v2/review_outcome_committer.dart';
import '../memorization/v2/session_engine.dart';
import '../memorization/v2/session_phase.dart';
import '../progress/progress_changed_reason.dart';
import '../progress/progress_events_bus.dart';
import '../backup/portable_reading_backup_adapter.dart';
import '../backup/restore_operation_gate.dart';
import '../backup/restore_recovery_journal.dart';
import '../backup/restore_startup_recovery.dart';
import '../backup/restore_store_rollbacks.dart';
import '../identity/record_owner_provider.dart';
import '../memorization/similar_ayah/similar_ayah_attempt_service.dart';
import '../../features/memorization_plus/data/datasources/approved_similar_ayah_candidate_source.dart';
import '../../features/memorization_plus/data/repositories/isar_confusion_pair_repository.dart';
import '../../features/memorization_plus/presentation/cubits/similar_ayah_trainer_cubit.dart';
import '../sync/cloud_sync_queue.dart';
import '../sync/background_sync_scheduler.dart';
import '../security/parent_pin_secure_store.dart';
import '../security/encrypted_account_preferences_store.dart';
import '../../features/quran/data/datasources/quran_local_datasource.dart';
import '../../features/quran/data/datasources/bookmark_service.dart';
import '../../features/quran/data/repositories/isar_ayah_note_repository.dart';
import '../../features/quran/data/services/quran_corpus_bookmark_resolver.dart';
import '../../features/quran/data/services/quran_warmup_service.dart';
import '../../features/quran/domain/repositories/ayah_note_repository.dart';
import '../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';
import '../../features/quran/domain/usecases/get_surahs_usecase.dart';
import '../../features/quran/domain/usecases/search_quran_usecase.dart';
// GetSurahDetailUsecase is defined in get_surahs_usecase.dart
import '../../features/quran/presentation/cubits/surah_list_cubit.dart';
import '../../features/quran/presentation/cubits/surah_detail_cubit.dart';
import '../../features/quran/presentation/cubits/quran_page_cubit.dart';
import '../../features/quran/presentation/cubits/strength_overlay_cubit.dart';
import '../../features/quran/presentation/cubits/ayah_notes_cubit.dart';
import '../../features/quran/presentation/services/qcf_page_ayah_ranges.dart';
import '../../features/quran/presentation/services/strength_overlay_source.dart';
import '../../features/hifz/data/datasources/hifz_local_datasource.dart';
import '../../features/hifz/data/datasources/isar_hifz_local_datasource_impl.dart';
import '../../features/hifz/data/repositories/hifz_repository_impl.dart';
import '../../features/hifz/domain/repositories/hifz_repository.dart';
import '../../features/memorization_plus/presentation/cubits/practice_surah_cubit.dart';
import '../../features/memorization_plus/presentation/world/kids_policy_controller.dart';
import '../../features/memorization_plus/presentation/world/kids_world_phase_controller.dart';
import '../../features/memorization_plus/presentation/world/kids_world_growth_controller.dart';
import '../../features/memorization_plus/data/listening/listening_audio.dart';
import '../../features/memorization_plus/data/listening/listening_quiz_source.dart';
import '../../features/memorization_plus/data/listening/listening_recitation_capture.dart';
import '../../features/memorization_plus/data/listening/listening_review_stats_store.dart';
import '../../features/memorization_plus/presentation/cubits/listening_review_cubit.dart';
import '../../features/azkar/data/datasources/azkar_alias_registry.dart';
import '../../features/azkar/data/datasources/azkar_local_datasource.dart';
import '../../features/azkar/data/datasources/azkar_completion_store.dart';
import '../../features/azkar/data/datasources/azkar_preferences_store.dart';
import '../../features/azkar/data/datasources/prayer_times_window_source.dart';
import '../../features/azkar/data/datasources/smart_wird_progress_store.dart';
import '../../features/azkar/data/repositories/azkar_repository_impl.dart';
import '../../features/azkar/domain/repositories/azkar_repository.dart';
import '../../features/azkar/domain/usecases/get_azkar_usecase.dart';
import '../../features/azkar/domain/services/azkar_period_resolver.dart';
import '../../features/azkar/domain/usecases/compose_smart_wird_usecase.dart';
import '../../features/azkar/presentation/cubits/azkar_cubit.dart';
import '../../features/azkar/presentation/cubits/azkar_hub_cubit.dart';
import '../../features/azkar/presentation/services/zikr_audio_service.dart';
import '../journey/unified_journey_engine.dart';
import '../../features/progress/data/datasources/progress_local_datasource.dart';
import '../../features/progress/data/repositories/progress_repository_impl.dart';
import '../../features/progress/domain/repositories/progress_repository.dart';
import '../../features/progress/domain/usecases/get_progress_usecase.dart';
import '../../features/progress/domain/usecases/save_read_page_usecase.dart';
import '../../features/progress/presentation/cubits/progress_cubit.dart';
import '../../features/home/presentation/cubits/home_cubit.dart';
import '../../features/prayer_companion/application/prayer_companion_controller.dart';
import '../../features/prayer_companion/application/prayer_companion_usecases.dart';
import '../../features/prayer_companion/data/datasources/prayer_companion_local_datasource.dart';
import '../../features/prayer_companion/data/datasources/prayer_companion_preferences.dart';
import '../../features/prayer_companion/data/repositories/prayer_companion_repository_impl.dart';
import '../../features/prayer_companion/domain/repositories/prayer_companion_repository.dart';
import '../../features/prayer_companion/domain/services/prayer_companion_policy.dart';
import '../../features/prayer_companion/domain/services/prayer_companion_scheduler_planner.dart';
import '../../features/home/data/repositories/heatmap_repository_impl.dart';
import '../../features/home/data/repositories/activity_feed_repository_impl.dart';
import '../../features/home/domain/repositories/heatmap_repository.dart';
import '../../features/home/domain/repositories/activity_feed_repository.dart';
import '../../features/home/domain/usecases/get_activity_heatmap_usecase.dart';
import '../../features/home/domain/usecases/get_ayah_of_day_usecase.dart';
import '../../features/home/domain/usecases/get_today_checklist_usecase.dart';
import '../../features/home/domain/usecases/get_recent_activity_usecase.dart';
import '../../features/home/domain/services/home_occasion_service.dart';
import '../../features/memorization_plus/data/datasources/kids_map_celebration_store.dart';
import '../../features/memorization_plus/data/datasources/kids_quran_map_celebration_store.dart';
import '../../features/memorization_plus/data/datasources/kids_reading_receipt_store.dart';
import '../../features/memorization_plus/data/datasources/kids_achievement_store.dart';
import '../../features/memorization_plus/data/datasources/kids_family_practice_store.dart';
import '../../features/memorization_plus/data/datasources/guardian_milestone_seen_store.dart';
import '../../features/memorization_plus/data/datasources/kids_support_profile_store.dart';
import '../../features/memorization_plus/data/repositories/collaborators/kids_reading_support_sync.dart';
import '../../features/memorization_plus/data/repositories/collaborators/memorization_cloud_gateway.dart';
import '../../features/memorization_plus/data/repositories/kids_remote_reading_support_repository_impl.dart';
import '../../features/memorization_plus/domain/repositories/kids_remote_reading_support_repository.dart';
import '../../features/memorization_plus/domain/repositories/kids_family_practice_repository.dart';
import '../../features/memorization_plus/domain/repositories/kids_support_profile_repository.dart';
import '../../features/memorization_plus/data/datasources/kids_streak_store.dart';
import '../../features/memorization_plus/domain/services/kids_progress_snapshot.dart';
import '../../features/memorization_plus/presentation/cubits/kids_progress_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/kids_bedtime_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/kids_learning_game_cubit.dart';
import '../../features/memorization_plus/data/datasources/memorization_plus_local_datasource.dart';
import '../../features/memorization_plus/data/datasources/v2_session_local_datasource.dart';
import '../../features/memorization_plus/data/repositories/memorization_plus_repository_impl.dart';
import '../../features/memorization_plus/domain/entities/kids_session_policy.dart';
import '../../features/memorization_plus/domain/services/kids_daily_missions.dart';
import '../../features/memorization_plus/domain/navigation/kids_next_mission_resolver.dart';
import '../../features/memorization_plus/domain/repositories/kids_inbound_repository.dart';
import '../../features/memorization_plus/domain/repositories/memorization_cloud_repository.dart';
import '../../features/memorization_plus/application/guardian_session_controller.dart';
import '../../features/memorization_plus/domain/repositories/parent_pin_recovery_repository.dart';
import '../../features/memorization_plus/domain/repositories/parent_reward_repository.dart';
import '../../features/memorization_plus/domain/usecases/guardian_unlink_usecase.dart';
import '../../features/memorization_plus/domain/usecases/parent_pin_recovery_usecases.dart';
import '../../features/memorization_plus/domain/services/kids_inbound_refresher.dart';
import '../../features/memorization_plus/domain/usecases/parent_reward_usecases.dart';
import '../../features/memorization_plus/domain/usecases/kids_home_missions_usecase.dart';
import '../../features/memorization_plus/domain/repositories/memorization_identity_repository.dart';
import '../../features/memorization_plus/domain/repositories/memorization_plus_repository.dart';
import '../../features/memorization_plus/domain/usecases/memorization_plus_usecases.dart';
import '../../features/memorization_plus/presentation/cubits/guardian_linking_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/kids_journey_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/kids_quran_journey_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/kids_treasures_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/kids_mode_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/family_dashboard_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/custom_plan_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/memorization_identity_cubit.dart';
import '../../features/memorization_plus/presentation/cubits/memorization_session_cubit.dart';
import '../../features/onboarding/presentation/cubits/onboarding_cubit.dart';
import '../../features/settings/presentation/cubits/profile_cubit.dart';
import '../../features/settings/presentation/cubits/settings_cubit.dart';
import '../../features/settings/presentation/cubits/notification_settings_cubit.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/streak/presentation/cubits/streak_cubit.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/services/supabase_account_password_verifier.dart';
import '../../features/auth/application/cloud_sync_coordinator.dart';
import '../identity/account_data_reset.dart';
import '../identity/account_data_barrier.dart';
import '../../features/auth/presentation/cubits/auth_cubit.dart';
import '../../features/khatmah/data/datasources/khatmah_local_datasource.dart';
import '../../features/khatmah/data/repositories/khatmah_repository_impl.dart';
import '../../features/khatmah/domain/repositories/khatmah_repository.dart';
import '../../features/khatmah/domain/usecases/create_khatmah_usecase.dart';
import '../../features/khatmah/domain/usecases/delete_khatmah_usecase.dart';
import '../../features/khatmah/domain/usecases/get_active_khatmah_usecase.dart';
import '../../features/khatmah/domain/usecases/get_khatmah_history_usecase.dart';
import '../../features/khatmah/domain/usecases/record_khatmah_reading_usecase.dart';
import '../../features/khatmah/domain/usecases/pause_resume_khatmah_usecase.dart';
import '../../features/khatmah/domain/usecases/update_khatmah_dedication_usecase.dart';
import '../../features/khatmah/domain/usecases/update_khatmah_schedule_usecase.dart';
import '../../features/khatmah/presentation/cubits/khatmah_cubit.dart';
import '../../features/khatmah/presentation/cubits/khatmah_setup_cubit.dart';
import '../../features/khatmah/presentation/cubits/khatmah_history_cubit.dart';
import '../../features/khatmah/data/datasources/khatm_dua_datasource.dart';
import '../../features/khatmah/domain/usecases/get_khatm_dua_usecase.dart';
import '../../features/khatmah/presentation/cubits/khatm_dua_cubit.dart';
import '../services/hijri_date_adjustment.dart';
import '../../features/home/domain/services/daily_ayah_context_resolver.dart';

final GetIt getIt = GetIt.instance;

/// Runs only after restore recovery has admitted foreground progress access.
Future<void> migrateLocalProgressAfterRecovery() async {
  await (getIt<HifzLocalDatasource>() as IsarHifzLocalDatasourceImpl)
      .migrateFromSharedPreferencesIfNeeded();
  final datasource = getIt<MemorizationPlusLocalDatasource>();
  await datasource.migrateReviewRecordsToIsarIfNeeded();
  await datasource.migrateReviewRecordIdentityIfNeeded();
}

Future<void> configureDependencies({
  bool background = false,
  DataAdmissionPermit? admission,
}) async {
  getIt.registerLazySingleton<QuranStudyRepository>(
    () => QuranStudyRepositoryImpl(
      canonicalAyahCounts: {
        for (var surah = 1; surah <= 114; surah++)
          surah: SurahNames.ayahCount(surah),
      },
      loadBundle: ApprovedStudyBundleSource(rootBundle).load,
    ),
  );
  getIt.registerLazySingleton<GetAyahStudy>(
    () => GetAyahStudy(getIt<QuranStudyRepository>()),
  );
  // ─── External ───────────────────────────────────────────────────────────────
  final sharedPrefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPrefs);
  getIt.registerLazySingleton<RecitationVoiceConsent>(
    () => RecitationVoiceConsent(
      sharedPrefs,
      ask: () async {
        // No navigator (e.g. a background isolate): fail closed.
        final context = AppRouter.rootNavigatorKey.currentContext;
        if (context == null) return false;
        return showRecitationVoiceDisclosure(context);
      },
    ),
  );
  final dir = await getApplicationDocumentsDirectory();
  final isar = await openAppIsar(directory: dir.path, admission: admission);
  getIt.registerSingleton<Isar>(isar);
  getIt.registerLazySingleton<V2SessionLocalDatasource>(
    () => V2SessionLocalDatasource(getIt<Isar>()),
  );

  // Migrate old SharedPreferences Hifz data to Isar if needed
  final hifzDatasource = IsarHifzLocalDatasourceImpl(isar, sharedPrefs);
  getIt.registerLazySingleton<HifzLocalDatasource>(() => hifzDatasource);

  getIt.registerLazySingleton<RecordOwnerProvider>(
    () => const SupabaseRecordOwnerProvider(),
  );
  AccountDataBarrier.forPreferences(sharedPrefs).owner =
      getIt<RecordOwnerProvider>();
  getIt.registerLazySingleton<ParentPinSecureStore>(
    () => FlutterParentPinSecureStore(),
  );
  getIt.registerLazySingleton<EncryptedAccountPreferencesStore>(
    () => FlutterEncryptedAccountPreferencesStore(),
  );
  getIt.registerLazySingleton<BackgroundSyncScheduler>(
    BackgroundSyncScheduler.new,
  );
  getIt.registerLazySingleton<CloudSyncQueue>(
    () => CloudSyncQueue(getIt<Isar>(), getIt<RecordOwnerProvider>()),
  );
  getIt.registerLazySingleton<AccountDataReset>(
    () => AccountDataReset(
      getIt<Isar>(),
      getIt<SharedPreferences>(),
      parentPinStore: getIt<ParentPinSecureStore>(),
      encryptedAccountPreferences: getIt<EncryptedAccountPreferencesStore>(),
      owner: getIt<RecordOwnerProvider>(),
      backgroundSyncScheduler: getIt<BackgroundSyncScheduler>(),
      audioResumeStore: getIt<AudioResumeStore>(),
      deleteBookmarksForOwner: getIt<BookmarkService>().eraseOwner,
      abortRestoreForOwner: getIt<RestoreRecoveryJournal>().abortForOwner,
      cancelAccountNotifications: getIt<TaliaNotificationService>().cancelAll,
      clearHomeWidget: () async {
        if (!background) {
          if (getIt.isRegistered<HomeWidgetPublisher>()) {
            await getIt<HomeWidgetPublisher>().clearForAccountTransition();
          } else {
            await clearHomeWidgetProjection(
              PlatformHomeWidgetBridge(),
            ).timeout(const Duration(seconds: 10));
          }
        }
      },
    ),
  );

  final memorizationPlusDatasource = MemorizationPlusLocalDatasourceImpl(
    sharedPrefs,
    isar: isar,
    owner: getIt<RecordOwnerProvider>(),
  );

  // ─── Core ───────────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<PureBlackCubit>(
    () => PureBlackCubit(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<LocaleCubit>(
    () => LocaleCubit(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<ProfileCubit>(
    () => ProfileCubit(getIt<SharedPreferences>()),
  );
  getIt.registerFactory<SettingsCubit>(
    () => SettingsCubit(
      getIt<MemorizationPlusRepository>(),
      getIt<SharedPreferences>(),
      getIt<MemorizationPathResolver>(),
      getIt<AppVersionInfoProvider>(),
    ),
  );
  getIt.registerFactory<NotificationSettingsCubit>(
    () => NotificationSettingsCubit(
      getIt<SharedPreferences>(),
      getIt<TaliaNotificationService>(),
      getIt.isRegistered<NotificationScheduler>()
          ? getIt<NotificationScheduler>()
          : null,
    ),
  );
  getIt.registerSingleton<AudioCacheService>(AudioCacheService.instance);
  getIt.registerLazySingleton<QuranAudioDownloadManager>(() {
    const probe = DeviceResourceProbe();
    return QuranAudioDownloadManager(
      getIt<SharedPreferences>(),
      getIt<QuranRepository>(),
      cache: QuranAudioDurableCache.instance,
      freeBytes: probe.freeBytes,
      unmeteredNetwork: probe.isOnUnmeteredNetwork,
    );
  });
  getIt.registerSingleton<QuranReciterService>(
    QuranReciterService(getIt<SharedPreferences>()),
  );
  getIt.registerSingleton<AppSessionService>(
    AppSessionService(
      getIt<SharedPreferences>(),
      owner: getIt<RecordOwnerProvider>(),
      checkpointReader: readActiveReadingCheckpoint,
      checkpointWriter: writeActiveReadingCheckpoint,
      checkpointPreferenceKeys: activeCheckpointPreferenceKeys,
      onCheckpointSaved: () {
        if (checkpointCloudAvailable()) {
          getIt<CloudSyncCoordinator>().scheduleCheckpointPush();
        }
      },
    ),
  );
  getIt.registerLazySingleton<AppVersionInfoProvider>(
    () => const PackageInfoAppVersionInfoProvider(),
  );
  getIt.registerLazySingleton<AppUpdateRepository>(
    GooglePlayAppUpdateRepository.new,
  );
  getIt.registerLazySingleton<GooglePlayUpdateUseCase>(
    () => GooglePlayUpdateUseCase(getIt<AppUpdateRepository>()),
  );
  getIt.registerLazySingleton<AppUpdateCubit>(
    () => AppUpdateCubit(
      getIt<GooglePlayUpdateUseCase>(),
      getIt<SharedPreferences>(),
      getIt<AppVersionInfoProvider>(),
    ),
    dispose: (cubit) => cubit.close(),
  );
  getIt.registerLazySingleton<TaliaNotificationService>(
    TaliaNotificationService.new,
  );
  getIt.registerLazySingleton<NotificationScheduler>(
    () => NotificationScheduler(
      getIt<TaliaNotificationService>(),
      getAyahOfDay: getIt<GetAyahOfDayUsecase>(),
      prayerTimesService: getIt<PrayerTimesService>(),
      onPrayerScheduleUpdated: () async {
        if (!background) await getIt<HomeWidgetPublisher>().refresh();
      },
      experienceFlags: (prefs) => ExperienceFlags.withUserPreferences(
        prefs,
        getIt<RecordOwnerProvider>(),
      ),
      seasonPreferences: (prefs) =>
          SeasonPreferences(prefs, getIt<RecordOwnerProvider>()),
      prayerCompanionPlanner: getIt<PrayerCompanionPlanner>(),
      prayerCompanionPreferences: getIt<PrayerCompanionPreferences>(),
      kidsPracticeDaysLoader: () => readKidsPracticeDays(getIt),
      prayerReviewBodyLoader: (occurrence, l10n) async {
        if (!getIt<ExperienceFlags>().isEnabled(
          ExperienceFeature.prayerReview,
        )) {
          return null;
        }
        return getIt<PrayerReviewNotificationText>().forOccurrence(
          occurrence,
          l10n,
        );
      },
      forecastAudienceIsAdult: (_) async {
        final profile = await getIt<MemorizationPathResolver>()
            .currentProfile();
        return profile?.isAdult == true;
      },
      kidsSessionDatesLoader: () async {
        if (!getIt.isRegistered<MemorizationPlusRepository>()) return [];
        final result = await getIt<MemorizationPlusRepository>()
            .getKidsSessionLogs();
        return result.fold(
          (_) => <DateTime>[],
          (logs) => logs.map((log) => log.completedAt).toList(),
        );
      },
    ),
  );
  getIt.registerSingleton<ProgressEventsBus>(ProgressEventsBus());

  // ─── New Core Services ──────────────────────────────────────────────────────
  // ─── Datasources ────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ProgressLocalDatasource>(
    () => ProgressLocalDatasourceImpl(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<MemorizationPlusLocalDatasource>(
    () => memorizationPlusDatasource,
  );
  getIt.registerLazySingleton<QuranLocalDatasource>(
    () => QuranLocalDatasourceImpl(),
  );
  getIt.registerLazySingleton<QuranWarmupService>(
    () => QuranWarmupService(
      datasource: getIt<QuranLocalDatasource>(),
      sessionService: getIt<AppSessionService>(),
    ),
  );
  getIt.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<BookmarkService>(
    () => BookmarkService(
      getIt<SharedPreferences>(),
      owner: getIt<RecordOwnerProvider>(),
      cloudSyncQueue: getIt<CloudSyncQueue>(),
      encryptedAccountPreferences: getIt<EncryptedAccountPreferencesStore>(),
    ),
  );
  getIt.registerLazySingleton<AzkarLocalDatasource>(
    () => AzkarLocalDatasourceImpl(),
  );
  getIt.registerLazySingleton<KhatmahLocalDatasource>(
    () => KhatmahLocalDatasource(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<KhatmDuaDatasource>(KhatmDuaDatasource.new);

  // ─── Core Services ──────────────────────────────────────────────────────────
  getIt.registerSingleton<StreakService>(
    StreakService(getIt<Isar>(), getIt<ProgressEventsBus>()),
  );
  getIt.registerSingleton<StreakReader>(getIt<StreakService>());
  getIt.registerSingleton<XpService>(
    XpService(getIt<Isar>(), getIt<ProgressEventsBus>()),
  );
  getIt.registerLazySingleton<DailyReadingLogService>(
    () => DailyReadingLogService(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<AzkarCompletionStore>(
    () => AzkarCompletionStore(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<AzkarAliasRegistry>(() => AzkarAliasRegistry());
  getIt.registerLazySingleton<AzkarPreferencesStore>(
    () => AzkarPreferencesStore(
      getIt<SharedPreferences>(),
      getIt<AzkarAliasRegistry>(),
    ),
  );
  getIt.registerLazySingleton<AzkarPrayerWindowSource>(
    () => PrayerTimesWindowSource(getIt<PrayerTimesService>()),
  );
  getIt.registerLazySingleton<ComposeSmartWirdUsecase>(
    () => ComposeSmartWirdUsecase(
      getIt<AzkarRepository>(),
      windowSource: getIt<AzkarPrayerWindowSource>(),
    ),
  );
  getIt.registerLazySingleton<SmartWirdProgressStore>(
    () => SmartWirdProgressStore(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<ZikrAudioService>(
    () => ZikrAudioService(lifecycleManager: AudioLifecycleManager.instance),
  );
  getIt.registerLazySingleton<AudioResumeStore>(
    () => AudioResumeStore(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<StreakRiskEvaluator>(
    () => const StreakRiskEvaluator(),
  );
  getIt.registerLazySingleton<PrayerCompanionPreferences>(
    () => PrayerCompanionPreferences(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<PrayerCompanionLocalDatasource>(
    () => PrayerCompanionLocalDatasource(getIt<Isar>()),
  );
  getIt.registerLazySingleton<PrayerCompanionRepository>(
    () => PrayerCompanionRepositoryImpl(
      getIt<PrayerCompanionLocalDatasource>(),
      owner: getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<PrayerTimesService>(
    () => PrayerTimesService(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<KidsWorldPhaseController>(
    () => KidsWorldPhaseController(
      prayerTimes: () async {
        final s = await getIt<PrayerTimesService>().current(isArabic: true);
        if (s == null || s.fajr == null || s.maghrib == null) return null;
        return (fajr: s.fajr!, maghrib: s.maghrib!);
      },
    ),
  );
  // Does not load at registration; the kids path calls reload().
  getIt.registerLazySingleton<KidsPolicyController>(
    () => KidsPolicyController(
      load: () async {
        final result = await getIt<MemorizationPlusRepository>()
            .getParentSettings();
        return result.fold(
          (failure) => throw StateError(
            'Parent settings unavailable: ${failure.message}',
          ),
          KidsChildPolicy.fromSettings,
        );
      },
    ),
  );
  getIt.registerLazySingleton<PrayerSerenityWatcher>(
    () => PrayerSerenityWatcher(
      prayerTimesProvider: () async {
        final snapshot = await getIt<PrayerTimesService>().current(
          isArabic: true,
        );
        if (snapshot == null) return null;
        final times = <String, DateTime>{
          if (snapshot.fajr != null) 'fajr': snapshot.fajr!,
          if (snapshot.dhuhr != null) 'dhuhr': snapshot.dhuhr!,
          if (snapshot.asr != null) 'asr': snapshot.asr!,
          if (snapshot.maghrib != null) 'maghrib': snapshot.maghrib!,
          if (snapshot.isha != null) 'isha': snapshot.isha!,
        };
        return times.isEmpty ? null : times;
      },
      pauseAudio: () async {
        if (!getIt.isRegistered<QuranContinuousPlayerService>()) return;
        await getIt<QuranContinuousPlayerService>().pause();
      },
      showSerenityMoment: () async {
        if (!getIt.isRegistered<TaliaNotificationService>()) return;
        final l10n = lookupAppLocalizations(
          Locale(getIt<SharedPreferences>().getString('app_locale') ?? 'ar'),
        );
        await getIt<TaliaNotificationService>().showPrayerSerenityMoment(
          title: l10n.prayerSerenityNotificationTitle,
          body: l10n.prayerSerenityNotificationBody,
        );
      },
      isEnabled: () async =>
          getIt<SharedPreferences>().getBool(
            PrayerSerenityWatcher.enabledKey,
          ) ??
          true,
    ),
  );
  getIt.registerLazySingleton<PrayerCompanionPlanner>(
    () => PrayerCompanionPlanner(
      prayerTimesService: getIt<PrayerTimesService>(),
      preferences: getIt<PrayerCompanionPreferences>(),
      repository: getIt<PrayerCompanionRepository>(),
      prefs: Future.value(getIt<SharedPreferences>()),
      owner: getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<ApplyPrayerCompanionCommand>(
    () => ApplyPrayerCompanionCommand(
      getIt<PrayerCompanionRepository>(),
      const PrayerCompanionPolicy(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<GetPrayerCompanionDaySummary>(
    () => GetPrayerCompanionDaySummary(
      getIt<PrayerCompanionRepository>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<PrayerCompanionController>(
    () => PrayerCompanionController(
      applyCommand: getIt<ApplyPrayerCompanionCommand>(),
      scheduler: getIt<NotificationScheduler>(),
      locale: () {
        try {
          return getIt<LocaleCubit>().state;
        } catch (_) {
          // Mirrors the nextPrayerAt pattern: fall back to the default
          // locale rather than failing a companion response.
          return const Locale('ar');
        }
      },
      nextPrayerAt: () async {
        try {
          final snapshot = await getIt<PrayerTimesService>().current(
            isArabic: getIt<LocaleCubit>().state.languageCode == 'ar',
          );
          return snapshot?.nextTime;
        } catch (_) {
          // Without prayer times the follow-up cap is simply unknown.
          return null;
        }
      },
    ),
  );
  getIt.registerLazySingleton<HijriDateAdjustment>(
    () => HijriDateAdjustment(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<HomeOccasionService>(
    () => HomeOccasionService(
      hijriOffsetDays: () => getIt<HijriDateAdjustment>().days,
    ),
  );
  getIt.registerLazySingleton<ProgressMetricsService>(
    () => const ProgressMetricsService(),
  );
  // Lazy (not eager) because it optionally depends on
  // MemorizationPlusRepository, which is registered further below — a lazy
  // singleton resolves its factory only on first use, once all
  // registrations in this function have completed.
  getIt.registerLazySingleton<AchievementService>(
    () => AchievementService(
      getIt<SharedPreferences>(),
      getIt<MemorizationPlusLocalDatasource>(),
      getIt<QuranLocalDatasource>(),
      getIt<ProgressEventsBus>(),
      getIt<MemorizationPlusRepository>(),
      getIt<ProgressMetricsService>(),
      getIt<CloudSyncQueue>(),
    ),
  );

  // ─── Repositories ───────────────────────────────────────────────────────────
  getIt.registerLazySingleton<ProgressRepository>(
    () => ProgressRepositoryImpl(
      getIt<ProgressLocalDatasource>(),
      getIt<MemorizationPlusLocalDatasource>(),
      getIt<QuranLocalDatasource>(),
      getIt<StreakReader>(),
      getIt<ProgressEventsBus>(),
      getIt<ProgressMetricsService>(),
    ),
  );
  getIt.registerLazySingleton<QuranRepository>(
    () => QuranRepositoryImpl(getIt<QuranLocalDatasource>()),
  );
  getIt.registerLazySingleton<QuranContinuousPlayerService>(
    () {
      final service = QuranContinuousPlayerService(
        quranRepository: getIt<QuranRepository>(),
        reciterService: getIt<QuranReciterService>(),
        enableBackgroundAudioIntegration: true,
        mediaMetadata: QuranMediaMetadata(
          locale: () => getIt<LocaleCubit>().state,
        ),
        // Downloaded ayahs play from disk, so they work offline. Only the
        // durable store: its files were checked as MP3 when downloaded.
        localAudio: (surahId, ayahNumber, reciter) => QuranAudioDurableCache
            .instance
            .getValidFilePath(surahId, ayahNumber, reciter: reciter),
      );
      // Attach after the player exists — never during configureDependencies.
      // Constructing AudioPlayer() while splash init is still running can
      // deadlock the Android platform channel and freeze the splash screen.
      getIt<AudioResumeStore>().attach(service);
      if (getIt.isRegistered<WidgetPlaybackBinder>()) {
        getIt<WidgetPlaybackBinder>().attachPlayer(service);
      }
      return service;
    },
    dispose: (service) {
      if (getIt.isRegistered<AudioResumeStore>()) {
        getIt<AudioResumeStore>().detach();
      }
      if (getIt.isRegistered<WidgetPlaybackBinder>()) {
        getIt<WidgetPlaybackBinder>().detachPlayer();
      }
      service.dispose();
    },
  );
  getIt.registerLazySingleton<QuranAudioPlayerCubit>(
    () => QuranAudioPlayerCubit(getIt<QuranContinuousPlayerService>()),
  );
  getIt.registerLazySingleton<HifzRepository>(
    () => HifzRepositoryImpl(
      getIt<HifzLocalDatasource>(),
      getIt<QuranLocalDatasource>(),
    ),
  );
  // One-time Hifz → V2 migration service (registered after both repos are ready).
  getIt.registerLazySingleton<HifzMigrationService>(
    () => HifzMigrationService(
      hifzRepository: getIt<HifzRepository>(),
      memPlusRepository: getIt<MemorizationPlusRepository>(),
      prefs: getIt<SharedPreferences>(),
    ),
  );
  getIt.registerLazySingleton<AzkarRepository>(
    () => AzkarRepositoryImpl(
      getIt<AzkarLocalDatasource>(),
      aliasRegistry: getIt<AzkarAliasRegistry>(),
    ),
  );
  getIt.registerLazySingleton<KhatmahRepository>(
    () => KhatmahRepositoryImpl(getIt<KhatmahLocalDatasource>()),
  );
  // Guardian's learning-support answers for the child on this device and
  // their sync with a linked guardian (T7). Registered before the
  // repository, which hands the sync to the kids cloud service.
  getIt.registerLazySingleton<KidsSupportProfileStore>(
    () => KidsSupportProfileStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<KidsSupportProfileRepository>(
    () => getIt<KidsSupportProfileStore>(),
  );
  getIt.registerLazySingleton<KidsReadingSupportSync>(
    () => KidsReadingSupportSync(
      getIt<KidsSupportProfileStore>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<KidsRemoteReadingSupportRepository>(
    () => KidsRemoteReadingSupportRepositoryImpl(
      MemorizationCloudGateway(getIt<SharedPreferences>()),
      getIt<KidsReadingSupportSync>(),
    ),
  );
  getIt.registerLazySingleton<MemorizationPlusRepository>(
    () => MemorizationPlusRepositoryImpl(
      getIt<MemorizationPlusLocalDatasource>(),
      getIt<QuranRepository>(),
      // Only the kids collaborators read a streak here: the kids one.
      getIt<KidsStreakStore>(),
      getIt<ProgressEventsBus>(),
      getIt<SharedPreferences>(),
      metrics: const ProgressMetricsService(),
      cloudSyncQueue: getIt<CloudSyncQueue>(),
      parentPinStore: getIt<ParentPinSecureStore>(),
      isar: getIt<Isar>(),
      owner: getIt<RecordOwnerProvider>(),
      onKidsPolicyChanged: () {
        if (getIt.isRegistered<KidsPolicyController>()) {
          unawaited(getIt<KidsPolicyController>().reload());
        }
        if (getIt<KidsEnrichmentFlags>().isEnabled(
              KidsEnrichmentFeature.remotePlan,
            ) &&
            getIt.isRegistered<NotificationScheduler>() &&
            getIt.isRegistered<LocaleCubit>()) {
          unawaited(
            getIt<NotificationScheduler>().refreshNotifications(
              lookupAppLocalizations(getIt<LocaleCubit>().state),
              force: true,
            ),
          );
        }
      },
      familyActivityInputs: familyActivityInputsLoader(getIt),
      readingSupportSync: getIt<KidsReadingSupportSync>(),
      quranJourneyEnabled: () => KidsHifzFeatureFlags.isQuranJourneyEnabled(
        getIt<SharedPreferences>(),
      ),
      readingSupportEnabled: () => getIt<KidsEnrichmentFlags>().isEnabled(
        KidsEnrichmentFeature.supportProfile,
      ),
      remotePlanEnabled: () => getIt<KidsEnrichmentFlags>().isEnabled(
        KidsEnrichmentFeature.remotePlan,
      ),
      remotePromiseEnabled: () => getIt<KidsEnrichmentFlags>().isEnabled(
        KidsEnrichmentFeature.remotePromise,
      ),
      promiseEnabled: () =>
          getIt.isRegistered<KidsEnrichmentFlags>() &&
          getIt<KidsEnrichmentFlags>().isEnabled(
            KidsEnrichmentFeature.guardianPromise,
          ),
    ),
  );
  getIt.registerLazySingleton<MemorizationIdentityRepository>(
    () => getIt<MemorizationPlusRepository>() as MemorizationIdentityRepository,
  );
  getIt.registerLazySingleton<MemorizationCloudRepository>(
    () => getIt<MemorizationPlusRepository>() as MemorizationCloudRepository,
  );
  getIt.registerLazySingleton<KidsInboundRepository>(
    () => getIt<MemorizationPlusRepository>() as KidsInboundRepository,
  );
  getIt.registerLazySingleton<GuardianSessionController>(
    GuardianSessionController.new,
  );
  getIt.registerLazySingleton<ParentRewardRepository>(
    () => getIt<MemorizationPlusRepository>() as ParentRewardRepository,
  );
  getIt.registerLazySingleton<ParentRewardUsecase>(
    () => ParentRewardUsecase(getIt<ParentRewardRepository>()),
  );
  getIt.registerLazySingleton<UnlinkGuardianUsecase>(
    () => UnlinkGuardianUsecase(getIt<MemorizationIdentityRepository>()),
  );
  getIt.registerLazySingleton<ParentPinRecoveryUsecase>(
    () => ParentPinRecoveryUsecase(
      getIt<MemorizationPlusRepository>() as ParentPinRecoveryRepository,
    ),
  );
  getIt.registerLazySingleton<MemorizationPathResolver>(
    () => MemorizationPathResolver(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<MemorizationProgressReader>(
    () => MemorizationProgressReaderImpl(
      getIt<MemorizationPlusRepository>(),
      getIt<AppSessionService>(),
    ),
  );
  getIt.registerLazySingleton<GetMemorizationSnapshotUsecase>(
    () => GetMemorizationSnapshotUsecase(getIt<MemorizationProgressReader>()),
  );
  getIt.registerLazySingleton<SmartCoachEngine>(() => const SmartCoachEngine());
  getIt.registerLazySingleton<V2SessionEngine>(() => V2SessionEngine());
  // P0-01 FIX: ScheduleNextReviewUsecase is required by V2SessionReviewAdapter
  // but was never registered — caused a GetIt crash on first V2 session use.
  // The class is const with no dependencies, so a lazy singleton is sufficient.
  getIt.registerLazySingleton<ScheduleNextReviewUsecase>(
    () => const ScheduleNextReviewUsecase(),
  );
  getIt.registerLazySingleton<V2SessionReviewAdapter>(
    () => V2SessionReviewAdapter(
      repository: getIt<MemorizationPlusRepository>(),
      scheduler: getIt<ScheduleNextReviewUsecase>(),
      markDailyPlanCompleted: MarkDailyPlanAyahCompletedUsecase(
        getIt<MemorizationPlusRepository>(),
      ),
    ),
  );
  getIt.registerLazySingleton<V2ReviewOutcomeCommitter>(
    () => V2ReviewOutcomeCommitter(
      isar: getIt<Isar>(),
      owner: getIt<RecordOwnerProvider>(),
      scheduler: getIt<ScheduleNextReviewUsecase>(),
      activityRecorder: getIt<ActivityEventRecorder>(),
      progressEvents: getIt<ProgressEventsBus>(),
      accountBarrier: AccountDataBarrier.forPreferences(
        getIt<SharedPreferences>(),
      ),
    ),
  );
  getIt.registerLazySingleton<KidsReviewOutcomeCommitter>(
    () => KidsReviewOutcomeCommitter(
      isar: getIt<Isar>(),
      owner: getIt<RecordOwnerProvider>(),
      scheduler: getIt<ScheduleNextReviewUsecase>(),
      cloudSyncQueue: getIt.isRegistered<CloudSyncQueue>()
          ? getIt<CloudSyncQueue>()
          : null,
    ),
  );
  getIt.registerLazySingleton<V2ReviewEffectOutboxProcessor>(
    () => V2ReviewEffectOutboxProcessor(
      isar: getIt<Isar>(),
      owner: getIt<RecordOwnerProvider>(),
      barrier: AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
      markDailyPlanCompleted: MarkDailyPlanAyahCompletedUsecase(
        getIt<MemorizationPlusRepository>(),
      ),
      achievements: getIt<AchievementService>(),
      progressEvents: getIt<ProgressEventsBus>(),
    ),
  );
  getIt.registerLazySingleton<PendingAyahResolver>(
    () => const PendingAyahResolver(),
  );
  getIt.registerLazySingleton<V2SessionProgressAdapter>(
    () =>
        V2SessionProgressAdapter(datasource: getIt<V2SessionLocalDatasource>()),
  );
  getIt.registerLazySingleton<V2SessionGamificationAdapter>(
    () => V2SessionGamificationAdapter(
      streakService: getIt<StreakService>(),
      xpService: getIt<XpService>(),
      achievementService: getIt<AchievementService>(),
    ),
  );
  getIt.registerLazySingleton<GetSmartCoachRecommendationUsecase>(
    () => GetSmartCoachRecommendationUsecase(
      getIt<GetMemorizationSnapshotUsecase>(),
      getIt<SmartCoachEngine>(),
    ),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<Isar>(),
      getIt<AccountDataReset>(),
      getIt<SharedPreferences>(),
    ),
  );
  getIt.registerLazySingleton<CloudSyncCoordinator>(
    () => CloudSyncCoordinator(
      authRepository: getIt<AuthRepository>(),
      memorizationCloudRepository: getIt<MemorizationCloudRepository>(),
      progressEvents: getIt<ProgressEventsBus>(),
      achievementService: getIt<AchievementService>(),
      cloudSyncQueue: getIt<CloudSyncQueue>(),
      bookmarkService: getIt<BookmarkService>(),
      groupKhatmahRepository: getIt.isRegistered<GroupKhatmahRepository>()
          ? getIt<GroupKhatmahRepository>()
          : null,
      groupKhatmahAvailable: () =>
          getIt.isRegistered<GroupKhatmahAppEnvironment>() &&
          getIt<GroupKhatmahAppEnvironment>().featureEnabled &&
          getIt<GroupKhatmahAppEnvironment>().isAdult,
      onMemorizationIdentityChanged:
          getIt<MemorizationPathResolver>().notifyChanged,
      restoreActive: () =>
          getIt<RestoreOperationGate>().isRunning ||
          getIt<RestoreOperationGate>().isBlocked,
      readingCheckpoints: getIt<ReadingCheckpointRepository>(),
      checkpointCloudAvailable: checkpointCloudAvailable,
      syncBookmarks: !background,
    ),
    dispose: (coordinator) => coordinator.dispose(),
  );

  // ─── Usecases ───────────────────────────────────────────────────────────────
  getIt.registerLazySingleton<GetProgressUsecase>(
    () => GetProgressUsecase(getIt<ProgressRepository>()),
  );
  getIt.registerLazySingleton<SaveReadPageUsecase>(
    () => SaveReadPageUsecase(getIt<ProgressRepository>()),
  );
  getIt.registerLazySingleton<GetSurahsUsecase>(
    () => GetSurahsUsecase(getIt<QuranRepository>()),
  );
  getIt.registerLazySingleton<GetSurahDetailUsecase>(
    () => GetSurahDetailUsecase(getIt<QuranRepository>()),
  );
  getIt.registerLazySingleton<HeatmapRepository>(
    () => HeatmapRepositoryImpl(getIt<Isar>()),
  );
  getIt.registerLazySingleton<GetActivityHeatmapUsecase>(
    () => GetActivityHeatmapUsecase(getIt<HeatmapRepository>()),
  );
  getIt.registerLazySingleton<ActivityFeedRepository>(
    () => ActivityFeedRepositoryImpl(getIt<Isar>()),
  );
  getIt.registerLazySingleton<ActivityEventRecorder>(
    () => ActivityEventRecorder(
      getIt<ActivityFeedRepository>(),
      getIt<ProgressEventsBus>(),
    ),
  );
  getIt.registerLazySingleton<GetRecentActivityUsecase>(
    () => GetRecentActivityUsecase(getIt<ActivityFeedRepository>()),
  );
  getIt.registerLazySingleton<GetAzkarUsecase>(
    () => GetAzkarUsecase(getIt<AzkarRepository>()),
  );
  getIt.registerLazySingleton<SearchQuranUsecase>(
    () => SearchQuranUsecase(getIt<QuranRepository>()),
  );
  getIt.registerLazySingleton<GetAyahOfDayUsecase>(
    () => GetAyahOfDayUsecase(
      getIt<QuranRepository>(),
      contextResolver: DailyAyahContextResolver(
        hijriOffsetDays: () => getIt<HijriDateAdjustment>().days,
      ),
    ),
  );
  getIt.registerLazySingleton<GetTodayChecklistUsecase>(
    () => const GetTodayChecklistUsecase(),
  );
  getIt.registerLazySingleton<GetKidsProgressUsecase>(
    () => GetKidsProgressUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<AwardKidsPointsUsecase>(
    () => AwardKidsPointsUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<GetQuranPageUsecase>(
    () => GetQuranPageUsecase(getIt<QuranRepository>()),
  );
  getIt.registerLazySingleton<GetCustomPlanUsecase>(
    () => GetCustomPlanUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<GetKidsJourneyUsecase>(
    () => GetKidsJourneyUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<SaveKidsSessionLogUsecase>(
    () => SaveKidsSessionLogUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<ParentAccessUsecase>(
    () => ParentAccessUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<ParentRemoteLinkUsecase>(
    () => ParentRemoteLinkUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<GetFamilyDashboardUsecase>(
    () => GetFamilyDashboardUsecase(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerLazySingleton<GetActiveKhatmahUsecase>(
    () => GetActiveKhatmahUsecase(getIt<KhatmahRepository>()),
  );
  getIt.registerLazySingleton<GetDailyWirdUsecase>(
    () => GetDailyWirdUsecase(
      sessionService: getIt<AppSessionService>(),
      getCustomPlan: getIt<GetCustomPlanUsecase>(),
      readPages: getIt<ProgressLocalDatasource>(),
      getSurahs: getIt<GetSurahsUsecase>(),
    ),
  );
  getIt.registerLazySingleton<GetKhatmahHistoryUsecase>(
    () => GetKhatmahHistoryUsecase(getIt<KhatmahRepository>()),
  );
  getIt.registerLazySingleton<CreateKhatmahUsecase>(
    () => CreateKhatmahUsecase(getIt<KhatmahRepository>()),
  );
  getIt.registerLazySingleton<UpdateKhatmahScheduleUsecase>(
    () => UpdateKhatmahScheduleUsecase(getIt<KhatmahRepository>()),
  );
  getIt.registerLazySingleton<RecordKhatmahReadingUsecase>(
    () => RecordKhatmahReadingUsecase(
      getIt<KhatmahRepository>(),
      getIt<ActivityEventRecorder>(),
    ),
  );
  getIt.registerLazySingleton<PauseResumeKhatmahUsecase>(
    () => PauseResumeKhatmahUsecase(getIt<KhatmahRepository>()),
  );
  getIt.registerLazySingleton<DeleteKhatmahUsecase>(
    () => DeleteKhatmahUsecase(getIt<KhatmahRepository>()),
  );
  getIt.registerLazySingleton<UpdateKhatmahDedicationUsecase>(
    () => UpdateKhatmahDedicationUsecase(getIt<KhatmahRepository>()),
  );
  getIt.registerLazySingleton<KhatmahReminderSync>(
    () => KhatmahReminderSync(
      getIt<GetActiveKhatmahUsecase>().changes,
      () => getIt<NotificationScheduler>().refreshKhatmahReminder(
        lookupAppLocalizations(getIt<LocaleCubit>().state),
      ),
    ),
  );
  getIt.registerLazySingleton<GetKhatmDuaUsecase>(
    () => GetKhatmDuaUsecase(getIt<KhatmDuaDatasource>()),
  );

  // ─── Cubits ─────────────────────────────────────────────────────────────────
  getIt.registerFactory<ProgressCubit>(
    () => ProgressCubit(
      getIt<GetProgressUsecase>(),
      getIt<MemorizationPathResolver>(),
      getIt<ProgressEventsBus>(),
      getIt<GetActivityHeatmapUsecase>(),
      getIt<XpService>(),
    ),
  );
  getIt.registerFactory<SurahListCubit>(
    () => SurahListCubit(
      getIt<GetSurahsUsecase>(),
      memorizationRepository: getIt<MemorizationPlusRepository>(),
    ),
  );
  getIt.registerFactory<SurahDetailCubit>(
    () => SurahDetailCubit(getIt<GetSurahDetailUsecase>()),
  );
  getIt.registerFactory<StrengthOverlayCubit>(
    () => StrengthOverlayCubit(
      repository: getIt<MemorizationPlusRepository>(),
      events: getIt<ProgressEventsBus>(),
      source: StrengthOverlaySource(pageRanges: qcfPageAyahRanges),
      prefs: getIt<SharedPreferences>(),
      currentOwnerId: () => getIt<RecordOwnerProvider>().currentOwnerId,
    ),
  );
  getIt.registerFactory<QuranPageCubit>(
    () => QuranPageCubit(
      getIt<QuranRepository>(),
      getIt<SaveReadPageUsecase>(),
      getIt<StreakService>(),
      getIt<DailyReadingLogService>(),
      getIt<ActivityEventRecorder>(),
      getIt<KidsStreakStore>(),
    ),
  );
  getIt.registerFactory<PracticeSurahCubit>(
    () => PracticeSurahCubit(
      getIt<GetSurahsUsecase>(),
      getIt<MemorizationPlusRepository>(),
    ),
  );
  getIt.registerLazySingleton<ListeningQuizSource>(
    () => ListeningQuizSource(
      getIt<MemorizationPlusRepository>(),
      getIt<QuranRepository>(),
    ),
  );
  getIt.registerLazySingleton<ListeningReviewStatsStore>(
    () => ListeningReviewStatsStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  registerHandsFreeReview(getIt);
  getIt.registerFactory<ListeningReviewCubit>(
    () => ListeningReviewCubit(
      source: getIt<ListeningQuizSource>(),
      audio: JustAudioListeningAudio(getIt<AudioCacheService>()),
      capture: SpeechToTextListeningCapture(
        voiceConsent: getIt<RecitationVoiceConsent>().ensure,
      ),
      stats: getIt<ListeningReviewStatsStore>(),
    ),
  );
  getIt.registerFactory<AzkarCubit>(
    () => AzkarCubit(
      getIt<GetAzkarUsecase>(),
      getIt<SharedPreferences>(),
      getIt<AzkarCompletionStore>(),
    ),
  );
  getIt.registerFactory<AzkarHubCubit>(
    () => AzkarHubCubit(
      getIt<AzkarRepository>(),
      getIt<AzkarCompletionStore>(),
      getIt<AzkarPreferencesStore>(),
      smartWirdStore: getIt<SmartWirdProgressStore>(),
      windowSource: getIt<AzkarPrayerWindowSource>(),
    ),
  );
  getIt.registerFactory<GuardianLinkingCubit>(
    () => GuardianLinkingCubit(getIt<MemorizationPlusRepository>()),
  );
  getIt.registerFactory<MemorizationIdentityCubit>(
    () => MemorizationIdentityCubit(
      repository: getIt<MemorizationPlusRepository>(),
      pathResolver: getIt<MemorizationPathResolver>(),
    ),
  );
  getIt.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(
      prefs: getIt<SharedPreferences>(),
      memorizationRepository: getIt<MemorizationPlusRepository>(),
      pathResolver: getIt<MemorizationPathResolver>(),
    ),
  );
  getIt.registerFactory<KidsModeCubit>(
    () => KidsModeCubit(
      getIt<GetKidsProgressUsecase>(),
      getIt<GetKidsJourneyUsecase>(),
      getIt<AwardKidsPointsUsecase>(),
      getIt<AchievementService>(),
      getIt<QuranRepository>(),
      // Kids voices need a more tolerant STT pass threshold than adults.
      // V2SessionEngine is a pure stateless class, so a dedicated instance is
      // safe and keeps the shared singleton (adult path) untouched.
      V2SessionEngine(
        evaluator: const V2RecitationEvaluator(
          passThreshold: kKidsPassThreshold,
        ),
      ),
      getIt<V2SessionReviewAdapter>(),
      getIt<KidsStreakStore>(),
      KidsSpeechRecitationRecorder(
        voiceConsent: getIt<RecitationVoiceConsent>().ensure,
      ),
      getIt<AppSessionService>(),
      (pin) async => (await getIt<ParentAccessUsecase>().verifyPin(
        pin,
      )).getOrElse(() => false),
      () async {
        final result = await getIt<MemorizationPlusRepository>()
            .getMemorizationProfile();
        return KidsSessionPolicy.forChildAge(
          result.fold((_) => null, (profile) => profile.childAge),
        );
      },
      // K15 — daily-limit gate reads the local kids session log; a read
      // failure fails open (null ⇒ limit not enforced).
      () async {
        final result = await getIt<MemorizationPlusRepository>()
            .getKidsSessionLogs();
        return result.getOrElse(() => const <KidsSessionLog>[]);
      },
      V2SessionProgressAdapter(
        datasource: getIt<V2SessionLocalDatasource>(),
        audience: MemorizationAudience.kids,
      ),
      getIt<ActivityEventRecorder>(),
      getIt<KidsReviewOutcomeCommitter>(),
      null,
      null,
      RecoverKidsSessionSplit(
        KidsLegacySplitRecoveryRepositoryImpl(
          getIt<MemorizationPlusLocalDatasource>(),
          getIt<RecordOwnerProvider>(),
          AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
        ),
      ),
    ),
  );
  getIt.registerFactory<CustomPlanCubit>(
    () => CustomPlanCubit(
      getIt<MemorizationPlusRepository>(),
      getIt<ProgressEventsBus>(),
    ),
  );
  getIt.registerFactory<MemorizationTabCubit>(
    () => MemorizationTabCubit(
      getIt<MemorizationPlusRepository>(),
      getIt<ProgressEventsBus>(),
      getIt<MemorizationPathResolver>(),
    ),
  );
  getIt.registerLazySingleton<GetPlanDetailsUseCase>(
    () => GetPlanDetailsUseCase(
      getIt<MemorizationPlusRepository>(),
      getIt<QuranRepository>(),
      getIt<ProgressMetricsService>(),
    ),
  );
  getIt.registerFactory<PlanDetailsCubit>(
    () => PlanDetailsCubit(
      getIt<GetPlanDetailsUseCase>(),
      getIt<ProgressEventsBus>(),
    ),
  );
  // K37 — which map houses the child already saw completed (display state).
  getIt.registerLazySingleton<KidsMapCelebrationStore>(
    () => KidsMapCelebrationStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  // Which surahs the child already saw completed on the whole-Quran map
  // (display state).
  getIt.registerLazySingleton<KidsQuranMapCelebrationStore>(
    () => KidsQuranMapCelebrationStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  // The kids track's own streak (owner-scoped). The shared StreakService is
  // the primary (adult) learner's, shown on home and "تقدمي".
  getIt.registerLazySingleton<KidsStreakStore>(
    () => KidsStreakStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
      // Before the split, a child's streak lived in the shared streak. Copy
      // it once for a child profile so an existing streak is not lost.
      legacySeed: () async {
        final profile = await getIt<MemorizationPlusLocalDatasource>()
            .getMemorizationProfile();
        if (!profile.isChild) return null;
        final streakService = getIt<StreakService>();
        return KidsStreakSeed(
          streak: await streakService.getStreak(),
          activityByDay: await streakService.getActivityMap(
            days: KidsStreakStore.retainDays,
          ),
        );
      },
      onRecorded: () async =>
          getIt<ProgressEventsBus>().notify(ProgressChangedReason.kidsProgress),
    ),
  );
  // Plan 2 — pages the child confirmed reading today (owner-scoped).
  getIt.registerLazySingleton<KidsReadingReceiptStore>(
    () => KidsReadingReceiptStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
      onRecorded: () async =>
          getIt<ProgressEventsBus>().notify(ProgressChangedReason.kidsProgress),
    ),
  );
  // Rollout switches for the kids enrichment roadmap (all off by default).
  getIt.registerLazySingleton<KidsEnrichmentFlags>(
    () => KidsEnrichmentFlags.fromPreferences(getIt<SharedPreferences>()),
  );
  // Roadmap batch A rollout switches AND the owner's own on/off choice from
  // «مزايا التطبيق», so every read site honours the user's switch. Labs and
  // FeaturePreferences' availability layer read the raw rollout flags.
  getIt.registerLazySingleton<ExperienceFlags>(
    () => ExperienceFlags.withUserPreferences(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  if (!background) registerShareGood(getIt);
  // User preference layer on top of the raw rollout switches (per owner).
  getIt.registerLazySingleton<FeaturePreferences>(
    () => FeaturePreferences(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
      ExperienceFlags.fromPreferences(getIt<SharedPreferences>()),
    ),
  );
  getIt.registerLazySingleton<SeasonPreferences>(
    () => SeasonPreferences(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<BackupCollector>(
    () => BackupCollector(
      getIt<Isar>(),
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
      reading: getIt<PortableReadingBackupAdapter>(),
    ),
  );
  getIt.registerLazySingleton<RestoreRecoveryJournal>(
    () => RestoreRecoveryJournal(getIt<EncryptedAccountPreferencesStore>()),
  );
  getIt.registerLazySingleton<RestoreOperationGate>(
    () => RestoreOperationGate(getIt<RecordOwnerProvider>()),
  );
  getIt.registerLazySingleton<PortableReadingBackupAdapter>(
    () => PortableReadingBackupAdapter(
      bookmarks: getIt<BookmarkService>(),
      session: getIt<AppSessionService>(),
      resolve: QuranCorpusBookmarkResolver(getIt<QuranLocalDatasource>()).call,
    ),
  );
  configureReadingCheckpoints();
  configureDataProtection();
  registerAppReview(getIt);
  getIt.registerLazySingleton<RestoreStartupRecovery>(
    () => RestoreStartupRecovery(
      journal: getIt<RestoreRecoveryJournal>(),
      rollbacks: RestoreStoreRollbacks(
        getIt<Isar>(),
        getIt<SharedPreferences>(),
        getIt<PortableReadingBackupAdapter>(),
      ),
      owner: getIt<RecordOwnerProvider>(),
      gate: getIt<RestoreOperationGate>(),
    ),
  );
  getIt.registerLazySingleton<AyahNoteRepository>(
    () => IsarAyahNoteRepository(
      getIt<Isar>(),
      getIt<RecordOwnerProvider>(),
      AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
    ),
  );
  getIt.registerFactory<AyahNotesCubit>(
    () => AyahNotesCubit(
      getIt<AyahNoteRepository>(),
      getIt<QuranRepository>(),
      AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
    ),
  );
  getIt.registerLazySingleton<HijriYearRecapLoader>(
    () => HijriYearRecapLoader(
      getIt<KhatmahRepository>(),
      getIt<MemorizationPlusLocalDatasource>(),
      getIt<StreakService>(),
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
      AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
      getIt<HijriDateAdjustment>(),
    ),
  );
  getIt.registerFactory<HijriYearRecapCubit>(
    () => HijriYearRecapCubit(
      getIt<HijriYearRecapLoader>(),
      AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
      readAdultEligibility: () async =>
          (await getIt<MemorizationPlusRepository>().getMemorizationProfile())
              .fold((_) => false, (profile) => profile.isAdult),
    ),
  );
  getIt.registerLazySingleton<BackupRestorer>(
    () => BackupRestorer(
      getIt<Isar>(),
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
      events: getIt<ProgressEventsBus>(),
      reading: getIt<PortableReadingBackupAdapter>(),
      journal: getIt<RestoreRecoveryJournal>(),
      gate: getIt<RestoreOperationGate>(),
      fullReplacementAllowed: false,
    ),
  );
  getIt.registerLazySingleton<ClarityModeController>(
    () => ClarityModeController(
      getIt<SharedPreferences>(),
      flagEnabled: () =>
          getIt<ExperienceFlags>().isEnabled(ExperienceFeature.clarityMode),
    ),
  );
  getIt.registerLazySingleton<SeasonFlagStore>(
    () => SeasonFlagStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<TarawihLogStore>(
    () => TarawihLogStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  // Adult journey package 1: owner-scoped preferences and rollout switches
  // (all off by default). Home does not depend on these.
  getIt.registerLazySingleton<AdultJourneyFlags>(
    () => AdultJourneyFlags.fromPreferences(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<AdultJourneyRepository>(
    () => AdultJourneyRepositoryImpl(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerLazySingleton<LoadAdultJourney>(
    () => LoadAdultJourney(getIt<AdultJourneyRepository>()),
  );
  getIt.registerLazySingleton<UpdateAdultJourney>(
    () => UpdateAdultJourney(getIt<AdultJourneyRepository>()),
  );
  // Phase B: memorization destinations are resolved fresh at tap time.
  getIt.registerLazySingleton<AdultJourneyLaunchResolver>(
    () => AdultJourneyLaunchResolver(
      owner: getIt<RecordOwnerProvider>(),
      captureLease: () => AccountDataBarrier.forPreferences(
        getIt<SharedPreferences>(),
      ).capture(),
      memorizationDestinations: () async {
        final targets = await MemorizationNavigationResolver(
          getIt<MemorizationPlusRepository>(),
        ).resolve();
        return AdultMemorizationDestinations(
          isChild: targets.profile?.isChild ?? false,
          todayPlanLocation: targets.todayPlanLocation,
          reviewQuizLocation: targets.reviewQuizLocation,
        );
      },
    ),
  );
  getIt.registerFactory<AdultJourneyCubit>(
    () => AdultJourneyCubit(
      loadAdultJourney: getIt<LoadAdultJourney>(),
      updateAdultJourney: getIt<UpdateAdultJourney>(),
      flags: getIt<AdultJourneyFlags>(),
      owner: getIt<RecordOwnerProvider>(),
      accountChanges: AccountDataBarrier.forPreferences(
        getIt<SharedPreferences>(),
      ).changes,
      now: DateTime.now,
      launchResolver: getIt<AdultJourneyLaunchResolver>(),
      preferenceChanges: getIt<AdultJourneyRepository>().changes,
    ),
  );
  // Decorative world growth from milestones already stored (T10, off by
  // default).
  getIt.registerLazySingleton<KidsWorldGrowthController>(
    () => KidsWorldGrowthController(
      unlockedAchievements: () => getIt<KidsAchievementStore>().unlocked(),
      enabled: () => getIt<KidsEnrichmentFlags>().isEnabled(
        KidsEnrichmentFeature.worldGrowth,
      ),
      changes: getIt<ProgressEventsBus>().changes.where(
        (reason) => reason == ProgressChangedReason.kidsProgress,
      ),
    ),
  );
  // Guardian-confirmed «نتعلم سوا» receipts (T4).
  getIt.registerLazySingleton<KidsFamilyPracticeRepository>(
    () => KidsFamilyPracticeStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
      onRecorded: () =>
          getIt<ProgressEventsBus>().notify(ProgressChangedReason.kidsProgress),
    ),
  );
  // «استماع قبل النوم» (behind its route guard and flag): listening only.
  getIt.registerFactory<KidsBedtimeCubit>(
    () => KidsBedtimeCubit(
      sessionLogs: () async =>
          (await getIt<MemorizationPlusRepository>().getKidsSessionLogs()).fold(
            (failure) => throw failure,
            (logs) => logs,
          ),
      surahs: () async => (await getIt<QuranRepository>().getSurahs()).fold(
        (failure) => throw failure,
        (surahs) => surahs,
      ),
      pathLoader: () async =>
          (await getIt<MemorizationPlusRepository>().getKidsJourneyPath())
              .getOrElse(() => KidsJourneyPathDefinition.adventure),
      play: (surahIds, sleep) => getIt<QuranContinuousPlayerService>()
          .playSurahQueue(surahIds, sleep: sleep),
      stop: () => getIt<QuranContinuousPlayerService>().stop(),
      playback: getIt<QuranContinuousPlayerService>().stateNotifier,
    ),
  );
  // «أي سورة هذه؟» listening game (T9, behind its route guard and flag).
  getIt.registerFactory<KidsLearningGameCubit>(
    () => KidsLearningGameCubit(
      sessionLogs: () async =>
          (await getIt<MemorizationPlusRepository>().getKidsSessionLogs()).fold(
            (failure) => throw failure,
            (logs) => logs,
          ),
      audioSource: AudioCacheService.instance.getAudioSource,
      pathLoader: () async =>
          (await getIt<MemorizationPlusRepository>().getKidsJourneyPath())
              .getOrElse(() => KidsJourneyPathDefinition.adventure),
    ),
  );
  // The kids track's own «تقدّمي» (kids-only stores; see KidsStreakStore).
  getIt.registerLazySingleton<KidsAchievementStore>(
    () => KidsAchievementStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerFactory<KidsProgressSnapshotLoader>(
    () => KidsProgressSnapshotLoader(
      progress: () async =>
          (await getIt<MemorizationPlusRepository>().getKidsProgress()).fold(
            (failure) => throw failure,
            (progress) => progress,
          ),
      streak: () => getIt<KidsStreakStore>().getStreak(),
      pagesOn: (day) => getIt<KidsReadingReceiptStore>().pagesOn(day),
      allPages: () => getIt<KidsReadingReceiptStore>().allPages(),
      certificates: () =>
          getIt<AchievementService>().getEarnedCertificates(isKids: true),
      recentActivity: () => getIt<ActivityFeedRepository>().recent(
        limit: KidsProgressSnapshotLoader.recentLimit,
        kids: true,
      ),
      achievements: (inputs) => getIt<KidsAchievementStore>().sync(inputs),
      sessionLogs: () async =>
          (await getIt<MemorizationPlusRepository>().getKidsSessionLogs()).fold(
            (failure) => throw failure,
            (logs) => logs,
          ),
      effortEnabled: () => getIt<KidsEnrichmentFlags>().isEnabled(
        KidsEnrichmentFeature.effortAchievements,
      ),
      currentOwner: () => getIt<RecordOwnerProvider>().currentOwnerId,
      familyPractices: () =>
          getIt<KidsFamilyPracticeRepository>().receipts().length,
      familyPracticeEnabled: () => getIt<KidsEnrichmentFlags>().isEnabled(
        KidsEnrichmentFeature.familyPractice,
      ),
    ),
  );
  getIt.registerFactory<KidsProgressCubit>(
    () => KidsProgressCubit(
      () => getIt<KidsProgressSnapshotLoader>().load(),
      getIt<ProgressEventsBus>(),
      childNameLoader: () async =>
          (await getIt<MemorizationPlusRepository>().getParentSettings()).fold(
            (_) => null,
            (settings) => settings.localChildNickname,
          ),
    ),
  );
  getIt.registerFactory<KidsTreasuresCubit>(
    () => KidsTreasuresCubit(
      getIt<MemorizationPlusRepository>(),
      getIt<QuranRepository>(),
      certificatesLoader: () =>
          getIt<AchievementService>().getEarnedCertificates(isKids: true),
      rewards: getIt<ParentRewardUsecase>(),
      homeMissions: KidsHomeMissionsUsecase(
        getIt<MemorizationPlusRepository>(),
      ),
      homeMissionsEnabled: () =>
          getIt<KidsPolicyController>().value.homeMissionsEnabled,
      promiseEnabled: () =>
          getIt.isRegistered<KidsEnrichmentFlags>() &&
          getIt<KidsEnrichmentFlags>().isEnabled(
            KidsEnrichmentFeature.guardianPromise,
          ),
      remotePromiseEnabled: () =>
          getIt.isRegistered<KidsEnrichmentFlags>() &&
          getIt<KidsEnrichmentFlags>().isEnabled(
            KidsEnrichmentFeature.remotePromise,
          ),
    ),
  );
  // App lifetime, so the resume throttle survives the kids home being rebuilt.
  getIt.registerLazySingleton<KidsInboundRefresher>(
    () => KidsInboundRefresher(getIt<KidsInboundRepository>()),
  );
  getIt.registerFactory<KidsQuranJourneyCubit>(
    () => KidsQuranJourneyCubit(
      getIt<MemorizationPlusRepository>(),
      getIt<QuranRepository>(),
      celebrationStore: getIt<KidsQuranMapCelebrationStore>(),
    ),
  );
  getIt.registerFactory<KidsJourneyCubit>(
    () => KidsJourneyCubit(
      getIt<GetKidsJourneyUsecase>(),
      getIt<GetKidsProgressUsecase>(),
      getIt<QuranRepository>(),
      reviewRecordsLoader: () async {
        final result = await getIt<MemorizationPlusRepository>()
            .getAllReviewRecords(scope: ReviewRecordReadScope.kids);
        return result.getOrElse(() => const []);
      },
      sessionLogsLoader: () async {
        // Daily due-review budget for the mission resolver; a read failure
        // fails open (null ⇒ budget not enforced).
        final result = await getIt<MemorizationPlusRepository>()
            .getKidsSessionLogs();
        return result.getOrElse(() => const <KidsSessionLog>[]);
      },
      homeMissionsLoader: () async {
        final result = await getIt<MemorizationPlusRepository>()
            .getHomeMissions();
        return result.fold((failure) => throw failure, (missions) => missions);
      },
      // App-lifetime policy singleton: read, refreshed on each home load,
      // never disposed here.
      childPolicyReader: () => getIt<KidsPolicyController>().value,
      remotePlanEnabled: () => getIt<KidsEnrichmentFlags>().isEnabled(
        KidsEnrichmentFeature.remotePlan,
      ),
      childPolicyRefresh: () => getIt<KidsPolicyController>().reload(),
      inboundRefresh: ({bool force = false}) =>
          getIt<KidsInboundRefresher>().refresh(force: force),
      readingPagesForDayLoader: (day) async {
        if (!getIt.isRegistered<KidsReadingReceiptStore>()) {
          throw StateError('KidsReadingReceiptStore is not registered');
        }
        return getIt<KidsReadingReceiptStore>().pagesOn(
          kidsDayKey(day.toLocal()),
        );
      },
      recentReadingDaysLoader: (before) =>
          getIt<KidsReadingReceiptStore>().recentReadingDays(before),
      pathLoader: () async =>
          (await getIt<MemorizationPlusRepository>().getKidsJourneyPath())
              .getOrElse(() => KidsJourneyPathDefinition.adventure),
      settingsLoader: () async =>
          (await getIt<MemorizationPlusRepository>().getParentSettings()).fold(
            (_) => null,
            (settings) => settings,
          ),
      splitSaver: (surahId, {required whole, stageSize}) =>
          getIt<MemorizationPlusRepository>().setKidsSurahSplit(
            surahId,
            whole: whole,
            stageSize: stageSize,
          ),
      policyLoader: () async {
        final result = await getIt<MemorizationPlusRepository>()
            .getMemorizationProfile();
        return KidsSessionPolicy.forChildAge(
          result.fold((_) => null, (profile) => profile.childAge),
        );
      },
      resumeMissionLoader: () async {
        final datasource = getIt<V2SessionLocalDatasource>();
        final saved = await datasource.getLatestSession(
          audience: MemorizationAudience.kids,
        );
        if (saved == null) return null;
        final phaseIndex = saved.phaseIndex;
        final phaseIsValid =
            phaseIndex >= 0 && phaseIndex < V2SessionPhase.values.length;
        final hasBlock = saved.blockAyahNumbers.isNotEmpty;
        if (!phaseIsValid || !hasBlock) return null;
        final phase = V2SessionPhase.values[phaseIndex];
        if (phase == V2SessionPhase.created || phase.isTerminal) {
          await datasource.clearSession(
            saved.surahId,
            audience: MemorizationAudience.kids,
            review: saved.launchContext.intent == LearningIntent.review,
          );
          return null;
        }
        final currentIndex = saved.currentAyahIndex.clamp(
          0,
          saved.blockAyahNumbers.length - 1,
        );
        return KidsNextMission(
          type: KidsMissionType.resume,
          surahId: saved.surahId,
          ayahNumbers: [saved.blockAyahNumbers[currentIndex]],
        );
      },
      v2Enabled: KidsHifzFeatureFlags.isEnabled(getIt<SharedPreferences>()),
    ),
  );

  getIt.registerLazySingleton<GuardianMilestoneSeenStore>(
    () => GuardianMilestoneSeenStore(
      getIt<SharedPreferences>(),
      getIt<RecordOwnerProvider>(),
    ),
  );
  getIt.registerFactory<FamilyDashboardCubit>(
    () => FamilyDashboardCubit(
      getIt<ParentAccessUsecase>(),
      getIt<ParentRemoteLinkUsecase>(),
      getIt<GetFamilyDashboardUsecase>(),
      accountVerifier: const SupabaseAccountPasswordVerifier(),
      rewards: getIt<ParentRewardUsecase>(),
      guardianSessionActive: () => getIt<GuardianSessionController>().isActive,
      milestoneStore: getIt<GuardianMilestoneSeenStore>(),
      milestonesEnabled: () =>
          getIt.isRegistered<KidsEnrichmentFlags>() &&
          getIt<KidsEnrichmentFlags>().isEnabled(
            KidsEnrichmentFeature.guardianMilestones,
          ),
      ayahCounts: () async => {
        for (final surah in (await getIt<QuranRepository>().getSurahs()).fold(
          (failure) => throw failure,
          (surahs) => surahs,
        ))
          surah.id: surah.ayahCount,
      },
      localCertificates: () =>
          getIt<AchievementService>().getEarnedCertificates(isKids: true),
    ),
  );
  getIt.registerLazySingleton<SimilarAyahCandidateSource>(
    () => ApprovedSimilarAyahCandidateSource(
      quran: getIt<QuranRepository>(),
      readBytes: (path) async {
        final data = await rootBundle.load(path);
        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      },
    ),
  );
  getIt.registerLazySingleton<SimilarAyahAttemptService>(
    () => SimilarAyahAttemptService(
      owner: getIt<RecordOwnerProvider>(),
      barrier: AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
      isEnabled: () => getIt<ExperienceFlags>().isEnabled(
        ExperienceFeature.similarAyahTrainer,
      ),
      readAdultEligibility: () async =>
          (await getIt<MemorizationPlusRepository>().getMemorizationProfile())
              .fold((_) => false, (profile) => profile.isAdult),
      // The source remains unavailable until the manifest approves the index.
      candidates: getIt<SimilarAyahCandidateSource>(),
    ),
  );
  getIt.registerLazySingleton<IsarConfusionPairRepository>(
    () => IsarConfusionPairRepository(
      getIt<Isar>(),
      getIt<RecordOwnerProvider>(),
      AccountDataBarrier.forPreferences(getIt<SharedPreferences>()),
    ),
  );
  getIt.registerFactory<SimilarAyahTrainerCubit>(
    () => SimilarAyahTrainerCubit(
      readPairs: getIt<IsarConfusionPairRepository>().list,
      quran: getIt<QuranRepository>(),
      candidateSource: getIt<SimilarAyahCandidateSource>(),
      // The trainer needs a live authority; with the feature off there is
      // none, which it handles like an unavailable account (fail closed).
      captureAuthority: () =>
          getIt<SimilarAyahAttemptService>().captureAuthority() ??
          (throw const AccountDataUnavailableException()),
      accountChanges: getIt<SimilarAyahAttemptService>().accountChanges,
      readAdultEligibility: () async =>
          (await getIt<MemorizationPlusRepository>().getMemorizationProfile())
              .fold((_) => false, (profile) => profile.isAdult),
      isEnabled: () => getIt<ExperienceFlags>().isEnabled(
        ExperienceFeature.similarAyahTrainer,
      ),
    ),
  );
  registerPrayerReviewDependencies(getIt);
  registerKidsEncouragementDependencies(getIt);
  getIt.registerFactory<MemorizationSessionCubit>(
    () => MemorizationSessionCubit(
      quranRepository: getIt<QuranRepository>(),
      memorizationRepository: getIt<MemorizationPlusRepository>(),
      sessionEngine: getIt<V2SessionEngine>(),
      reviewAdapter: getIt<V2SessionReviewAdapter>(),
      progressAdapter: getIt<V2SessionProgressAdapter>(),
      gamificationAdapter: getIt<V2SessionGamificationAdapter>(),
      reviewOutcomeCommitter: getIt<V2ReviewOutcomeCommitter>(),
      effectOutboxProcessor: getIt<V2ReviewEffectOutboxProcessor>(),
      appSessionService: getIt<AppSessionService>(),
      recitationPassThreshold:
          getIt<SettingsRepository>().getSimilarityThreshold,
      voiceConsent: getIt<RecitationVoiceConsent>(),
      similarAyahAttempts: getIt<SimilarAyahAttemptService>(),
    ),
  );

  getIt.registerSingleton<UnifiedJourneyEngine>(const UnifiedJourneyEngine());

  getIt.registerFactory<HomeCubit>(
    () => HomeCubit.withExtras(
      getIt<GetProgressUsecase>(),
      getIt<GetQuranPageUsecase>(),
      getIt<GetCustomPlanUsecase>(),
      getIt<MemorizationPlusRepository>(),
      getIt<AppSessionService>(),
      getIt<GetActivityHeatmapUsecase>(),
      getIt<MemorizationPathResolver>(),
      getIt<GetSmartCoachRecommendationUsecase>(),
      getIt<UnifiedJourneyEngine>(),
      getIt<SharedPreferences>(),
      getIt<ProgressEventsBus>(),
      getIt<XpService>(),
      getActiveKhatmah: getIt<GetActiveKhatmahUsecase>(),
      getDailyWird: getIt<GetDailyWirdUsecase>(),
      streakRiskEvaluator: getIt<StreakRiskEvaluator>(),
      streakService: getIt<StreakService>(),
      audioResumeStore: getIt<AudioResumeStore>(),
      getAyahOfDay: getIt<GetAyahOfDayUsecase>(),
      prayerTimes: getIt<PrayerTimesService>(),
      companionPreferences: getIt<PrayerCompanionPreferences>(),
      getCompanionSummary: getIt<GetPrayerCompanionDaySummary>(),
      occasionService: getIt<HomeOccasionService>(),
      getRecentActivity: getIt<GetRecentActivityUsecase>(),
    ),
  );
  getIt.registerFactory<StreakCubit>(
    () => StreakCubit(getIt<StreakService>(), getIt<ProgressEventsBus>()),
  );
  getIt.registerFactory<KhatmahCubit>(
    () => KhatmahCubit(
      getIt<GetActiveKhatmahUsecase>(),
      getIt<RecordKhatmahReadingUsecase>(),
      getIt<PauseResumeKhatmahUsecase>(),
      getIt<DeleteKhatmahUsecase>(),
      updateSchedule: getIt<UpdateKhatmahScheduleUsecase>(),
      updateDedication: getIt<UpdateKhatmahDedicationUsecase>(),
    ),
  );
  getIt.registerFactory<KhatmahHistoryCubit>(
    () => KhatmahHistoryCubit(getIt<GetKhatmahHistoryUsecase>()),
  );
  getIt.registerFactory<KhatmahSetupCubit>(
    () => KhatmahSetupCubit(
      getIt<CreateKhatmahUsecase>(),
      deleteKhatmah: getIt<DeleteKhatmahUsecase>(),
    ),
  );
  getIt.registerFactory<KhatmDuaCubit>(
    () => KhatmDuaCubit(getIt<GetKhatmDuaUsecase>()),
  );
}

/// Activate subscriptions only after the startup safety checks and migrations.
Future<void> activateRuntimeDependencies({bool background = false}) async {
  if (!background) await registerHomeWidget(getIt);
  if (!background) await registerGroupKhatmah(getIt);
  if (!background) unawaited(restoreShareGoodSessions(getIt));
}

void activateAuthenticationDependencies() {
  getIt.registerSingleton<AuthCubit>(
    AuthCubit(
      getIt<AuthRepository>(),
      getIt<MemorizationPlusRepository>(),
      getIt<ProgressEventsBus>(),
      getIt<AchievementService>(),
      getIt<CloudSyncQueue>(),
      getIt<SharedPreferences>(),
      getIt<AccountDataReset>(),
      getIt<CloudSyncCoordinator>(),
      switch (getIt<AyahNoteRepository>()) {
        final AyahNoteClaimer claimer => claimer,
        _ => null,
      },
      true,
    ),
    dispose: (value) => value.close(),
  );
}
