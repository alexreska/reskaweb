import 'package:mobile/configs/errors/errors.dart';

abstract class BookTableState {
  const BookTableState();
}

class BookTableInitial extends BookTableState {
  const BookTableInitial();
}

class BookTableLoading extends BookTableState {
  const BookTableLoading();
}

class BookTableSuccess extends BookTableState {
  const BookTableSuccess();
}

class BookTableError extends BookTableState {
  final JetLagException exception;

  const BookTableError(this.exception);
}
