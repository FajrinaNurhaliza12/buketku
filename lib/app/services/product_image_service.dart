import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ProductImageUploadResult {
  const ProductImageUploadResult({
    required this.imageUrl,
    required this.imagePublicId,
  });

  final String imageUrl;
  final String imagePublicId;
}

class ProductImageService {
  // CLOUDINARY CONFIGURATION
  static const String _cloudName =
      String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
  );

  static const String _uploadPreset =
      String.fromEnvironment(
    'CLOUDINARY_PRODUCT_UPLOAD_PRESET',
  );

  // UPLOAD PRODUCT IMAGE
  Future<ProductImageUploadResult>
      uploadProductImage(
    XFile image,
  ) async {
    _validateConfiguration();

    final String imagePath =
        image.path.trim();

    if (imagePath.isEmpty) {
      throw StateError(
        'File gambar tidak tersedia.',
      );
    }

    final int imageSize =
        await image.length();

    if (imageSize <= 0) {
      throw StateError(
        'File gambar kosong.',
      );
    }

    const int maximumImageSize =
        10 * 1024 * 1024;

    if (imageSize > maximumImageSize) {
      throw StateError(
        'Ukuran gambar maksimal 10 MB.',
      );
    }

    final Uri uploadUri =
        Uri.https(
      'api.cloudinary.com',
      '/v1_1/$_cloudName/image/upload',
    );

    final http.MultipartRequest request =
        http.MultipartRequest(
      'POST',
      uploadUri,
    );

    request.fields.addAll(
      <String, String>{
        'upload_preset':
            _uploadPreset,
      },
    );

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imagePath,
      ),
    );

    final http.StreamedResponse
        streamedResponse =
        await request.send();

    final String responseBody =
        await streamedResponse.stream
            .bytesToString();

    if (streamedResponse.statusCode <
            200 ||
        streamedResponse.statusCode >=
            300) {
      throw StateError(
        _readCloudinaryError(
          responseBody,
        ),
      );
    }

    final dynamic decodedResponse =
        jsonDecode(
      responseBody,
    );

    if (decodedResponse
        is! Map<String, dynamic>) {
      throw StateError(
        'Respons Cloudinary tidak valid.',
      );
    }

    final String imageUrl =
        decodedResponse['secure_url']
                ?.toString()
                .trim() ??
            '';

    final String imagePublicId =
        decodedResponse['public_id']
                ?.toString()
                .trim() ??
            '';

    if (imageUrl.isEmpty ||
        imagePublicId.isEmpty) {
      throw StateError(
        'Cloudinary tidak mengembalikan data gambar.',
      );
    }

    return ProductImageUploadResult(
      imageUrl:
          imageUrl,
      imagePublicId:
          imagePublicId,
    );
  }

  // VALIDATE CONFIGURATION
  void _validateConfiguration() {
    if (_cloudName.trim().isEmpty) {
      throw StateError(
        'CLOUDINARY_CLOUD_NAME belum diatur.',
      );
    }

    if (_uploadPreset.trim().isEmpty) {
      throw StateError(
        'CLOUDINARY_PRODUCT_UPLOAD_PRESET belum diatur.',
      );
    }
  }

  // READ CLOUDINARY ERROR
  String _readCloudinaryError(
    String responseBody,
  ) {
    try {
      final dynamic decodedResponse =
          jsonDecode(
        responseBody,
      );

      if (decodedResponse
          is Map<String, dynamic>) {
        final dynamic errorData =
            decodedResponse['error'];

        if (errorData
            is Map<String, dynamic>) {
          final String message =
              errorData['message']
                      ?.toString()
                      .trim() ??
                  '';

          if (message.isNotEmpty) {
            return message;
          }
        }
      }
    } catch (_) {
      // Menggunakan pesan umum.
    }

    return 'Gambar produk gagal diunggah ke Cloudinary.';
  }
}