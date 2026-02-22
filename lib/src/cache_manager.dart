import 'dart:typed_data';
import 'cache_storage.dart';
import 'image_loader.dart';

class ImageCacheManager {
  static final ImageCacheManager instance = ImageCacheManager._();
  ImageCacheManager._();

  final CacheStorage _storage = CacheStorage.instance;
  final ImageLoader _loader = ImageLoader.instance;

  /// Clear all cached images (memory + disk)
  Future<void> clearCache() async {
    _storage.clearMemoryCache();
    await _storage.clearDiskCache();
  }

  /// Clear only memory cache
  void clearMemoryCache() {
    _storage.clearMemoryCache();
  }

  /// Clear only disk cache
  Future<void> clearDiskCache() async {
    await _storage.clearDiskCache();
  }

  /// Remove specific image from cache
  Future<void> removeImage(String url) async {
    _storage.removeFromMemory(url);
    await _storage.removeFromDisk(url);
  }

  /// Get cache statistics
  Future<Map<String, dynamic>> getCacheInfo() async {
    return await _storage.getCacheInfo();
  }

  /// Preload image into cache
  Future<void> precacheImage(String url) async {
    await _loader.precacheImage(url);
  }

  /// Preload multiple images
  Future<void> precacheImages(List<String> urls) async {
    await _loader.precacheImages(urls);
  }

  /// Load image (for manual use)
  Future<Uint8List?> loadImage(String url) async {
    return await _loader.loadImage(url);
  }
}
