import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class UniversalImageWidget extends StatelessWidget {
  final String imageSource;
  final BoxFit fit;

  const UniversalImageWidget({
    super.key,
    required this.imageSource,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (imageSource.startsWith('data:image')) {
          return _buildImageFromDataUri(imageSource);
        } else {
          return _buildImageFromNetwork(imageSource);
        }
      },
    );
  }

  Widget _buildImageFromDataUri(String dataUri) {
    try {
      final String base64String = dataUri.split(',').last;
      final Uint8List imageBytes = base64Decode(base64String);
      return ClipRRect(
        borderRadius: BorderRadius.circular(5.0),
        child: Image.memory(
          imageBytes,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.error_outline, color: Colors.red, size: 40);
          },
        ),
      );
    } catch (e) {
      return const Icon(Icons.error_outline, color: Colors.red, size: 40);
    }
  }

  Widget _buildImageFromNetwork(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(5.0),
      child: Image.network(
        url,
        fit: fit,
        loadingBuilder:
            (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
          return const Icon(Icons.image_not_supported_outlined,
              color: Colors.grey, size: 40);
        },
      ),
    );
  }
}
