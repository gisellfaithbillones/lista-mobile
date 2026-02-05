import 'package:flutter/foundation.dart';

/// In-memory draft model for the Create Business flow.
///
/// This is not persisted yet – it's just a convenient container
/// for all fields across the 5-step wizard.
class BusinessDraft {
  String businessName;
  String category;
  String description;

  String phoneNumber;
  String emailAddress;
  String facebookPage;
  String website;

  String region;
  String city;
  String barangay;

  bool caterOutsideArea;
  List<String> serviceAreas;

  String priceRange;

  BusinessDraft({
    this.businessName = '',
    this.category = '',
    this.description = '',
    this.phoneNumber = '',
    this.emailAddress = '',
    this.facebookPage = '',
    this.website = '',
    this.region = '',
    this.city = '',
    this.barangay = '',
    this.caterOutsideArea = false,
    List<String>? serviceAreas,
    this.priceRange = '',
  }) : serviceAreas = serviceAreas ?? <String>[];

  BusinessDraft copyWith({
    String? businessName,
    String? category,
    String? description,
    String? phoneNumber,
    String? emailAddress,
    String? facebookPage,
    String? website,
    String? region,
    String? city,
    String? barangay,
    bool? caterOutsideArea,
    List<String>? serviceAreas,
    String? priceRange,
  }) {
    return BusinessDraft(
      businessName: businessName ?? this.businessName,
      category: category ?? this.category,
      description: description ?? this.description,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      emailAddress: emailAddress ?? this.emailAddress,
      facebookPage: facebookPage ?? this.facebookPage,
      website: website ?? this.website,
      region: region ?? this.region,
      city: city ?? this.city,
      barangay: barangay ?? this.barangay,
      caterOutsideArea: caterOutsideArea ?? this.caterOutsideArea,
      serviceAreas: serviceAreas ?? List<String>.from(this.serviceAreas),
      priceRange: priceRange ?? this.priceRange,
    );
  }

  @override
  String toString() {
    return 'BusinessDraft(businessName: $businessName, category: $category, region: $region, city: $city, barangay: $barangay)';
  }
}

