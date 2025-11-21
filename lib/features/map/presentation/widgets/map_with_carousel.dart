import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mobile/features/map/presentation/bloc/map_markers_cubit.dart';
import 'package:mobile/features/map/presentation/bloc/map_markers_state.dart';
import 'package:mobile/features/map/domain/entities/map_marker_entity.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_bloc.dart';
import 'package:mobile/features/memberships/presentation/bloc/current_account/current_membership_states.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/disco/remote_disco_mec_events_bloc.dart';
import 'package:mobile/features/events/presentation/bloc/loyalties/remote_loyalties_mec_events_bloc.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:sanitize_html/sanitize_html.dart';
import 'package:mobile/features/map/presentation/map_style.dart';
import 'package:html/parser.dart' show parseFragment;

class MapWithCarousel extends StatefulWidget {
  const MapWithCarousel({super.key, this.height, this.onCardTap});

  final double? height;
  final void Function(MapMarkerEntity)? onCardTap;

  @override
  State<MapWithCarousel> createState() => _MapWithCarouselState();
}

class _MapWithCarouselState extends State<MapWithCarousel> {
  final Completer<GoogleMapController> _controller = Completer();
  final Set<Marker> _markers = {};
  final List<MapMarkerEntity> _markerEntities = [];
  LatLng _initialTarget = const LatLng(25.2048, 55.2708);
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1.0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadMarkers());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _maybeLoadMarkers() {
    final membershipState = context.read<CurrentMembershipBloc>().state;
    MembershipLevel level = MembershipLevel.unAuthenticated;
    if (membershipState is CurrentMembershipFetched) {
      level = getMembershipLevelFromId(membershipState.data);
    }
    try {
      context.read<MapMarkersCubit>().loadFor(level);
    } catch (_) {}
  }

  Future<void> _animateToMarkerIndex(int index) async {
    if (index < 0 || index >= _markerEntities.length) return;
    final m = _markerEntities[index];
    try {
      final controller = await _controller.future;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(m.latitude, m.longitude), zoom: 14),
        ),
      );
    } catch (_) {}
  }

  String _plainFromHtml(String? html) {
    if (html == null || html.isEmpty) return '';
    final sanitized = sanitizeHtml(html);
    return parseFragment(sanitized).text ?? '';
  }

  BitmapDescriptor _bitmapForType(MapMarkerType type) {
    switch (type) {
      case MapMarkerType.disco:
        return BitmapDescriptor.defaultMarker;
      case MapMarkerType.loyalty:
        return BitmapDescriptor.defaultMarker;
      case MapMarkerType.sponsor:
        return BitmapDescriptor.defaultMarker;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<CurrentMembershipBloc, CurrentMembershipStates>(
          listener: (context, membershipState) {
            final level = membershipState is CurrentMembershipFetched
                ? getMembershipLevelFromId(membershipState.data)
                : MembershipLevel.unAuthenticated;
            try {
              context.read<MapMarkersCubit>().loadFor(level);
            } catch (_) {}
          },
        ),
        BlocListener<RemoteSponsorsBloc, dynamic>(
          listener: (_, _) => _maybeLoadMarkers(),
        ),
        BlocListener<RemoteDiscoMecEventsBloc, dynamic>(
          listener: (_, _) => _maybeLoadMarkers(),
        ),
        BlocListener<RemoteLoyaltiesMecEventsBloc, dynamic>(
          listener: (_, _) => _maybeLoadMarkers(),
        ),
      ],
      child: BlocConsumer<MapMarkersCubit, MapMarkersState>(
        listener: (_, state) {
          if (state is MapMarkersLoaded) {
            _markers.clear();
            LatLng? first;
            _markerEntities.clear();
            for (final m in state.markers) {
              final pos = LatLng(m.latitude, m.longitude);
              first ??= pos;
              _markerEntities.add(m);
              _markers.add(
                Marker(
                  markerId: MarkerId(m.id),
                  position: pos,
                  icon: _bitmapForType(m.type),
                  onTap: () {
                    final idx = state.markers.indexWhere((me) => me.id == m.id);
                    if (idx != -1) {
                      if (_markerEntities.isNotEmpty &&
                          _pageController.hasClients) {
                        try {
                          final current = (_pageController.page?.round() ?? 0);
                          final base =
                              current - (current % _markerEntities.length);
                          final target = base + idx;
                          _pageController.animateToPage(
                            target,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        } catch (_) {}
                      } else if (_markerEntities.isNotEmpty) {
                        try {
                          final center =
                              1000000 - (1000000 % _markerEntities.length);
                          final target = center + idx;
                          _pageController.jumpToPage(target);
                        } catch (_) {}
                      }
                      _animateToMarkerIndex(idx);
                    }
                  },
                ),
              );
            }
            setState(() {
              if (first != null) _initialTarget = first;
              if (_markerEntities.isNotEmpty && _pageController.hasClients) {
                final center = 1000000 - (1000000 % _markerEntities.length);
                _pageController.jumpToPage(center);
              }
            });
          }
        },
        builder: (context, state) {
          final content = Stack(
            fit: StackFit.expand,
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _initialTarget,
                  zoom: 11,
                ),
                markers: _markers,
                compassEnabled: true,
                tiltGesturesEnabled: true,
                mapToolbarEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: true,
                onMapCreated: (GoogleMapController controller) {
                  if (!_controller.isCompleted) {
                    _controller.complete(controller);
                  }
                },
                style: mapStyleForBrightness(theme.brightness),
              ),
              if (state is MapMarkersLoading && _markers.isEmpty)
                Container(
                  color: theme.colorScheme.surface.withValues(alpha: 0.6),
                  child: const Center(child: CircularProgressIndicator()),
                ),
              if (state is MapMarkersError && _markers.isEmpty)
                Container(
                  color: theme.colorScheme.surface.withValues(alpha: 0.7),
                  alignment: Alignment.center,
                  child: Text(
                    state.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (_markerEntities.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: SizedBox(
                    height: 150,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _markerEntities.isEmpty
                          ? 0
                          : 1000000000, // loop
                      pageSnapping: true,
                      onPageChanged: (virtualIndex) {
                        if (_markerEntities.isEmpty) return;
                        final idx = virtualIndex % _markerEntities.length;
                        _animateToMarkerIndex(idx);
                      },
                      itemBuilder: (context, virtualIndex) {
                        if (_markerEntities.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final index = virtualIndex % _markerEntities.length;
                        final m = _markerEntities[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: GestureDetector(
                            onTap: () async {
                              final current = (_pageController.hasClients
                                  ? _pageController.page?.round() ?? 0
                                  : 0);
                              if (_pageController.hasClients) {
                                final base =
                                    current -
                                    (current % _markerEntities.length);
                                final target = base + index;
                                _pageController.animateToPage(
                                  target,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                              await _animateToMarkerIndex(index);
                              widget.onCardTap?.call(m);
                            },
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width - 48,
                              child: Card(
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _plainFromHtml(m.title),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color:
                                                  theme.colorScheme.onSurface,
                                            ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      if (m.snippet != null)
                                        Text(
                                          _plainFromHtml(m.snippet),
                                          style: theme.textTheme.bodySmall,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      const Spacer(),
                                      if (m.address != null)
                                        Text(
                                          m.address!,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );

          final widgetContent = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: widget.height ?? MediaQuery.of(context).size.height,
                child: content,
              ),
            ),
          );

          return widget.height != null ? widgetContent : content;
        },
      ),
    );
  }
}
