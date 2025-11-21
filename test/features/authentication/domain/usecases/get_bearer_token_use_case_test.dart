import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:mobile/features/authentication/data/source/remote/wp_jwt_api_service.dart';
import 'package:mobile/features/authentication/domain/usecases/get_bearer_token_use_case.dart';
import '../../../../mocks/mock_jwt_local_service.dart';

// Mock dependencies
class MockWpJwtApiService extends Mock implements WpJwtApiService {}
class MockLogger extends Mock implements Logger {}

void main() {
  late GetBearerTokenUseCase getBearerTokenUseCase;
  late AuthenticationRepositoryImpl authenticationRepository;
  late MockJwtLocalService mockJwtLocalService;
  late MockWpJwtApiService mockWpJwtApiService;
  late MockLogger mockLogger;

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
    getBearerTokenUseCase = GetBearerTokenUseCase(authenticationRepository);
  });

  tearDown(() {
    GetIt.I.reset();
  });

  group('GetBearerTokenUseCase', () {
    test('should return DataSuccess with token when token exists', () async {
      // Arrange
      const testToken = 'valid_jwt_token';
      when(() => mockJwtLocalService.getToken()).thenAnswer((_) async => testToken);

      // Act
      final result = await getBearerTokenUseCase();

      // Assert
      expect(result, isA<DataSuccess<String>>());
      expect(result.data, testToken);
      verify(() => mockJwtLocalService.getToken()).called(1);
      verify(() => mockLogger.i('Token retrieved successfully')).called(1);
    });

    test('should return DataFailed when exception occurs', () async {
      // Arrange
      final exception = Exception('Storage error');
      when(() => mockJwtLocalService.getToken()).thenThrow(exception);

      // Act
      final result = await getBearerTokenUseCase();

      // Assert
      expect(result, isA<DataFailed<String>>());
      expect((result as DataFailed).exception?.message, contains('Not Authenticated'));
      verify(() => mockJwtLocalService.getToken()).called(1);
      // The repository logs the error before rethrowing/wrapping? 
      // Actually repo catches it and returns DataFailed, but UseCase also has a try-catch.
      // Let's check the flow:
      // Repo.getBearerToken catches error -> logs error -> returns DataFailed
      // UseCase calls repo -> gets DataFailed -> returns DataFailed
      
      verify(() => mockLogger.e(any<String>())).called(1);
    });

    test('should return DataSuccess with empty string when token is empty', () async {
      // Arrange
      const emptyToken = '';
      when(() => mockJwtLocalService.getToken()).thenAnswer((_) async => emptyToken);

      // Act
      final result = await getBearerTokenUseCase();

      // Assert
      expect(result, isA<DataSuccess<String>>());
      expect(result.data, emptyToken);
      verify(() => mockJwtLocalService.getToken()).called(1);
      verify(() => mockLogger.i('Token retrieved successfully')).called(1);
    });

    test('should propagate DataFailed from repository', () async {
      // Arrange
      // Simulate repository returning DataFailed (which happens when getToken throws)
      final exception = Exception('Storage access denied');
      when(() => mockJwtLocalService.getToken()).thenThrow(exception);

      // Act
      final result = await getBearerTokenUseCase();

      // Assert
      expect(result, isA<DataFailed<String>>());
      expect((result as DataFailed).exception?.message, contains('Not Authenticated'));
      verify(() => mockJwtLocalService.getToken()).called(1);
      verify(() => mockLogger.e(any<String>())).called(1);
    });
  });
}
