import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class CacheStorage {
  static CacheStorage? _instance;
  static CacheStorage get instance => _instance ??= CacheStorage._();
  CacheStorage._();

  // Memory cache - LRU (Least Recently Used)
  final Map<String, Uint8List> _memoryCache = {};
  final List<String> _lruKeys = [];
  static const int _maxMemoryCacheSize = 50; // Max 50 images in memory

  // Disk cache settings
  static const int _maxDiskCacheDays = 30;
  static const int _maxDiskCacheSize = 100 * 1024 * 1024; // 100 MB

  Directory? _cacheDir;

  // Initialize cache directory
  Future<void> init() async {
    if (_cacheDir != null) return;
    final dir = await getTemporaryDirectory();
    _cacheDir = Directory(join(dir.path, 'image_cache_pro'));
    if (!await _cacheDir!.exists()) {
      await _cacheDir!.create(recursive: true);
    }
  }

  // Generate cache key from URL
  String _generateKey(String url) {
    return md5.convert(utf8.encode(url)).toString();
  }

  // ─── Memory Cache ────────────────────────────────────

  Uint8List? getFromMemory(String url) {
    final key = _generateKey(url);
    if (_memoryCache.containsKey(key)) {
      // Move to end (most recently used)
      _lruKeys.remove(key);
      _lruKeys.add(key);
      return _memoryCache[key];
    }
    return null;
  }

  void saveToMemory(String url, Uint8List bytes) {
    final key = _generateKey(url);
    
    // Remove oldest if cache is full
    if (_memoryCache.length >= _maxMemoryCacheSize) {
      final oldestKey = _lruKeys.removeAt(0);
      _memoryCache.remove(oldestKey);
    }

    _memoryCache[key] = bytes;
    _lruKeys.add(key);
  }

  void removeFromMemory(String url) {
    final key = _generateKey(url);
    _memoryCache.remove(key);
    _lruKeys.remove(key);
  }

  void clearMemoryCache() {
    _memoryCache.clear();
    _lruKeys.clear();
  }

  // ─── Disk Cache ──────────────────────────────────────

  Future<File?> getFromDisk(String url) async {
    await init();
    final key = _generateKey(url);
    final file = File(join(_cacheDir!.path, key));

    if (await file.exists()) {
      // Check if file is expired
      final stat = await file.stat();
      final age = DateTime.now().difference(stat.modified).inDays;
      
      if (age > _maxDiskCacheDays) {
        await file.delete();
        return null;
      }
      return file;
    }
    return null;
  }

  Future<void> saveToDisk(String url, Uint8List bytes) async {
    await init();
    final key = _generateKey(url);
    final file = File(join(_cacheDir!.path, key));
    await file.writeAsBytes(bytes);
    
    // Clean old files if cache is too large
    await _cleanDiskCache();
  }

  Future<void> removeFromDisk(String url) async {
    await init();
    final key = _generateKey(url);
    final file = File(join(_cacheDir!.path, key));
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> clearDiskCache() async {
    await init();
    if (await _cacheDir!.exists()) {
      await _cacheDir!.delete(recursive: true);
      await _cacheDir!.create();
    }
  }

  // Clean old files when disk cache exceeds limit
  Future<void> _cleanDiskCache() async {
    await init();
    final files = _cacheDir!.listSync();
    
    // Calculate total size
    int totalSize = 0;
    final fileStats = <MapEntry<File, FileStat>>[];
    
    for (var entity in files) {
      if (entity is File) {
        final stat = await entity.stat();
        totalSize += stat.size;
        fileStats.add(MapEntry(entity, stat));
      }
    }

    // If over limit, delete oldest files
    if (totalSize > _maxDiskCacheSize) {
      fileStats.sort((a, b) => a.value.modified.compareTo(b.value.modified));
      
      for (var entry in fileStats) {
        if (totalSize <= _maxDiskCacheSize) break;
        totalSize -= entry.value.size;
        await entry.key.delete();
      }
    }
  }

  // Get cache statistics
  Future<Map<String, dynamic>> getCacheInfo() async {
    await init();
    final files = _cacheDir!.listSync();
    int totalSize = 0;
    int fileCount = 0;

    for (var entity in files) {
      if (entity is File) {
        final stat = await entity.stat();
        totalSize += stat.size;
        fileCount++;
      }
    }

    return {
      'disk_cache_size': totalSize,
      'disk_cache_count': fileCount,
      'memory_cache_count': _memoryCache.length,
    };
  }
}
