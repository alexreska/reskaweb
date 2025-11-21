import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:retrofit/retrofit.dart';

part 'book_table_api_service.g.dart';

class BodyBook {
  final int eventId;
  final String phoneNumber;
  final int numberOfGuests;
  final String? message;

  const BodyBook({
    required this.eventId,
    required this.phoneNumber,
    required this.numberOfGuests,
    this.message,
  });

  Map<String, dynamic> toJson() => {
        'event_id': eventId,
        'phone_number': phoneNumber,
        'number_of_guests': numberOfGuests,
        if (message != null) 'message': message,
      };
}

class Result {
  final String? code;
  final bool? success;
  final String? message;

  final Map<String, dynamic>? data;

  const Result({
    this.code,
    this.success,
    this.message,
    this.data,
  });

  factory Result.fromJson(Map<String, dynamic> json) {
    return Result(
      code: json['code'] as String?,
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] as Map<String, dynamic>?,
    );
  }
}

@RestApi(baseUrl: baseUrl)
abstract class BookTableApiService {
  factory BookTableApiService(Dio dio,
      {String baseUrl, ParseErrorLogger errorLogger}) = _BookTableApiService;

  @POST('/custom/v1/account/book-disco-event')
  Future<HttpResponse<Result>> bookTable(@Body() BodyBook body);
}
