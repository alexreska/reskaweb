import 'package:mobile/core/resources/data_state.dart';

abstract class BookTableRepository {
  Future<DataState<void>> bookTable({
    String? message,
    required int eventId,
    required String phoneNumber,
    required int numberOfGuests,
    required int numberOfPeople,
  });
}
