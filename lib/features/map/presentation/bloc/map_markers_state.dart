import 'package:equatable/equatable.dart';
import 'package:mobile/features/map/domain/entities/map_marker_entity.dart';

abstract class MapMarkersState extends Equatable {
  const MapMarkersState();
  @override
  List<Object?> get props => [];
}

class MapMarkersLoading extends MapMarkersState {
  const MapMarkersLoading();
}

class MapMarkersLoaded extends MapMarkersState {
  final List<MapMarkerEntity> markers;
  const MapMarkersLoaded(this.markers);

  @override
  List<Object?> get props => [markers];
}

class MapMarkersError extends MapMarkersState {
  final String message;
  const MapMarkersError(this.message);

  @override
  List<Object?> get props => [message];
}
