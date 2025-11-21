import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/data/models/wp_jwt_response_model.dart';
import 'package:mobile/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:mobile/features/authentication/data/source/remote/wp_jwt_api_service.dart';
import 'package:mobile/features/authentication/domain/usecases/authenticate_use_case.dart';
import 'package:retrofit/retrofit.dart';

import '../../../../mocks/mock_jwt_local_service.dart';

// Mock dependencies
class MockWpJwtApiService extends Mock implements WpJwtApiService {}
class MockLogger extends Mock implements Logger {}

// Fake classes for arguments
class FakeAuthenticateBody extends Fake implements AuthenticateBody {}

void main() {
  late AuthenticateUseCase authenticateUseCase;
  late AuthenticationRepositoryImpl authenticationRepository;
  late MockJwtLocalService mockJwtLocalService;
  late MockWpJwtApiService mockWpJwtApiService;
  late MockLogger mockLogger;

  setUpAll(() {
    registerFallbackValue(FakeAuthenticateBody());
  });

  setUp(() async {
    // Setup GetIt for Logger injection
    await GetIt.I.reset();
    mockLogger = MockLogger();
    GetIt.I.registerSingleton<Logger>(mockLogger);

    // Initialize mocks
    mockJwtLocalService = MockJwtLocalService();
    mockWpJwtApiService = MockWpJwtApiService();

    // Initialize Repository with mocks
    authenticationRepository = AuthenticationRepositoryImpl(
      jwtLocalService: mockJwtLocalService,
      wpJwtApiService: mockWpJwtApiService,
    );

    // Initialize UseCase with Repository
    authenticateUseCase = AuthenticateUseCase(authenticationRepository);
  });

  tearDown(() {
    GetIt.I.reset();
  });

  group('AuthenticateUseCase', () {
    const testUsername = 'testuser';
    const testPassword = 'password123';
    const testToken = 'valid.jwt.token';
    
    final testSuccessResponse = WpJwtSuccessResponseModel(
      token: testToken,
      email: 'test@example.com',
      nicename: 'testuser',
      displayName: 'Test User',
    );

    test('should return DataSuccess when authentication is successful', () async {
      // Arrange
      final httpResponse = HttpResponse(
        testSuccessResponse,
        Response(
          data: {'token': testToken}, // Minimal data for response
          statusCode: 200,
          requestOptions: RequestOptions(path: '/token'),
        ),
      );

      when(() => mockWpJwtApiService.authenticate(any()))
          .thenAnswer((_) async => httpResponse);
      
      when(() => mockJwtLocalService.saveToken(any()))
          .thenAnswer((_) async => {});

      // Act
      final result = await authenticateUseCase(
        username: testUsername,
        password: testPassword,
      );

      // Assert
      expect(result, isA<DataSuccess>());
      expect(result.data, testSuccessResponse);
      verify(() => mockWpJwtApiService.authenticate(any())).called(1);
      verify(() => mockJwtLocalService.saveToken(testToken)).called(1);
    });

    test('should return DataFailed when authentication fails (401)', () async {
      // Arrange
      final httpResponse = HttpResponse(
        testSuccessResponse, // Data might be ignored if status is not 200, but we need to provide something matching the type
        Response(
          data: {'message': 'Invalid credentials'},
          statusCode: 401,
          requestOptions: RequestOptions(path: '/token'),
        ),
      );

      when(() => mockWpJwtApiService.authenticate(any()))
          .thenAnswer((_) async => httpResponse);

      // Act
      final result = await authenticateUseCase(
        username: testUsername,
        password: testPassword,
      );

      // Assert
      expect(result, isA<DataFailed>());
      expect((result as DataFailed).exception?.message, contains('Invalid credentials'));
      verify(() => mockWpJwtApiService.authenticate(any())).called(1);
      verifyNever(() => mockJwtLocalService.saveToken(any()));
    });

    test('should return DataFailed when network error occurs', () async {
      // Arrange
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/token'),
        error: 'Network Error',
        type: DioExceptionType.connectionError,
      );

      when(() => mockWpJwtApiService.authenticate(any()))
          .thenThrow(dioException);

      // Act
      final result = await authenticateUseCase(
        username: testUsername,
        password: testPassword,
      );

      // Assert
      expect(result, isA<DataFailed>());
      // The repository catches DioException and wraps it. 
      // The message usually comes from JetLagException.fromDioException or the repo's custom handling.
      // In repo: "Network error occurred"
      expect((result as DataFailed).exception?.message, contains('Network error occurred'));
      verify(() => mockWpJwtApiService.authenticate(any())).called(1);
      verifyNever(() => mockJwtLocalService.saveToken(any()));
    });
  });
}
