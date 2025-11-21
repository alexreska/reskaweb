import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/map/domain/entities/map_marker_entity.dart';
import 'package:mobile/features/map/domain/usecase/get_markers_from_membership.dart';
import 'package:mobile/features/map/presentation/bloc/map_markers_state.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';

class MapMarkersCubit extends Cubit<MapMarkersState> {
  final GetMarkersFromMembershipUseCase _useCase;

  MapMarkersCubit(this._useCase) : super(const MapMarkersLoading());

  Future<void> loadFor(MembershipLevel level) async {
    emit(const MapMarkersLoading());
    try {
      // Protect against long-running or throwing use-cases
      final res = await _useCase(level).timeout(
        const Duration(seconds: 12),
      );

      if (res is DataSuccess<List<MapMarkerEntity>>) {
        emit(MapMarkersLoaded(res.data ?? const []));
      } else if (res is DataFailed<List<MapMarkerEntity>>) {
        emit(MapMarkersError(res.exception?.message ?? 'Failed loading markers'));
      } else {
        emit(const MapMarkersError('Unknown error'));
      }
    } on TimeoutException catch (_) {
      emit(const MapMarkersError('Markers request timed out'));
    } catch (e) {
      // Unexpected error from the use-case: emit an error state so the UI
      // doesn't remain in a loading state indefinitely.
      emit(MapMarkersError(e.toString()));
    }
  }
}
