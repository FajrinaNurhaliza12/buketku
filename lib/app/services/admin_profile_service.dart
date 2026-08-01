import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class AdminProfileService {
  AdminProfileService({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _firebaseAuth =
            firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;

  static const String _cloudName =
      String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
  );

  static const String _uploadPreset =
      String.fromEnvironment(
    'CLOUDINARY_PROFILE_UPLOAD_PRESET',
  );

  Future<void> updateProfile({
    required String name,
    required String phone,
    XFile? newPhoto,
  }) async {
    final User firebaseUser =
        await _requireAdmin();

    final String cleanName =
        name.trim();

    final String cleanPhone =
        phone.replaceAll(
      RegExp(r'[^0-9+]'),
      '',
    );

    if (cleanName.length < 3) {
      throw StateError(
        'Nama admin minimal 3 karakter.',
      );
    }

    if (cleanPhone.isNotEmpty &&
        cleanPhone.length < 10) {
      throw StateError(
        'Nomor HP admin tidak valid.',
      );
    }

    final Map<String, dynamic>
        updateData =
        <String, dynamic>{
      'name':
          cleanName,
      'phone':
          cleanPhone,
      'updatedAt':
          FieldValue.serverTimestamp(),
    };

    if (newPhoto != null) {
      final _ProfileImageResult
          uploadResult =
          await _uploadPhoto(
        newPhoto,
      );

      updateData.addAll(
        <String, dynamic>{
          'photoUrl':
              uploadResult.photoUrl,
          'photoPublicId':
              uploadResult.photoPublicId,
        },
      );
    }

    await _firestore
        .collection('users')
        .doc(firebaseUser.uid)
        .update(updateData);
  }

  Future<_ProfileImageResult>
      _uploadPhoto(
    XFile image,
  ) async {
    if (_cloudName.trim().isEmpty) {
      throw StateError(
        'CLOUDINARY_CLOUD_NAME belum diatur.',
      );
    }

    if (_uploadPreset.trim().isEmpty) {
      throw StateError(
        'CLOUDINARY_PROFILE_UPLOAD_PRESET belum diatur.',
      );
    }

    final int size =
        await image.length();

    if (size <= 0) {
      throw StateError(
        'File foto tidak tersedia.',
      );
    }

    const int maximumSize =
        10 * 1024 * 1024;

    if (size > maximumSize) {
      throw StateError(
        'Ukuran foto maksimal 10 MB.',
      );
    }

    final Uri uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/$_cloudName/image/upload',
    );

    final http.MultipartRequest request =
        http.MultipartRequest(
      'POST',
      uri,
    );

    request.fields['upload_preset'] =
        _uploadPreset;

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        image.path,
      ),
    );

    final http.StreamedResponse response =
        await request.send();

    final String responseBody =
        await response.stream
            .bytesToString();

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw StateError(
        _cloudinaryError(
          responseBody,
        ),
      );
    }

    final dynamic decoded =
        jsonDecode(responseBody);

    if (decoded
        is! Map<String, dynamic>) {
      throw StateError(
        'Respons Cloudinary tidak valid.',
      );
    }

    final String photoUrl =
        decoded['secure_url']
                ?.toString()
                .trim() ??
            '';

    final String publicId =
        decoded['public_id']
                ?.toString()
                .trim() ??
            '';

    if (photoUrl.isEmpty ||
        publicId.isEmpty) {
      throw StateError(
        'Data foto dari Cloudinary tidak lengkap.',
      );
    }

    return _ProfileImageResult(
      photoUrl: photoUrl,
      photoPublicId: publicId,
    );
  }

  String _cloudinaryError(
    String responseBody,
  ) {
    try {
      final dynamic decoded =
          jsonDecode(responseBody);

      if (decoded
              is Map<String, dynamic> &&
          decoded['error']
              is Map<String, dynamic>) {
        final String message =
            (decoded['error']
                    as Map<String, dynamic>)[
                'message']
                ?.toString()
                .trim() ??
            '';

        if (message.isNotEmpty) {
          return message;
        }
      }
    } catch (_) {
      // Pesan umum digunakan.
    }

    return 'Foto admin gagal diunggah.';
  }

  Future<User> _requireAdmin() async {
    final User? firebaseUser =
        _firebaseAuth.currentUser;

    if (firebaseUser == null) {
      throw StateError(
        'Sesi admin tidak ditemukan.',
      );
    }

    final DocumentSnapshot<
            Map<String, dynamic>>
        userDocument =
        await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();

    final String role =
        userDocument
                .data()?['role']
                ?.toString()
                .trim()
                .toLowerCase() ??
            '';

    if (role != 'admin') {
      throw StateError(
        'Akun tidak memiliki akses admin.',
      );
    }

    return firebaseUser;
  }
}

class _ProfileImageResult {
  const _ProfileImageResult({
    required this.photoUrl,
    required this.photoPublicId,
  });

  final String photoUrl;
  final String photoPublicId;
}