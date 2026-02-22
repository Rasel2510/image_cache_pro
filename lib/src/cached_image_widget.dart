import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'image_loader.dart';

class CachedImagePro extends StatefulWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;
  final Map<String, String>? headers;
  final Duration fadeInDuration;
  final Curve fadeInCurve;
  final BorderRadius? borderRadius;
  final Color? color;
  final BlendMode? colorBlendMode;

  const CachedImagePro({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
    this.headers,
    this.fadeInDuration = const Duration(milliseconds: 300),
    this.fadeInCurve = Curves.easeIn,
    this.borderRadius,
    this.color,
    this.colorBlendMode,
  });

  @override
  State<CachedImagePro> createState() => _CachedImageProState();
}

class _CachedImageProState extends State<CachedImagePro> {
  Uint8List? _imageBytes;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  @override
  void didUpdateWidget(CachedImagePro oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      setState(() {
        _imageBytes = null;
        _isLoading = true;
        _hasError = false;
      });
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await ImageLoader.instance.loadImage(
        widget.imageUrl,
        headers: widget.headers,
      );

      if (bytes != null && mounted) {
        setState(() {
          _imageBytes = bytes;
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child;

    // Error state
    if (_hasError) {
      child = widget.errorWidget ??
          Container(
            width: widget.width,
            height: widget.height,
            color: Colors.grey.shade200,
            child: const Icon(
              Icons.broken_image,
              color: Colors.grey,
              size: 40,
            ),
          );
    }
    // Loading state
    else if (_isLoading || _imageBytes == null) {
      child = widget.placeholder ??
          Container(
            width: widget.width,
            height: widget.height,
            color: Colors.grey.shade100,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
    }
    // Success - show image with fade animation
    else {
      child = AnimatedOpacity(
        opacity: _imageBytes != null ? 1.0 : 0.0,
        duration: widget.fadeInDuration,
        curve: widget.fadeInCurve,
        child: Image.memory(
          _imageBytes!,
          fit: widget.fit,
          width: widget.width,
          height: widget.height,
          color: widget.color,
          colorBlendMode: widget.colorBlendMode,
        ),
      );
    }

    // Apply border radius if provided
    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: child,
      );
    }

    return child;
  }
}
