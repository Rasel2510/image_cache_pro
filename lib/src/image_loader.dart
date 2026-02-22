import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'cache_storage.dart';

class ImageLoader {
  static final ImageLoader instance = ImageLoader._();
  ImageLoader._();

  final CacheStorage _cache = CacheStorage.instance;

  // Load image with 3-tier caching: Memory → Disk → Network
  Future<Uint8List?> loadImage(
    String url, {
    Map<String, String>? headers,
  }) async {
    // 1. Check memory cache
    final memoryImage = _cache.getFromMemory(url);
    if (memoryImage != null) {
      return memoryImage;
    }

    // 2. Check disk cache
    final diskFile = await _cache.getFromDisk(url);
    if (diskFile != null) {
      final bytes = await diskFile.readAsBytes();
      _cache.saveToMemory(url, bytes); // Promote to memory
      return bytes;
    }

    // 3. Download from network
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        
        // Save to both caches
        _cache.saveToMemory(url, bytes);
        await _cache.saveToDisk(url, bytes);
        
        return bytes;
      }
    } catch (e) {
      print('Error loading image: $e');
    }

    return null;
  }

  // Preload images in background
  Future<void> precacheImage(String url) async {
    await loadImage(url);
  }

  // Preload multiple images
  Future<void> precacheImages(List<String> urls) async {
    await Future.wait(urls.map((url) => precacheImage(url)));
  }
}
