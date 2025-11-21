import 'dart:io';


import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:mobile/injected_container.dart';

// Ensure the injected directory exists before creating cache stores.
final Directory _cacheDirectory = (() {
  final d = injector<Directory>();
  if (!d.existsSync()) {
    d.createSync(recursive: true);
  }
  return d;
})();

final baseCacheStore = HiveCacheStore(
  _cacheDirectory.path,
  hiveBoxName: 'baseCacheBox',
);
final eventsCacheStore = HiveCacheStore(
  _cacheDirectory.path,
  hiveBoxName: 'eventsCacheBox',
);

CacheOptions baseCacheOptions = CacheOptions(
  store: baseCacheStore,
  policy: CachePolicy.refreshForceCache,
  priority: CachePriority.high,
  maxStale: const Duration(days: 1),
  hitCacheOnErrorCodes: [
    404
  ], // Removed 401 and 403 to let auth interceptor handle them
  keyBuilder: ({body, headers, required url}) {
    return url.toString();
  },
  allowPostMethod: false,
);

CacheOptions stateCacheOptions = CacheOptions(
  store: baseCacheStore,
  policy: CachePolicy.request,
  priority: CachePriority.high,
  maxStale: const Duration(minutes: 60),
  hitCacheOnErrorCodes: [
    404
  ], // Removed 401 and 403 to let auth interceptor handle them
  keyBuilder: ({body, headers, required url}) {
    return url.toString();
  },
  allowPostMethod: false,
);

CacheOptions eventsCacheOptions = CacheOptions(
  store: eventsCacheStore,
  policy: CachePolicy.forceCache,
  priority: CachePriority.high,
  maxStale: const Duration(minutes: 2),
  hitCacheOnErrorCodes: [
    404
  ], // Removed 401 and 403 to let auth interceptor handle them
  keyBuilder: ({body, headers, required url}) {
    return url.toString();
  },
  allowPostMethod: false,
);
