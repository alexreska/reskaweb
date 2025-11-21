import 'package:intl/intl.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/core/usecase/use_case.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';
import 'package:mobile/features/events/domain/usecases/get_mec_short_code_events_use_case.dart';
import 'package:mobile/features/map/domain/entities/map_marker_entity.dart';
import 'package:mobile/features/memberships/domain/entities/membership_levels.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';
import 'package:mobile/features/sponsors/domain/usecases/get_sponsors_use_cases.dart';
import 'package:sanitize_html/sanitize_html.dart';

/// Input: MembershipLevel
/// Output: DataState of a list of MapMarkerEntity combining Disco, Loyalty, Sponsors
/// Rules matrix:
/// - UnAuth/Traveler/GlamJet: Disco only
/// - CabinKing: Disco + Sponsors
/// - JetQueen: Disco + Loyalty + Sponsors
class GetMarkersFromMembershipUseCase
    implements UseCase<DataState<List<MapMarkerEntity>>, MembershipLevel> {
  final GetMecShortcodeEventsUseCase _getMecShortcodeEventsUseCase;
  final GetSponsorsUseCases _getSponsorsUseCases;

  GetMarkersFromMembershipUseCase(
    this._getMecShortcodeEventsUseCase,
    this._getSponsorsUseCases,
  );

  @override
  Future<DataState<List<MapMarkerEntity>>> call(MembershipLevel level) async {
    try {
      final permissions = _rulesFor(level);

      // Load data in parallel according to permissions
      final futures = <Future>[];
      Future<DataState<List<MECShortCodeEventEntity>>>? discoF;
      Future<DataState<List<MECShortCodeEventEntity>>>? loyaltyF;
      Future<DataState<List<SponsorWithFeaturedEntity>>>? sponsorsF;

      if (permissions.showDisco) {
        discoF = _getMecShortcodeEventsUseCase(6118); // discoEventsCode
        futures.add(discoF);
      }
      if (permissions.showLoyalty) {
        loyaltyF = _getMecShortcodeEventsUseCase(6092); // loyaltiesEventsCode
        futures.add(loyaltyF);
      }
      if (permissions.showSponsors) {
        sponsorsF = _getSponsorsUseCases(null);
        futures.add(sponsorsF);
      }

      if (futures.isEmpty) {
        return DataSuccess(const <MapMarkerEntity>[]);
      }

      await Future.wait(futures);

      final markers = <MapMarkerEntity>[];
      final dateFmt = DateFormat('EEE, MMM d • h:mm a');

      if (discoF != null) {
        final res = await discoF;
        if (res is DataSuccess<List<MECShortCodeEventEntity>> &&
            res.data != null) {
          for (final e in res.data!) {
            final loc = _firstValidLocation(e);
            if (loc == null) continue;
            final date = e.start;
            final dateStr = date != null ? dateFmt.format(date) : null;
            markers.add(
              MapMarkerEntity(
                id: 'disco-${e.id}',
                latitude: loc.$1,
                longitude: loc.$2,
                title: sanitizeHtml(e.title),
                snippet: dateStr,
                type: MapMarkerType.disco,
                sourceId: e.id,
                address: loc.$3,
              ),
            );
          }
        }
      }

      if (loyaltyF != null) {
        final res = await loyaltyF;
        if (res is DataSuccess<List<MECShortCodeEventEntity>> &&
            res.data != null) {
          for (final e in res.data!) {
            final loc = _firstValidLocation(e);
            if (loc == null) continue;
            final date = e.start;
            final dateStr = date != null ? dateFmt.format(date) : null;
            markers.add(
              MapMarkerEntity(
                id: 'dinner-${e.id}',
                latitude: loc.$1,
                longitude: loc.$2,
                title: sanitizeHtml(e.title),
                snippet: dateStr,
                type: MapMarkerType.loyalty,
                sourceId: e.id,
                address: loc.$3,
              ),
            );
          }
        }
      }

      if (sponsorsF != null) {
        final res = await sponsorsF;
        if (res is DataSuccess<List<SponsorWithFeaturedEntity>> &&
            res.data != null) {
          for (final s in res.data!) {
            final addr = s.sponsor.customFields.address;
            final geo = (s.sponsor.customFields.latitude != 0 &&
                    s.sponsor.customFields.longitude != 0)
                ? (s.sponsor.customFields.latitude,
                    s.sponsor.customFields.longitude)
                : null;
            if (geo == null) continue;
            markers.add(
              MapMarkerEntity(
                id: 'sponsor-${s.sponsor.id}',
                latitude: geo.$1,
                longitude: geo.$2,
                title: sanitizeHtml(s.sponsor.title.rendered),
                snippet: s.sponsor.customFields.website,
                type: MapMarkerType.sponsor,
                sourceId: s.sponsor.id,
                address: addr,
              ),
            );
          }
        }
      }

      return DataSuccess(markers);
    } catch (e) {
      return DataFailed<List<MapMarkerEntity>>(
        JetLagException(
          'Failed to build map markers',
          type: ErrorType.unknown,
          originalError: e,
        ),
      );
    }
  }

  // Rules matrix based on the prompt
  _Permissions _rulesFor(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.unAuthenticated:
      case MembershipLevel.traveler:
      case MembershipLevel.glamJet:
        return const _Permissions(showDisco: true);
      case MembershipLevel.cabinKing:
        return const _Permissions(showDisco: true, showSponsors: true);
      case MembershipLevel.jetQueen:
        return const _Permissions(
            showDisco: true, showLoyalty: true, showSponsors: true);
    }
  }

  // Extract first valid location from event
  (double, double, String?)? _firstValidLocation(MECShortCodeEventEntity e) {
    if (e.locations.isEmpty) return null;
    final loc = e.locations.values.first;
    final lat = double.tryParse(loc.latitude);
    final lng = double.tryParse(loc.longitude);
    if (lat == null || lng == null) return null;
    return (lat, lng, loc.address);
  }

  // No local title cleaning needed; use sanitizeHtml where required.
}

class _Permissions {
  final bool showDisco;
  final bool showLoyalty;
  final bool showSponsors;
  const _Permissions({
    this.showDisco = false,
    this.showLoyalty = false,
    this.showSponsors = false,
  });
}
