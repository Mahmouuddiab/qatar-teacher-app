import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/cache/cache_helper.dart';
import 'package:qatar_teachers/core/error/app_exception.dart';
import 'package:qatar_teachers/core/error/failure.dart';
import 'package:qatar_teachers/core/params/update_profile_params.dart';
import '../../data/data source/student_profile_ds.dart';
import '../../data/repository/student_profile_repository_impl.dart';
import '../../domain/entities/student_profile_entity.dart';
import '../../domain/repository/student_profile_repository.dart';
import '../../domain/usecase/get_student_profile_usecase.dart';
import '../../domain/usecase/update_student_profile_usecase.dart';
import '../../domain/usecase/logout_student_usecase.dart';

final studentProfileDsProvider = Provider<StudentProfileDs>(
  (ref) => StudentProfileDsImpl(),
);

final studentProfileRepositoryProvider = Provider<StudentProfileRepository>(
  (ref) => StudentProfileRepositoryImpl(ref.watch(studentProfileDsProvider)),
);

final getStudentProfileUseCaseProvider = Provider<GetStudentProfileUseCase>(
  (ref) =>
      GetStudentProfileUseCase(ref.watch(studentProfileRepositoryProvider)),
);

final logoutStudentUseCaseProvider = Provider<LogoutStudentUseCase>(
  (ref) => LogoutStudentUseCase(ref.watch(studentProfileRepositoryProvider)),
);

final updateStudentProfileUseCaseProvider =
    Provider<UpdateStudentProfileUseCase>(
      (ref) => UpdateStudentProfileUseCase(
        ref.watch(studentProfileRepositoryProvider),
      ),
    );

/// Not autoDispose: the home greeting and the profile tab share one request.
/// Invalidate it in the login success handler so another account never sees
/// this one's data.
final studentProfileProvider = FutureProvider<StudentProfileEntity>((
  ref,
) async {
  if (!await CacheHelper.isLoggedIn()) {
    throw StateError('Not logged in');
  }
  return ref.read(getStudentProfileUseCaseProvider)();
});

/// State = "saving in progress". `update` returns an error message, or null
/// on success, and refreshes the profile when it succeeds.
class UpdateProfileNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<String?> update(UpdateProfileParams params) async {
    if (state) return null;
    state = true;
    try {
      await ref.read(updateStudentProfileUseCaseProvider)(params);
      ref.invalidate(studentProfileProvider);
      return null;
    } on AppException catch (e) {
      return e.message;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'Failed to update profile';
    } finally {
      state = false;
    }
  }
}

final updateProfileProvider = NotifierProvider<UpdateProfileNotifier, bool>(
  UpdateProfileNotifier.new,
);

class LogoutNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> logout() async {
    if (state) return;
    state = true;
    try {
      // Best effort: the server call may fail (offline, expired token),
      // but the user must still be logged out locally.
      await ref.read(logoutStudentUseCaseProvider)();
    } catch (_) {
      // ignored on purpose
    } finally {
      // Runs after the API call, which needs the token for withAuth: true.
      await CacheHelper.clearToken();
      state = false;
    }
  }
}

final logoutProvider = NotifierProvider<LogoutNotifier, bool>(
  LogoutNotifier.new,
);
