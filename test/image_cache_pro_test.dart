import 'package:flutter_test/flutter_test.dart';
import 'package:image_cache_pro/image_cache_pro.dart';

void main() {
  group('ImageCacheManager Tests', () {
    test('singleton returns same instance', () {
      final instance1 = ImageCacheManager.instance;
      final instance2 = ImageCacheManager.instance;
      expect(instance1, equals(instance2));
    });

    test('clearMemoryCache does not throw', () {
      expect(
        () => ImageCacheManager.instance.clearMemoryCache(),
        returnsNormally,
      );
    });

    test('getCacheInfo returns valid structure', () async {
      final info = await ImageCacheManager.instance.getCacheInfo();
      expect(info, isA<Map<String, dynamic>>());
      expect(info.containsKey('disk_cache_size'), isTrue);
      expect(info.containsKey('disk_cache_count'), isTrue);
      expect(info.containsKey('memory_cache_count'), isTrue);
    });
  });
}
