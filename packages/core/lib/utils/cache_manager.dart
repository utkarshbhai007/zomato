import 'dart:async';

/// Generic in-memory cache entry with expiration timestamp.
class CacheEntry<T> {
  final T data;
  final DateTime expiresAt;

  CacheEntry({required this.data, required this.expiresAt});

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// In-memory generic Cache Manager supporting TTL expiration and prefix invalidation.
class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;
  CacheManager._internal();

  final Map<String, CacheEntry<dynamic>> _cache = {};

  int _hits = 0;
  int _misses = 0;

  int get hits => _hits;
  int get misses => _misses;
  int get size => _cache.length;

  /// Retrieves cached value if present and unexpired
  T? get<T>(String key) {
    final entry = _cache[key];
    if (entry == null) {
      _misses++;
      return null;
    }

    if (entry.isExpired) {
      _cache.remove(key);
      _misses++;
      return null;
    }

    _hits++;
    return entry.data as T?;
  }

  /// Sets a value in the cache with a specified TTL duration
  void set<T>(String key, T value, {Duration ttl = const Duration(minutes: 5)}) {
    _cache[key] = CacheEntry<T>(
      data: value,
      expiresAt: DateTime.now().add(ttl),
    );
  }

  /// Retrieves or fetches asynchronously if absent or expired
  Future<T> getOrFetch<T>(
    String key,
    Future<T> Function() fetcher, {
    Duration ttl = const Duration(minutes: 5),
  }) async {
    final cached = get<T>(key);
    if (cached != null) return cached;

    final freshData = await fetcher();
    set<T>(key, freshData, ttl: ttl);
    return freshData;
  }

  /// Invalidates a specific key
  void invalidate(String key) {
    _cache.remove(key);
  }

  /// Invalidates all keys starting with a given prefix (e.g. 'menu_rest_123_')
  void invalidatePrefix(String prefix) {
    _cache.removeWhere((key, _) => key.startsWith(prefix));
  }

  /// Clears the entire cache
  void clear() {
    _cache.clear();
    _hits = 0;
    _misses = 0;
  }
}
