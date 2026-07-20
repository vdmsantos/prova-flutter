import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_radar/core/usecase/no_params.dart';
import 'package:task_radar/features/feature_flags/domain/usecases/get_feature_flags_usecase.dart';
import 'package:task_radar/features/feature_flags/presentation/cubit/feature_flag_state.dart';

class FeatureFlagCubit extends Cubit<FeatureFlagState> {
  final GetFeatureFlagsUseCase _getFeatureFlagsUseCase;

  FeatureFlagCubit({required GetFeatureFlagsUseCase getFeatureFlagsUseCase})
    : _getFeatureFlagsUseCase = getFeatureFlagsUseCase,
      super(const FeatureFlagState());

  Future<void> loadFlags() async {
    emit(state.copyWith(status: FeatureFlagStatus.loading));
    final result = await _getFeatureFlagsUseCase(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: FeatureFlagStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (flags) =>
          emit(state.copyWith(status: FeatureFlagStatus.loaded, flags: flags)),
    );
  }
}
