import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Service untuk mengelola cache gambar
class ImageCacheService {
  static final ImageCacheService _instance = ImageCacheService._internal();
  factory ImageCacheService() => _instance;
  ImageCacheService._internal();

  // Custom cache manager dengan konfigurasi yang dioptimalkan
  static final CustomCacheManager _cacheManager = CustomCacheManager();

  /// Mendapatkan instance cache manager
  static CustomCacheManager get cacheManager => _cacheManager;

  /// Preload gambar untuk mempercepat loading
  static Future<void> preloadImage(String imageUrl) async {
    try {
      if (imageUrl.isEmpty) return;
      
      await _cacheManager.getSingleFile(imageUrl);
      print('Image preloaded: $imageUrl');
    } catch (e) {
      print('Failed to preload image: $e');
    }
  }

  /// Preload multiple images
  static Future<void> preloadImages(List<String> imageUrls) async {
    for (String url in imageUrls) {
      await preloadImage(url);
    }
  }

  /// Clear cache
  static Future<void> clearCache() async {
    try {
      await _cacheManager.emptyCache();
      print('Image cache cleared');
    } catch (e) {
      print('Failed to clear cache: $e');
    }
  }

  /// Get cache size
  static Future<int> getCacheSize() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final sipintarCacheDir = Directory('${cacheDir.path}/sipintar_image_cache');
      if (sipintarCacheDir.existsSync()) {
        int size = 0;
        await for (final file in sipintarCacheDir.list(recursive: true)) {
          if (file is File) {
            size += await file.length();
          }
        }
        return size;
      }
    } catch (e) {
      print('Failed to get cache size: $e');
    }
    return 0;
  }

  /// Widget untuk menampilkan gambar dengan cache
  static Widget cachedImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    BorderRadius? borderRadius,
  }) {
    if (imageUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: borderRadius,
        ),
        child: const Icon(Icons.image, color: Colors.grey),
      );
    }

    Widget imageWidget = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      cacheManager: _cacheManager,
      placeholder: (context, url) => placeholder ?? 
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: borderRadius,
          ),
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
            ),
          ),
        ),
      errorWidget: (context, url, error) => errorWidget ?? 
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: borderRadius,
          ),
          child: const Icon(Icons.error, color: Colors.grey),
        ),
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  /// Widget untuk menampilkan gambar dengan shimmer loading
  static Widget cachedImageWithShimmer({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BorderRadius? borderRadius,
  }) {
    return cachedImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      borderRadius: borderRadius,
      placeholder: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: borderRadius,
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom cache manager dengan konfigurasi yang dioptimalkan
class CustomCacheManager extends CacheManager with ImageCacheManager {
  static const key = 'sipintar_image_cache';

  CustomCacheManager() : super(
    Config(
      key,
      stalePeriod: const Duration(days: 30), // Cache selama 30 hari
      maxNrOfCacheObjects: 1000, // Maksimal 1000 gambar di cache
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}
