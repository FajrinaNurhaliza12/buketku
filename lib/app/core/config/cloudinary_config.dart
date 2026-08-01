abstract class CloudinaryConfig {
  CloudinaryConfig._();

  static const String cloudName =
      String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
  );

  static const String productUploadPreset =
      String.fromEnvironment(
    'CLOUDINARY_PRODUCT_UPLOAD_PRESET',
  );

  static bool get isProductUploadConfigured {
    return cloudName.trim().isNotEmpty &&
        productUploadPreset.trim().isNotEmpty;
  }
}