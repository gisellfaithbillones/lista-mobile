class Location {
  final String region;
  final String city;
  final String barangay;

  const Location({
    required this.region,
    required this.city,
    required this.barangay,
  });

  Map<String, dynamic> toJson() => {
        'region': region,
        'city': city,
        'barangay': barangay,
      };

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        region: json['region'] as String,
        city: json['city'] as String,
        barangay: json['barangay'] as String,
      );
}

class Business {
  final String id;
  final String name;
  final String categoryId;
  final String description;
  final String phone;
  final String email;
  final String? facebookLink;
  final String? websiteLink;
  final String? coverImageUrl;
  final String? logoUrl;
  final Location location;
  final bool catersOutsideArea;
  final List<String>? serviceAreas;
  final String? priceRange;
  final double ratingAvg;
  final int ratingCount;
  final List<String> tags;
  final String createdAt;
  final bool? isFeatured;

  const Business({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.phone,
    required this.email,
    this.facebookLink,
    this.websiteLink,
    this.coverImageUrl,
    this.logoUrl,
    required this.location,
    required this.catersOutsideArea,
    this.serviceAreas,
    this.priceRange,
    required this.ratingAvg,
    required this.ratingCount,
    required this.tags,
    required this.createdAt,
    this.isFeatured,
  });

  Business copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? description,
    String? phone,
    String? email,
    String? facebookLink,
    String? websiteLink,
    String? coverImageUrl,
    String? logoUrl,
    Location? location,
    bool? catersOutsideArea,
    List<String>? serviceAreas,
    String? priceRange,
    double? ratingAvg,
    int? ratingCount,
    List<String>? tags,
    String? createdAt,
    bool? isFeatured,
  }) =>
      Business(
        id: id ?? this.id,
        name: name ?? this.name,
        categoryId: categoryId ?? this.categoryId,
        description: description ?? this.description,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        facebookLink: facebookLink ?? this.facebookLink,
        websiteLink: websiteLink ?? this.websiteLink,
        coverImageUrl: coverImageUrl ?? this.coverImageUrl,
        logoUrl: logoUrl ?? this.logoUrl,
        location: location ?? this.location,
        catersOutsideArea: catersOutsideArea ?? this.catersOutsideArea,
        serviceAreas: serviceAreas ?? this.serviceAreas,
        priceRange: priceRange ?? this.priceRange,
        ratingAvg: ratingAvg ?? this.ratingAvg,
        ratingCount: ratingCount ?? this.ratingCount,
        tags: tags ?? this.tags,
        createdAt: createdAt ?? this.createdAt,
        isFeatured: isFeatured ?? this.isFeatured,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'description': description,
        'phone': phone,
        'email': email,
        'facebookLink': facebookLink,
        'websiteLink': websiteLink,
        'coverImageUrl': coverImageUrl,
        'logoUrl': logoUrl,
        'location': location.toJson(),
        'catersOutsideArea': catersOutsideArea,
        'serviceAreas': serviceAreas,
        'priceRange': priceRange,
        'ratingAvg': ratingAvg,
        'ratingCount': ratingCount,
        'tags': tags,
        'createdAt': createdAt,
        'isFeatured': isFeatured,
      };

  factory Business.fromJson(Map<String, dynamic> json) => Business(
        id: json['id'] as String,
        name: json['name'] as String,
        categoryId: json['categoryId'] as String,
        description: json['description'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        facebookLink: json['facebookLink'] as String?,
        websiteLink: json['websiteLink'] as String?,
        coverImageUrl: json['coverImageUrl'] as String?,
        logoUrl: json['logoUrl'] as String?,
        location: Location.fromJson(json['location'] as Map<String, dynamic>),
        catersOutsideArea: json['catersOutsideArea'] as bool,
        serviceAreas: (json['serviceAreas'] as List<dynamic>?)?.cast<String>(),
        priceRange: json['priceRange'] as String?,
        ratingAvg: (json['ratingAvg'] as num).toDouble(),
        ratingCount: json['ratingCount'] as int,
        tags: (json['tags'] as List<dynamic>).cast<String>(),
        createdAt: json['createdAt'] as String,
        isFeatured: json['isFeatured'] as bool?,
      );
}

class ServiceItem {
  final String id;
  final String businessId;
  final String title;
  final String description;
  final double startingPrice;
  final String unitLabel;

  const ServiceItem({
    required this.id,
    required this.businessId,
    required this.title,
    required this.description,
    required this.startingPrice,
    required this.unitLabel,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) => ServiceItem(
        id: json['id'] as String,
        businessId: json['businessId'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        startingPrice: (json['startingPrice'] as num).toDouble(),
        unitLabel: json['unitLabel'] as String,
      );
}

class PortfolioItem {
  final String id;
  final String businessId;
  final String imageUrl;
  final String caption;

  const PortfolioItem({
    required this.id,
    required this.businessId,
    required this.imageUrl,
    required this.caption,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) => PortfolioItem(
        id: json['id'] as String,
        businessId: json['businessId'] as String,
        imageUrl: json['imageUrl'] as String,
        caption: json['caption'] as String,
      );
}

class Post {
  final String id;
  final String businessId;
  final String content;
  final List<String> images;
  final String createdAt;

  const Post({
    required this.id,
    required this.businessId,
    required this.content,
    required this.images,
    required this.createdAt,
  });

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as String,
        businessId: json['businessId'] as String,
        content: json['content'] as String,
        images: (json['images'] as List<dynamic>).cast<String>(),
        createdAt: json['createdAt'] as String,
      );
}

class Review {
  final String id;
  final String businessId;
  final String userName;
  final String? userAvatar;
  final double rating;
  final String comment;
  final String createdAt;

  const Review({
    required this.id,
    required this.businessId,
    required this.userName,
    this.userAvatar,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String,
        businessId: json['businessId'] as String,
        userName: json['userName'] as String,
        userAvatar: json['userAvatar'] as String?,
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'] as String,
        createdAt: json['createdAt'] as String,
      );
}

class Category {
  final String id;
  final String name;
  final String icon;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
  });
}

class CityData {
  final String name;
  final List<String> barangays;

  const CityData({required this.name, required this.barangays});
}

class RegionData {
  final String name;
  final List<CityData> cities;

  const RegionData({required this.name, required this.cities});
}
