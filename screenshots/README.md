# Screenshots

Add 2-3 screenshots here to display on pub.dev:

1. `basic.png` - Basic widget usage
2. `cache_stats.png` - Cache management UI
3. `example.png` - Example app screenshot

Recommended size: 1920x1080 or similar aspect ratio
Format: PNG

To capture screenshots from the example app:
1. Run `cd example && flutter run`
2. Use your phone's screenshot feature
3. Place PNG files in this directory
4. Reference in `pubspec.yaml`:

```yaml
screenshots:
  - description: 'Basic usage'
    path: screenshots/basic.png
  - description: 'Cache stats'
    path: screenshots/cache_stats.png
```
