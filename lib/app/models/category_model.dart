class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final bool isActive;
  final bool allowProductUpload;
  final int order;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
    required this.allowProductUpload,
    required this.order,
  });

  // FROM FIRESTORE
  factory CategoryModel.fromMap(
    String documentId,
    Map<String, dynamic> data,
  ) {
    return CategoryModel(
      id: documentId,
      name: data['name']?.toString() ?? '',
      slug: data['slug']?.toString() ?? '',
      isActive: data['isActive'] as bool? ?? false,
      allowProductUpload:
          data['allowProductUpload'] as bool? ?? false,
      order: (data['order'] as num?)?.toInt() ?? 0,
    );
  }

  // TO FIRESTORE
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'isActive': isActive,
      'allowProductUpload': allowProductUpload,
      'order': order,
    };
  }

  // COPY WITH
  CategoryModel copyWith({
    String? id,
    String? name,
    String? slug,
    bool? isActive,
    bool? allowProductUpload,
    int? order,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      isActive: isActive ?? this.isActive,
      allowProductUpload:
          allowProductUpload ?? this.allowProductUpload,
      order: order ?? this.order,
    );
  }
}