import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Network configuration optimized for Android emulators
class EmulatorNetworkConfig {
  /// Check if running on Android emulator
  static bool get isEmulator {
    if (!Platform.isAndroid) {
      assert(() {
        // ignore: avoid_print
        print('🔍 Platform detection: Not Android - ${Platform.operatingSystem}');
        return true;
      }());
      return false;
    }
    
    // Try multiple emulator detection methods
    final brand = Platform.environment['ANDROID_BRAND'] ?? '';
    final product = Platform.environment['ANDROID_PRODUCT'] ?? '';
    final device = Platform.environment['ANDROID_DEVICE'] ?? '';
    final model = Platform.environment['ANDROID_MODEL'] ?? '';
    final hardware = Platform.environment['ANDROID_HARDWARE'] ?? '';
    
    assert(() {
      // ignore: avoid_print
      print('🔍 Environment variables:');
      // ignore: avoid_print
      print('   ANDROID_BRAND: $brand');
      // ignore: avoid_print
      print('   ANDROID_PRODUCT: $product');
      // ignore: avoid_print
      print('   ANDROID_DEVICE: $device');
      // ignore: avoid_print
      print('   ANDROID_MODEL: $model');
      // ignore: avoid_print
      print('   ANDROID_HARDWARE: $hardware');
      return true;
    }());
    
    // More comprehensive emulator detection
    final isEmu = brand.toLowerCase().contains('generic') ||
           brand.toLowerCase().contains('google') ||
           product.toLowerCase().contains('sdk') ||
           product.toLowerCase().contains('emulator') ||
           device.toLowerCase().contains('emulator') ||
           device.toLowerCase().contains('generic') ||
           model.toLowerCase().contains('sdk') ||
           model.toLowerCase().contains('emulator') ||
           hardware.toLowerCase().contains('ranchu') ||
           hardware.toLowerCase().contains('goldfish') ||
           // Fallback: Check if running on common emulator patterns
           (brand.isEmpty && product.isEmpty && device.isEmpty) ||
           // Check for Android Studio AVD patterns
           model.toLowerCase().contains('gphone') ||
           device.toLowerCase().contains('gphone');
    
    assert(() {
      // ignore: avoid_print
      print('🔍 Emulator detection result: $isEmu');
      return true;
    }());
    
    return isEmu;
  }
  
  /// Get emulator-optimized Dio options
  static BaseOptions getEmulatorDioOptions() {
    return BaseOptions(
      // Much longer timeouts for emulators
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      // Headers that work better with emulators
      headers: {
        'User-Agent': 'JetLagCrew-Mobile/1.0.14 (Flutter-Emulator)',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Connection': 'keep-alive',
        // Disable compression for emulator compatibility
        'Accept-Encoding': 'identity',
      },
      // Disable following redirects in emulators (can cause issues)
      followRedirects: false,
      maxRedirects: 0,
    );
  }
  
  /// Get standard Dio options for real devices
  static BaseOptions getStandardDioOptions() {
    return BaseOptions(
      // Standard timeouts for real devices
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'User-Agent': 'JetLagCrew-Mobile/1.0.14 (Flutter)',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );
  }
  
  /// Get the appropriate Dio options based on environment
  static BaseOptions getDioOptions() {
    // Force emulator settings in debug mode for testing
    if (kDebugMode || isEmulator) {
      // Use debug logging instead of print for production
      assert(() {
        // This will only run in debug mode
        // ignore: avoid_print
        print('🔧 Debug/Emulator mode - Using emulator-optimized network settings');
        return true;
      }());
      return getEmulatorDioOptions();
    } else {
      return getStandardDioOptions();
    }
  }
}