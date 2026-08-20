class ProductModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final double? oldPrice;
  final String category;
  final String imageUrl;
  final String? imageUrl2;
  final String? imageUrl3;
  final String? imageUrl4;
  final List<String> images;
  final double rating;
  final int reviewCount;
  final int stockCount;
  final bool isFeatured;
  final bool isPopular;
  final List<String> tags;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.oldPrice,
    required this.category,
    required this.imageUrl,
    this.imageUrl2,
    this.imageUrl3,
    this.imageUrl4,
    this.images = const [],
    this.rating = 4.5,
    this.reviewCount = 0,
    this.stockCount = 10,
    this.isFeatured = false,
    this.isPopular = false,
    this.tags = const [],
    required this.createdAt,
  });

  bool get isInStock => stockCount > 0;

  int get discountPercentage {
    if (oldPrice == null || oldPrice! <= price) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  /// Returns all available images (up to 4) in an ordered list
  List<String> get allImages {
    final list = <String>[];
    if (images.isNotEmpty) {
      list.addAll(images.where((img) => img.trim().isNotEmpty));
    }
    if (list.isEmpty) {
      if (imageUrl.trim().isNotEmpty) list.add(imageUrl.trim());
      if (imageUrl2 != null && imageUrl2!.trim().isNotEmpty) list.add(imageUrl2!.trim());
      if (imageUrl3 != null && imageUrl3!.trim().isNotEmpty) list.add(imageUrl3!.trim());
      if (imageUrl4 != null && imageUrl4!.trim().isNotEmpty) list.add(imageUrl4!.trim());
    }
    return list.isNotEmpty ? list : [imageUrl];
  }

  ProductModel copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    double? oldPrice,
    String? category,
    String? imageUrl,
    String? imageUrl2,
    String? imageUrl3,
    String? imageUrl4,
    List<String>? images,
    double? rating,
    int? reviewCount,
    int? stockCount,
    bool? isFeatured,
    bool? isPopular,
    List<String>? tags,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUrl2: imageUrl2 ?? this.imageUrl2,
      imageUrl3: imageUrl3 ?? this.imageUrl3,
      imageUrl4: imageUrl4 ?? this.imageUrl4,
      images: images ?? this.images,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      stockCount: stockCount ?? this.stockCount,
      isFeatured: isFeatured ?? this.isFeatured,
      isPopular: isPopular ?? this.isPopular,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'oldPrice': oldPrice,
      'old_price': oldPrice,
      'category': category,
      'imageUrl': imageUrl,
      'image_url': imageUrl,
      'imageUrl2': imageUrl2,
      'image_url_2': imageUrl2,
      'imageUrl3': imageUrl3,
      'image_url_3': imageUrl3,
      'imageUrl4': imageUrl4,
      'image_url_4': imageUrl4,
      'images': allImages,
      'rating': rating,
      'reviewCount': reviewCount,
      'review_count': reviewCount,
      'stockCount': stockCount,
      'stock_count': stockCount,
      'isFeatured': isFeatured,
      'is_featured': isFeatured,
      'isPopular': isPopular,
      'is_popular': isPopular,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Parse images array if present
    List<String> parsedImages = [];
    if (json['images'] != null) {
      if (json['images'] is List) {
        parsedImages = (json['images'] as List).map((e) => e.toString()).toList();
      } else if (json['images'] is String) {
        final str = json['images'] as String;
        if (str.startsWith('[')) {
          // JSON string
          try {
            // Handled or comma-split
          } catch (_) {}
        }
      }
    }

    final img1 = (json['imageUrl'] ?? json['image_url'] ?? '') as String;
    final img2 = (json['imageUrl2'] ?? json['image_url_2']) as String?;
    final img3 = (json['imageUrl3'] ?? json['image_url_3']) as String?;
    final img4 = (json['imageUrl4'] ?? json['image_url_4']) as String?;

    if (parsedImages.isEmpty) {
      if (img1.isNotEmpty) parsedImages.add(img1);
      if (img2 != null && img2.isNotEmpty) parsedImages.add(img2);
      if (img3 != null && img3.isNotEmpty) parsedImages.add(img3);
      if (img4 != null && img4.isNotEmpty) parsedImages.add(img4);
    }

    return ProductModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      oldPrice: (json['oldPrice'] ?? json['old_price']) != null
          ? ((json['oldPrice'] ?? json['old_price']) as num).toDouble()
          : null,
      category: json['category'] as String? ?? 'General',
      imageUrl: img1,
      imageUrl2: img2,
      imageUrl3: img3,
      imageUrl4: img4,
      images: parsedImages,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: ((json['reviewCount'] ?? json['review_count']) as num?)?.toInt() ?? 0,
      stockCount: ((json['stockCount'] ?? json['stock_count']) as num?)?.toInt() ?? 10,
      isFeatured: (json['isFeatured'] ?? json['is_featured']) as bool? ??
          (json['is_featured'] == 1 || json['is_featured'] == '1'),
      isPopular: (json['isPopular'] ?? json['is_popular']) as bool? ??
          (json['is_popular'] == 1 || json['is_popular'] == '1'),
      tags: json['tags'] is List
          ? (json['tags'] as List).map((e) => e.toString()).toList()
          : json['tags'] is String
              ? (json['tags'] as String)
                  .split(',')
                  .map((t) => t.trim())
                  .where((t) => t.isNotEmpty)
                  .toList()
              : const [],
      createdAt: json['createdAt'] != null || json['created_at'] != null
          ? DateTime.tryParse((json['createdAt'] ?? json['created_at']) as String) ??
              DateTime.now()
          : DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
