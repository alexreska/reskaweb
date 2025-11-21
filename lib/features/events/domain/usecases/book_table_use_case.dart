import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/core/usecase/use_case.dart';
import 'package:mobile/features/events/domain/repositories/book_table_repository.dart';

class BookTableParams {
  final int eventId;
  final String phoneNumber;
  final int numberOfGuests;
  final String? message;

  const BookTableParams({
    required this.eventId,
    required this.phoneNumber,
    required this.numberOfGuests,
    this.message,
  });
}

class BookTableUseCase implements UseCase<DataState<void>, BookTableParams> {
  final BookTableRepository _bookTableRepository;

  BookTableUseCase(this._bookTableRepository);

  @override
  Future<DataState<void>> call(BookTableParams params) async {
    return _bookTableRepository.bookTable(
      eventId: params.eventId,
      phoneNumber: params.phoneNumber,
      numberOfGuests: params.numberOfGuests,
      numberOfPeople:
          params.numberOfGuests, // Same as numberOfGuests for consistency
      message: params.message,
    );
  }
}
