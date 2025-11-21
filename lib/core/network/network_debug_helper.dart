import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:mobile/core/constants/endpoints.dart';

/// Helper class for debugging network connectivity issues
class NetworkDebugHelper {
  static final Logger _logger = Logger();
  
  /// Test basic connectivity to various endpoints
  static Future<void> testConnectivity() async {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));
    
    final endpoints = [
      'https://httpbin.org/status/200',
      'https://connectivitycheck.gstatic.com/generate_204',
      'https://www.google.com',
      '$baseUrl/wp-json/',
      '$mecApiUrl/6118', // Disco events
    ];
    
    _logger.i('🔍 Starting connectivity tests...');
    
    for (final endpoint in endpoints) {
      try {
        _logger.i('Testing: $endpoint');
        final stopwatch = Stopwatch()..start();
        
        final response = await dio.get(endpoint);
        stopwatch.stop();
        
        _logger.i('✅ $endpoint - ${response.statusCode} (${stopwatch.elapsedMilliseconds}ms)');
        
      } catch (e) {
        _logger.e('❌ $endpoint - ERROR: $e');
      }
    }
    
    dio.close();
  }
  
  /// Test JWT authentication endpoint specifically
  static Future<void> testAuthEndpoint() async {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ));
    
    _logger.i('🔐 Testing JWT auth endpoint...');
    
    try {
      final response = await dio.post(
        '$wpJwtApiUrl/token',
        data: {
          'username': 'test@example.com',
          'password': 'test123',
        },
      );
      
      _logger.i('✅ Auth endpoint reachable - ${response.statusCode}');
      
    } catch (e) {
      _logger.e('❌ Auth endpoint failed: $e');
      
      if (e is DioException) {
        _logger.e('   Type: ${e.type}');
        _logger.e('   Message: ${e.message}');
        _logger.e('   Response: ${e.response?.data}');
      }
    }
    
    dio.close();
  }
}