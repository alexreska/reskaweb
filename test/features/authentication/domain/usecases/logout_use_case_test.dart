import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:mobile/features/authentication/data/source/remote/wp_jwt_api_service.dart';
import 'package:mobile/features/authentication/domain/usecases/logout_use_case.dart';

import '../../../../mocks/mock_jwt_local_service.dart';

// Mock dependencies
class MockWpJwtApiService extends Mock implements WpJwtApiService {}
class MockLogger extends Mock implements Logger {}

void main() {
  late LogoutUseCase logoutUseCase;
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
    logoutUseCase = LogoutUseCase(authenticationRepository);
  });

  tearDown(() {
    GetIt.I.reset();
  });

  group('LogoutUseCase', () {
    test('should return DataSuccess when logout is successful', () async {
      // Arrange
      when(() => mockJwtLocalService.deleteToken())
          .thenAnswer((_) async => {});

      // Act
      final result = await logoutUseCase();

      // Assert
      expect(result, isA<DataSuccess>());
      verify(() => mockJwtLocalService.deleteToken()).called(1);
    });

    test('should return DataFailed when logout fails with exception', () async {
      // Arrange
      final testException = Exception('Storage error');
      
      when(() => mockJwtLocalService.deleteToken())
          .thenThrow(testException);

      // Act
      final result = await logoutUseCase();

      // Assert
      expect(result, isA<DataFailed>());
      expect((result as DataFailed).exception?.message, 
          contains('Errore durante la disconnessione.'));
      verify(() => mockJwtLocalService.deleteToken()).called(1);
    });

    test('should return DataFailed when logout fails with generic error', () async {
      // Arrange
      when(() => mockJwtLocalService.deleteToken())
          .thenThrow('Generic error string');

      // Act
      final result = await logoutUseCase();

      // Assert
      expect(result, isA<DataFailed>());
      expect((result as DataFailed).exception?.message, 
          contains('Errore durante la disconnessione.'));
      verify(() => mockJwtLocalService.deleteToken()).called(1);
    });
  });
}
