# Test Mocks

This directory contains mock implementations of external services and dependencies for testing purposes.

## Purpose

Mocks allow us to:
- Test components in isolation without external dependencies
- Simulate various scenarios (success, failure, edge cases)
- Speed up test execution by avoiding real I/O operations
- Ensure tests are deterministic and repeatable

## Available Mocks

### `mock_jwt_local_service.dart`
Mock implementation of `JwtLocalService` for testing authentication flows.

**Usage:**
```dart
import 'package:mocktail/mocktail.dart';
import 'package:mobile/test/mocks/mock_jwt_local_service.dart';

final mockJwtService = MockJwtLocalService();

// Simulate successful token retrieval
when(() => mockJwtService.getToken()).thenAnswer((_) async => 'test_token_123');

// Simulate missing token
when(() => mockJwtService.getToken()).thenAnswer((_) async => '');

// Simulate token save
when(() => mockJwtService.saveToken(any())).thenAnswer((_) async => {});

// Verify method was called
verify(() => mockJwtService.getToken()).called(1);
```

## Adding New Mocks

When creating a new mock:

1. Create a file named `mock_<service_name>.dart`
2. Import `mocktail` and the service interface
3. Create a class that extends `Mock` and implements the service
4. Add documentation with usage examples
5. Update this README with the new mock

Example:
```dart
import 'package:mocktail/mocktail.dart';
import 'package:mobile/path/to/service.dart';

/// Mock implementation of MyService for testing.
class MockMyService extends Mock implements MyService {}
```

## Best Practices

1. **Keep mocks simple**: Mocks should only extend `Mock` and implement the interface
2. **Document usage**: Add docstrings with examples
3. **One mock per file**: Each service should have its own mock file
4. **Use descriptive names**: Follow the `Mock<ServiceName>` naming convention
5. **Test behavior, not implementation**: Focus on what the service does, not how

## Resources

- [Mocktail Documentation](https://pub.dev/packages/mocktail)
- [Flutter Testing Guide](https://docs.flutter.dev/testing)
- [Effective Dart: Testing](https://dart.dev/guides/language/effective-dart/testing)
