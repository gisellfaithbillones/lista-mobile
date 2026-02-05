import '../models/models.dart';

const List<RegionData> locationData = [
  RegionData(
    name: 'Metro Manila',
    cities: [
      CityData(name: 'Manila', barangays: ['Ermita', 'Malate', 'Intramuros', 'Sampaloc', 'Tondo', 'Binondo']),
      CityData(name: 'Makati', barangays: ['Poblacion', 'Bel-Air', 'San Lorenzo', 'Legaspi Village', 'Salcedo Village']),
      CityData(name: 'Quezon City', barangays: ['Diliman', 'Cubao', 'Fairview', 'Novaliches', 'Commonwealth']),
      CityData(name: 'Pasig', barangays: ['Ortigas', 'Kapitolyo', 'Ugong', 'Manggahan', 'Pinagbuhatan']),
      CityData(name: 'Taguig', barangays: ['BGC', 'Fort Bonifacio', 'Ususan', 'Signal Village', 'Western Bicutan']),
    ],
  ),
  RegionData(
    name: 'Central Luzon',
    cities: [
      CityData(name: 'Angeles City', barangays: ['Balibago', 'Anunas', 'Malabanias', 'Pulung Maragul', 'Cutcut']),
      CityData(name: 'San Fernando', barangays: ['Dolores', 'San Agustin', 'Santo Rosario', 'Calulut', 'Del Pilar']),
      CityData(name: 'Clark', barangays: ['Clark Freeport', 'Margot', 'Sapang Bato']),
    ],
  ),
  RegionData(
    name: 'Calabarzon',
    cities: [
      CityData(name: 'Tagaytay', barangays: ['Maharlika', 'Silang Junction', 'Mendez Crossing', 'Kaybagal']),
      CityData(name: 'Antipolo', barangays: ['Dela Paz', 'Mayamot', 'San Jose', 'Cupang', 'Mambugan']),
      CityData(name: 'Calamba', barangays: ['Parian', 'Real', 'Canlubang', 'Crossing', 'Palo Alto']),
    ],
  ),
  RegionData(
    name: 'Central Visayas',
    cities: [
      CityData(name: 'Cebu City', barangays: ['Lahug', 'Mabolo', 'Banilad', 'IT Park', 'Fuente']),
      CityData(name: 'Mandaue', barangays: ['Centro', 'Subangdaku', 'Tipolo', 'Banilad', 'Casili']),
      CityData(name: 'Lapu-Lapu', barangays: ['Mactan', 'Punta Engano', 'Maribago', 'Basak', 'Pusok']),
    ],
  ),
  RegionData(
    name: 'Davao Region',
    cities: [
      CityData(name: 'Davao City', barangays: ['Poblacion', 'Lanang', 'Buhangin', 'Ecoland', 'Matina']),
      CityData(name: 'Tagum', barangays: ['Magugpo', 'Visayan Village', 'New Balamban', 'Apokon']),
    ],
  ),
];

List<String> getRegions() => locationData.map((r) => r.name).toList();

List<String> getCitiesByRegion(String region) {
  final r = locationData.where((e) => e.name == region);
  if (r.isEmpty) return [];
  return r.first.cities.map((c) => c.name).toList();
}

List<String> getBarangaysByCity(String region, String city) {
  final r = locationData.where((e) => e.name == region);
  if (r.isEmpty) return [];
  final c = r.first.cities.where((e) => e.name == city);
  if (c.isEmpty) return [];
  return c.first.barangays;
}
