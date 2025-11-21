import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/events/domain/usecases/book_table_use_case.dart';
import 'package:mobile/features/events/presentation/bloc/book_table/book_table_event.dart';
import 'package:mobile/features/events/presentation/bloc/book_table/book_table_state.dart';
import 'package:mobile/injected_container.dart';

class BookTableBloc extends Bloc<BookTableEvent, BookTableState> {
  final BookTableUseCase _bookTableUseCase;

  BookTableBloc({
    required BookTableUseCase bookTableUseCase,
  })  : _bookTableUseCase = bookTableUseCase,
        super(const BookTableInitial()) {
    on<BookTableSubmitted>(_onBookTableSubmitted);
    on<BookTableReset>(_onBookTableReset);
  }

  Future<void> _onBookTableSubmitted(
    BookTableSubmitted event,
    Emitter<BookTableState> emit,
  ) async {
    emit(const BookTableLoading());

    injector<Logger>().i('BookTableBloc: Submitting table booking request');
    injector<Logger>().i('Event ID: ${event.eventId}');
    injector<Logger>().i('Phone: ${event.phoneNumber}');
    injector<Logger>().i('Guests: ${event.numberOfGuests}');

    try {
      final params = BookTableParams(
        eventId: event.eventId,
        phoneNumber: event.phoneNumber,
        numberOfGuests: event.numberOfGuests,
        message: event.message,
      );

      final result = await _bookTableUseCase(params);

      if (result is DataSuccess) {
        injector<Logger>().i('BookTableBloc: Table booking successful');
        emit(const BookTableSuccess());
      } else if (result is DataFailed) {
        injector<Logger>().e(
          'BookTableBloc: Table booking failed: ${result.exception?.message}',
        );
        emit(BookTableError(result.exception!));
      }
    } catch (e) {
      injector<Logger>().e('BookTableBloc: Unexpected error: $e');
      emit(BookTableError(
        JetLagException('An unexpected error occurred while booking the table'),
      ));
    }
  }

  void _onBookTableReset(
    BookTableReset event,
    Emitter<BookTableState> emit,
  ) {
    emit(const BookTableInitial());
  }
}
