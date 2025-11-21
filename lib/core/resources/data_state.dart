import 'package:mobile/configs/errors/errors.dart';

abstract class DataState<T> {
  final T? data;
  final JetLagException? exception;

  DataState({this.data, this.exception});
}

class DataSuccess<T> extends DataState<T> {
  DataSuccess(T data) : super(data: data);
}

class DataFailed<T> extends DataState<T> {
  DataFailed(JetLagException exception) : super(exception: exception);
}
