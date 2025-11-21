import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/authentication/data/source/local/jwt_local_service.dart';

/// Mock implementation of JwtLocalService for testing purposes.
/// 
/// This mock allows tests to simulate JWT token operations without
/// requiring actual secure storage access.
/// 
/// Example usage:
/// ```dart
/// final mockJwtService = MockJwtLocalService();
/// when(() => mockJwtService.getToken()).thenAnswer((_) async => 'test_token');
/// ```
class MockJwtLocalService extends Mock implements JwtLocalService {}
