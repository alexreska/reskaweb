import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import '../mocks/mock_jwt_local_service.dart';

/// Example test demonstrating mock infrastructure usage.
/// 
/// This test file serves as a reference for how to use mocks in tests.
/// It validates that the mock infrastructure is properly set up.
void main() {
  group('Mock Infrastructure Validation', () {
    late MockJwtLocalService mockJwtService;

    setUp(() {
      mockJwtService = MockJwtLocalService();
    });

    test('MockJwtLocalService should be instantiable', () {
      expect(mockJwtService, isNotNull);
      expect(mockJwtService, isA<MockJwtLocalService>());
    });

    test('MockJwtLocalService.getToken() can be stubbed', () async {
      // Arrange
      const testToken = 'test_jwt_token_12345';
      when(() => mockJwtService.getToken()).thenAnswer((_) async => testToken);

      // Act
      final result = await mockJwtService.getToken();

      // Assert
      expect(result, equals(testToken));
      verify(() => mockJwtService.getToken()).called(1);
    });

    test('MockJwtLocalService.getToken() can return empty string', () async {
      // Arrange
      when(() => mockJwtService.getToken()).thenAnswer((_) async => '');

      // Act
      final result = await mockJwtService.getToken();

      // Assert
      expect(result, isEmpty);
      verify(() => mockJwtService.getToken()).called(1);
    });

    test('MockJwtLocalService.saveToken() can be stubbed', () async {
      // Arrange
      const testToken = 'new_token_67890';
      when(() => mockJwtService.saveToken(any())).thenAnswer((_) async => {});

      // Act
      await mockJwtService.saveToken(testToken);

      // Assert
      verify(() => mockJwtService.saveToken(testToken)).called(1);
    });

    test('MockJwtLocalService.deleteToken() can be stubbed', () async {
      // Arrange
      when(() => mockJwtService.deleteToken()).thenAnswer((_) async => {});

      // Act
      await mockJwtService.deleteToken();

      // Assert
      verify(() => mockJwtService.deleteToken()).called(1);
    });

    test('MockJwtLocalService can be reset and re-stubbed', () async {
      // Arrange - first stub
      when(() => mockJwtService.getToken()).thenAnswer((_) async => 'token1');
      
      // Act & Assert - first call
      expect(await mockJwtService.getToken(), equals('token1'));
      
      // Arrange - reset and re-stub
      reset(mockJwtService);
      when(() => mockJwtService.getToken()).thenAnswer((_) async => 'token2');
      
      // Act & Assert - second call
      expect(await mockJwtService.getToken(), equals('token2'));
      
      verify(() => mockJwtService.getToken()).called(1);
    });

    test('MockJwtLocalService can verify method was never called', () {
      // No setup or action

      // Assert
      verifyNever(() => mockJwtService.getToken());
      verifyNever(() => mockJwtService.saveToken(any()));
      verifyNever(() => mockJwtService.deleteToken());
    });

    test('MockJwtLocalService can use argument matchers', () async {
      // Arrange
      when(() => mockJwtService.saveToken(any())).thenAnswer((_) async => {});

      // Act
      await mockJwtService.saveToken('any_token_value');

      // Assert - verify with any() matcher
      verify(() => mockJwtService.saveToken(any())).called(1);
    });
  });
}
