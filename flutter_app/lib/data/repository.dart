import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import 'mock_data.dart';

const _keyBusinesses = 'eventdir_businesses';
const _keyFavorites = 'eventdir_favorites';
const _keyMyBusiness = 'eventdir_my_business';
const _keyInitialized = 'eventdir_initialized';

Future<SharedPreferences> _prefs() => SharedPreferences.getInstance();

Future<void> initializeData() async {
  final p = await _prefs();
  if (p.getBool(_keyInitialized) == true) return;
  await p.setString(_keyBusinesses, jsonEncode(mockBusinesses.map((b) => b.toJson()).toList()));
  await p.setStringList(_keyFavorites, []);
  await p.setBool(_keyInitialized, true);
}

Future<List<Business>> getAllBusinesses() async {
  await initializeData();
  final p = await _prefs();
  final raw = p.getString(_keyBusinesses);
  if (raw == null) return mockBusinesses;
  try {
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Business.fromJson(e as Map<String, dynamic>)).toList();
  } catch (_) {
    return mockBusinesses;
  }
}

Future<Business?> getBusinessById(String id) async {
  final list = await getAllBusinesses();
  try {
    return list.firstWhere((b) => b.id == id);
  } catch (_) {
    return null;
  }
}

Future<List<Business>> getFeaturedBusinesses() async {
  final list = await getAllBusinesses();
  return list.where((b) => b.isFeatured == true).toList();
}

Future<List<Business>> searchBusinesses(String query) async {
  final list = await getAllBusinesses();
  final q = query.toLowerCase();
  return list.where((b) {
    if (b.name.toLowerCase().contains(q)) return true;
    if (b.description.toLowerCase().contains(q)) return true;
    if (b.tags.any((t) => t.toLowerCase().contains(q))) return true;
    return false;
  }).toList();
}

Future<Business> addBusiness(Map<String, dynamic> data) async {
  final list = await getAllBusinesses();
  final loc = data['location'] as Map<String, dynamic>;
  final newB = Business(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    name: data['name'] as String,
    categoryId: data['categoryId'] as String,
    description: data['description'] as String,
    phone: data['phone'] as String,
    email: data['email'] as String,
    facebookLink: data['facebookLink'] as String?,
    websiteLink: data['websiteLink'] as String?,
    location: Location(
      region: loc['region'] as String,
      city: loc['city'] as String,
      barangay: loc['barangay'] as String,
    ),
    catersOutsideArea: data['catersOutsideArea'] as bool,
    serviceAreas: (data['serviceAreas'] as List<dynamic>?)?.cast<String>(),
    priceRange: data['priceRange'] as String?,
    ratingAvg: 0,
    ratingCount: 0,
    tags: (data['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    createdAt: DateTime.now().toIso8601String().split('T')[0],
    isFeatured: false,
  );
  list.add(newB);
  final p = await _prefs();
  await p.setString(_keyBusinesses, jsonEncode(list.map((b) => b.toJson()).toList()));
  return newB;
}

Future<Business?> updateBusiness(String id, Map<String, dynamic> updates) async {
  final list = await getAllBusinesses();
  final i = list.indexWhere((b) => b.id == id);
  if (i == -1) return null;
  final old = list[i];
  Location loc = old.location;=
  if (updates['location'] != null) {
    final m = updates['location'] as Map<String, dynamic>;
    loc = Location(
      region: m['region'] as String,
      city: m['city'] as String,
      barangay: m['barangay'] as String,
    );
  }
  list[i] = old.copyWith(
    name: updates['name'] as String? ?? old.name,
    categoryId: updates['categoryId'] as String? ?? old.categoryId,
    description: updates['description'] as String? ?? old.description,
    phone: updates['phone'] as String? ?? old.phone,
    email: updates['email'] as String? ?? old.email,
    facebookLink: updates['facebookLink'] as String? ?? old.facebookLink,
    websiteLink: updates['websiteLink'] as String? ?? old.websiteLink,
    location: loc,
    catersOutsideArea: updates['catersOutsideArea'] as bool? ?? old.catersOutsideArea,
    serviceAreas: (updates['serviceAreas'] as List<dynamic>?)?.cast<String>() ?? old.serviceAreas,
    priceRange: updates['priceRange'] as String? ?? old.priceRange,
    tags: (updates['tags'] as List<dynamic>?)?.cast<String>() ?? old.tags,
  );
  final p = await _prefs();
  await p.setString(_keyBusinesses, jsonEncode(list.map((b) => b.toJson()).toList()));
  return list[i];
}

Future<List<ServiceItem>> getServicesByBusinessId(String businessId) async {
  return mockServices.where((s) => s.businessId == businessId).toList();
}

Future<List<PortfolioItem>> getPortfolioByBusinessId(String businessId) async {
  return mockPortfolio.where((p) => p.businessId == businessId).toList();
}

Future<List<Post>> getPostsByBusinessId(String businessId) async {
  final list = mockPosts.where((p) => p.businessId == businessId).toList();
  list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
}

Future<List<Review>> getReviewsByBusinessId(String businessId) async {
  final list = mockReviews.where((r) => r.businessId == businessId).toList();
  list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
}

Future<List<String>> getFavorites() async {
  await initializeData();
  final p = await _prefs();
  return p.getStringList(_keyFavorites) ?? [];
}

Future<bool> toggleFavorite(String businessId) async {
  final fav = await getFavorites();
  final added = !fav.contains(businessId);
  if (added) {
    fav.add(businessId);
  } else {
    fav.remove(businessId);
  }
  final p = await _prefs();
  await p.setStringList(_keyFavorites, fav);
  return added;
}

Future<List<Business>> getFavoriteBusinesses() async {
  final fav = await getFavorites();
  final all = await getAllBusinesses();
  return all.where((b) => fav.contains(b.id)).toList();
}

Future<String?> getMyBusiness() async {
  await initializeData();
  final p = await _prefs();
  return p.getString(_keyMyBusiness);
}

Future<void> setMyBusiness(String businessId) async {
  final p = await _prefs();
  await p.setString(_keyMyBusiness, businessId);
}
