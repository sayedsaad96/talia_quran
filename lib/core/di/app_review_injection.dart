import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/app_review/data/datasources/review_local_store.dart';
import '../../features/app_review/data/repositories/in_app_review_repository_impl.dart';
import '../../features/app_review/domain/repositories/review_repository.dart';
import '../../features/app_review/presentation/cubits/review_prompt_cubit.dart';

void registerAppReview(GetIt getIt) {
  getIt.registerLazySingleton(
    () => ReviewLocalStore(getIt<SharedPreferences>()),
  );
  getIt.registerLazySingleton<ReviewRepository>(
    () => InAppReviewRepositoryImpl(),
  );
  getIt.registerLazySingleton(
    () => ReviewPromptCubit(store: getIt(), repository: getIt()),
    dispose: (cubit) => cubit.close(),
  );
}
