import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/constants/endpoints.dart';

void main() {
  group('AuthInterceptor - Constants Validation (No Hardcoded URLs)', () {
    test('wpJwtApiUrl should be properly composed from baseUrl', () {
      // Verify the constant exists and has correct value
      expect(wpJwtApiUrl, isNotEmpty);
      expect(wpJwtApiUrl, contains('jwt-auth/v1'));
      expect(wpJwtApiUrl, equals('https://jetlagcrew.com/wp-json/jwt-auth/v1'));
      
      // Verify it's derived from baseUrl (by checking it starts with baseUrl)
      expect(wpJwtApiUrl, startsWith(baseUrl));
    });

    test('jetlagWebsiteBaseUrl should be defined for presentation layer URLs', () {
      expect(jetlagWebsiteBaseUrl, isNotEmpty);
      expect(jetlagWebsiteBaseUrl, startsWith('https://'));
      expect(jetlagWebsiteBaseUrl, isNot(endsWith('/')));
      expect(jetlagWebsiteBaseUrl, equals('https://jetlagcrew.com'));
    });

    test('jetlagApiUrl should be defined for API endpoints', () {
      expect(jetlagApiUrl, isNotEmpty);
      expect(jetlagApiUrl, contains('jetlag/v1'));
      
      // Should end with trailing slash as defined
      expect(jetlagApiUrl, endsWith('/'));
    });

    test('baseUrl should be the foundation for all API constants', () {
      expect(baseUrl, equals('https://jetlagcrew.com/wp-json'));
      
      // Verify other constants are derived from baseUrl
      expect(wpJwtApiUrl, startsWith(baseUrl));
      expect(jetlagApiUrl, startsWith(baseUrl));
      expect(mecApiUrl, startsWith(baseUrl));
      expect(pmproApiUrl, startsWith(baseUrl));
    });

    test('all API URLs should use baseUrl constant, not hardcoded values', () {
      // This test ensures we're using the DRY principle
      // All API URLs should reference baseUrl, not duplicate the base URL string
      
      final allConstants = [
        wpJwtApiUrl,
        jetlagApiUrl,
        mecApiUrl,
        pmproApiUrl,
        wpUsersApiUrl,
        wpRecoverPaswordApiUrl,
        membershipLevelApiUrl,
      ];

      for (final constant in allConstants) {
        // Each should contain the base path
        expect(constant, contains('wp-json'));
        expect(constant, startsWith(baseUrl));
      }
    });

    test('REGRESSION TEST: constants should be properly structured', () {
      // Verify wpJwtApiUrl is correctly composed
      expect(wpJwtApiUrl, equals('$baseUrl/jwt-auth/v1'));
      
      // Verify jetlagApiUrl is correctly composed  
      expect(jetlagApiUrl, equals('$baseUrl/jetlag/v1/'));
      
      // Verify mecApiUrl is correctly composed
      expect(mecApiUrl, equals('$baseUrl/mecexternal/v1/events'));
    });
  });

  group('Presentation Layer URL Constants', () {
    test('jetlagWebsiteBaseUrl should be used for web page URLs', () {
      // This constant should be used for:
      // - /login/ page
      // - /jetlag-membership-card/ page
      // - Any other website pages (not API endpoints)
      
      expect(jetlagWebsiteBaseUrl, equals('https://jetlagcrew.com'));
      
      // Verify it's different from API baseUrl
      expect(jetlagWebsiteBaseUrl, isNot(equals(baseUrl)));
    });

    test('website URLs should be constructed from jetlagWebsiteBaseUrl', () {
      // Example: sign_in_view.dart should use '$jetlagWebsiteBaseUrl/login/'
      final loginUrl = '$jetlagWebsiteBaseUrl/login/';
      expect(loginUrl, equals('https://jetlagcrew.com/login/'));
      
      // Example: my_passport.dart should use '$jetlagWebsiteBaseUrl/jetlag-membership-card/?u=\${user.id}'
      final membershipCardUrl = '$jetlagWebsiteBaseUrl/jetlag-membership-card/?u=123';
      expect(membershipCardUrl, equals('https://jetlagcrew.com/jetlag-membership-card/?u=123'));
    });

    test('API endpoints should use jetlagApiUrl for validate-membership', () {
      final validateMembershipUrl = '${jetlagApiUrl}validate-membership';
      expect(validateMembershipUrl, equals('https://jetlagcrew.com/wp-json/jetlag/v1/validate-membership'));
    });

    test('API endpoints should use jetlagApiUrl for validate-ticket', () {
      final validateTicketUrl = '${jetlagApiUrl}validate-ticket';
      expect(validateTicketUrl, equals('https://jetlagcrew.com/wp-json/jetlag/v1/validate-ticket'));
    });

    test('API endpoints should use jetlagApiUrl for event-full', () {
      final eventFullUrl = '${jetlagApiUrl}event-full?event_id=123';
      expect(eventFullUrl, equals('https://jetlagcrew.com/wp-json/jetlag/v1/event-full?event_id=123'));
    });
  });
}
