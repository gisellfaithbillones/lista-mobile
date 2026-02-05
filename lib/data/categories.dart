import '../models/models.dart';

const List<Category> categories = [
  Category(id: 'host', name: 'Host Services', icon: 'mic'),
  Category(id: 'planner', name: 'Event Planner', icon: 'calendar'),
  Category(id: 'stylist', name: 'Event Stylist', icon: 'feather'),
  Category(id: 'catering', name: 'Catering', icon: 'coffee'),
  Category(id: 'photo', name: 'Photo & Video', icon: 'camera'),
  Category(id: 'sound', name: 'Sound & Lights', icon: 'speaker'),
  Category(id: 'venue', name: 'Venue', icon: 'home'),
  Category(id: 'flowers', name: 'Flowers & Decor', icon: 'gift'),
  Category(id: 'cake', name: 'Cake & Desserts', icon: 'heart'),
  Category(id: 'entertainment', name: 'Entertainment', icon: 'music'),
];

Category? getCategoryById(String id) {
  try {
    return categories.firstWhere((c) => c.id == id);
  } catch (_) {
    return null;
  }
}

String getCategoryName(String id) {
  final c = getCategoryById(id);
  return c?.name ?? 'Unknown';
}
