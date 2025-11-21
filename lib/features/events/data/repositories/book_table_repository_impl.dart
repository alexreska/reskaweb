import 'package:dio/dio.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/events/data/sources/remote/book_table_api_service.dart';
import 'package:mobile/features/events/domain/repositories/book_table_repository.dart';

class BookTableRepositoryImpl implements BookTableRepository {
  final BookTableApiService apiService;

  BookTableRepositoryImpl({required this.apiService});

  @override
  Future<DataState<void>> bookTable({
    String? message,
    required int eventId,
    required String phoneNumber,
    required int numberOfGuests,
    required int numberOfPeople,
  }) async {
    try {
      final response = await apiService.bookTable(
        BodyBook(
          eventId: eventId,
          phoneNumber: phoneNumber,
          numberOfGuests: numberOfGuests,
          message: message,
        ),
      );

      if (response.response.statusCode == 200 &&
          response.data.success == true) {
        return DataSuccess(null);
      } else {
        return DataFailed(
            JetLagException(response.data.message ?? 'Failed to book table'));
      }
    } on DioException catch (e) {
      return DataFailed(
        JetLagException(
          e.response?.data['message'] ?? 'Failed to book table',
          statusCode: e.response?.statusCode,
        ),
      );
    }
  }
}
