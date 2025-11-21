import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/constants/dio_cache_options.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/events/data/sources/remote/mec_shortcode_api_service.dart';
import 'package:mobile/features/events/data/models/mec_shortcode_event_model.dart';
import 'package:mobile/features/events/domain/repositories/mec_shortcode_events_repository.dart';

class MecShortcodeEventsRepositoryImpl implements MecShortcodeEventsRepository {
  final MecShortcodeApiService mecShortcodeApiService;
  final Map<int, List<MECShortCodeEventModel>> _cachedEvents = <int, List<MECShortCodeEventModel>>{};
  final int _maxCacheSize = 50;

  MecShortcodeEventsRepositoryImpl(this.mecShortcodeApiService);

  void _evictOldestEntry() {
    if (_cachedEvents.length >= _maxCacheSize) {
      final oldestKey = _cachedEvents.keys.first;
      _cachedEvents.remove(oldestKey);
    }
  }
  @override
  Future<DataState<List<MECShortCodeEventModel>>> getMecShortcodeEvents(
      int eventCode) async {
    if (_cachedEvents[eventCode] != null &&
        _cachedEvents[eventCode]!.isNotEmpty) {
      return DataSuccess(_cachedEvents[eventCode]!);
    }
    try {
      final jetQueenEventsResponse = await mecShortcodeApiService
          .getMecShortcodeEvents(eventCode.toString(),
              options: eventsCacheOptions.toOptions());
      if (jetQueenEventsResponse.response.statusCode != 200) {
        return DataFailed(
          JetLagException(
            'Failed to fetch events',
          ),
        );
      }

      _evictOldestEntry();
      _cachedEvents[eventCode] = jetQueenEventsResponse.data;

      return DataSuccess(_cachedEvents[eventCode]!);
    } on DioException catch (e) {
      return DataFailed(
        JetLagException(
          'Error occurred while fetching events: ${e.message}',
        ),
      );
    }
  }

  @override
  Future<DataState<List<MECShortCodeEventModel>>> revalidate(
      int eventCode) async {
    _cachedEvents.remove(eventCode);
    return await getMecShortcodeEvents(eventCode);
  }
}
