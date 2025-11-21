import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:mobile/injected_container.dart';

/// Network configuration optimized for Android emulators
class EmulatorNetworkConfig {
  /// Check if running on Android emulator
  static bool get isEmulator {
    if (!Platform.isAndroid) {
      if (kDebugMode) {
        injector<Logger>().d('🔍 Platform detection: Not Android - ${Platform.operatingSystem}');
      }
      return false;
    }
    
    // Try multiple emulator detection methods
    final brand = Platform.environment['ANDROID_BRAND'] ?? '';
    final product = Platform.environment['ANDROID_PRODUCT'] ?? '';
    final device = Platform.environment['ANDROID_DEVICE'] ?? '';
    final model = Platform.environment['ANDROID_MODEL'] ?? '';
    final hardware = Platform.environment['ANDROID_HARDWARE'] ?? '';
    
    if (kDebugMode) {
      injector<Logger>().d('🔍 Environment variables:');
      injector<Logger>().d('   ANDROID_BRAND: $brand');
      injector<Logger>().d('   ANDROID_PRODUCT: $product');
      injector<Logger>().d('   ANDROID_DEVICE: $device');
      injector<Logger>().d('   ANDROID_MODEL: $model');
      injector<Logger>().d('   ANDROID_HARDWARE: $hardware');
    }
    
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
    
    if (kDebugMode) {
      injector<Logger>().d('🔍 Emulator detection result: $isEmu');
    }
    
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
      if (kDebugMode) {
        injector<Logger>().d('🔧 Debug/Emulator mode - Using emulator-optimized network settings');
      }
      return getEmulatorDioOptions();
    } else {
      return getStandardDioOptions();
    }
  }
}