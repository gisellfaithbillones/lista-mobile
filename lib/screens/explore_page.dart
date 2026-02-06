import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/repository.dart';
import '../data/locations.dart';
import '../services/category_service.dart';
import '../models/models.dart';
import '../widgets/search_bar.dart';
import '../widgets/themed_text.dart';
import '../widgets/rating_stars.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  List<Business> _allBusinesses = [];
  List<Business> _searchResults = [];
  List<Map<String, dynamic>> _categories = [];
  String _query = '';
  bool _isLoading = true;
  bool _isLoadingCategories = true;
  String? _selectedRegion;
  String? _selectedCity;
   String? _selectedBarangay;
  String? _selectedCategoryId;
  double? _minRating;
  bool _onlyTravels = false;
  final _categoryService = CategoryService();

  @override
  void initState() {
    super.initState();
    _load();
    _loadCategories();
  }

  Future<void> _load() async {
    final list = await getAllBusinesses();
    if (!mounted) return;
    setState(() {
      _allBusinesses = list;
      _isLoading = false;
    });
  }

  Future<void> _loadCategories() async {
    print('ExplorePage: Starting to load categories...');
    try {
      final categories = await _categoryService.getAllCategories();
      print('ExplorePage: Successfully loaded ${categories.length} categories');
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (e) {
      print('ExplorePage: Failed to load categories: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
      });
      // Silently fail - categories will just be empty
    }
  }

  String getCategoryName(String categoryId) {
    try {
      // Try to match by converting both to strings for comparison
      final category = _categories.firstWhere(
        (c) => c['id'].toString() == categoryId,
        orElse: () => <String, dynamic>{},
      );
      return category['name'] as String? ?? 'Unknown';
    } catch (_) {
      return 'Unknown';
    }
  }

  Future<void> _onSearchChanged(String value) async {
    setState(() {
      _query = value;
    });
    if (value.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final list = await searchBusinesses(value);
    if (!mounted) return;
    setState(() {
      _searchResults = list;
      _isLoading = false;
    });
  }

  List<Business> _applyFilters(List<Business> list) {
    var result = list;
    if (_selectedCategoryId != null) {
      result = result.where((b) => b.categoryId == _selectedCategoryId).toList();
    }
    if (_minRating != null) {
      result = result.where((b) => b.ratingAvg >= _minRating!).toList();
    }
    if (_onlyTravels) {
      result = result.where((b) => b.catersOutsideArea == true).toList();
    }
    return result;
  }

  List<Business> get _featured =>
      _applyFilters(_allBusinesses.where((b) => b.isFeatured == true).toList());

  List<Business> get _nearby {
    if (_selectedRegion != null && _selectedCity != null) {
      Iterable<Business> filtered = _allBusinesses.where(
        (b) =>
            b.location.region == _selectedRegion &&
            b.location.city == _selectedCity,
      );
      if (_selectedBarangay != null) {
        filtered = filtered.where(
          (b) => b.location.barangay == _selectedBarangay,
        );
      }
      return _applyFilters(filtered.toList());
    }
    final metro = _allBusinesses
        .where((b) => b.location.region == 'Metro Manila')
        .toList();
    final base = metro.isNotEmpty ? metro : _allBusinesses;
    return _applyFilters(base);
  }

  List<Business> get _recent {
    final copy = [..._allBusinesses];
    copy.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );
    return _applyFilters(copy);
  }

  Future<void> _openFilters() async {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final theme = isDark ? AppColors.dark : AppColors.light;

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String? tempCategoryId = _selectedCategoryId;
        String tempRegion = _selectedRegion ?? getRegions().first;
        String tempCity =
            _selectedCity ?? getCitiesByRegion(tempRegion).first;
        String tempBarangay = _selectedBarangay ??
            (getBarangaysByCity(tempRegion, tempCity).isNotEmpty
                ? getBarangaysByCity(tempRegion, tempCity).first
                : '');
        bool tempTravels = _onlyTravels;
        double? tempMinRating = _minRating;

        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: theme.backgroundRoot,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(BorderRadiusValues.xl),
                  topRight: Radius.circular(BorderRadiusValues.xl),
                ),
              ),
              child: StatefulBuilder(
                builder: (context, setModalState) {
                  final regions = getRegions();
                  final cities = getCitiesByRegion(tempRegion);
                  final ratingOptions = <double?>[
                    null,
                    3,
                    3.5,
                    4,
                    4.5,
                  ];
                  final ratingLabels = ['Any', '3+', '3.5+', '4+', '4.5+'];

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spacing.lg,
                          vertical: Spacing.md,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  tempCategoryId = null;
                                  tempRegion = regions.first;
                                  tempCity = getCitiesByRegion(tempRegion).first;
                                  tempTravels = false;
                                  tempMinRating = null;
                                });
                              },
                              child: ThemedText(
                                'Clear',
                                type: ThemedTextType.body,
                                color: theme.link,
                              ),
                            ),
                            const ThemedText(
                              'Filters',
                              type: ThemedTextType.h3,
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: Spacing.lg,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ThemedText(
                                'Category',
                                type: ThemedTextType.h4,
                              ),
                              const SizedBox(height: Spacing.sm),
                              Wrap(
                                spacing: Spacing.sm,
                                runSpacing: Spacing.sm,
                                children: [
                                  for (final c in _categories)
                                    _CategoryChip(
                                      label: c['name'] as String,
                                      selected: c['id'].toString() == tempCategoryId,
                                      onTap: () {
                                        setModalState(() {
                                          final categoryId = c['id'].toString();
                                          tempCategoryId =
                                              categoryId == tempCategoryId
                                                  ? null
                                                  : categoryId;
                                        });
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: Spacing.lg),
                              const ThemedText(
                                'Location',
                                type: ThemedTextType.h4,
                              ),
                              const SizedBox(height: Spacing.sm),
                              const ThemedText(
                                'Region',
                                type: ThemedTextType.small,
                              ),
                              const SizedBox(height: Spacing.xs),
                              Container(
                                decoration: BoxDecoration(
                                  color: theme.backgroundDefault,
                                  borderRadius: BorderRadius.circular(
                                      BorderRadiusValues.md),
                                  boxShadow: AppShadows.card,
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: tempRegion,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.border),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.border),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.primary),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: Spacing.lg,
                                      vertical: 12,
                                    ),
                                  ),
                                  items: regions
                                      .map(
                                        (r) => DropdownMenuItem(
                                          value: r,
                                          child: Text(r),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setModalState(() {
                                      tempRegion = value;
                                      final newCities =
                                          getCitiesByRegion(tempRegion);
                                      if (!newCities.contains(tempCity) &&
                                          newCities.isNotEmpty) {
                                        tempCity = newCities.first;
                                      }
                                      final newBarangays =
                                          getBarangaysByCity(
                                              tempRegion, tempCity);
                                      if (!newBarangays
                                              .contains(tempBarangay) &&
                                          newBarangays.isNotEmpty) {
                                        tempBarangay = newBarangays.first;
                                      }
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: Spacing.md),
                              const ThemedText(
                                'City or Municipality',
                                type: ThemedTextType.small,
                              ),
                              const SizedBox(height: Spacing.xs),
                              Container(
                                decoration: BoxDecoration(
                                  color: theme.backgroundDefault,
                                  borderRadius: BorderRadius.circular(
                                      BorderRadiusValues.md),
                                  boxShadow: AppShadows.card,
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: tempCity,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.border),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.border),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.primary),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: Spacing.lg,
                                      vertical: 12,
                                    ),
                                  ),
                                  items: cities
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setModalState(() {
                                      tempCity = value;
                                      final newBarangays =
                                          getBarangaysByCity(
                                              tempRegion, tempCity);
                                      if (!newBarangays
                                              .contains(tempBarangay) &&
                                          newBarangays.isNotEmpty) {
                                        tempBarangay = newBarangays.first;
                                      }
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: Spacing.md),
                              const ThemedText(
                                'Barangay',
                                type: ThemedTextType.small,
                              ),
                              const SizedBox(height: Spacing.xs),
                              Container(
                                decoration: BoxDecoration(
                                  color: theme.backgroundDefault,
                                  borderRadius: BorderRadius.circular(
                                      BorderRadiusValues.md),
                                  boxShadow: AppShadows.card,
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: tempBarangay.isEmpty
                                      ? null
                                      : tempBarangay,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.border),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.border),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                          BorderRadiusValues.md),
                                      borderSide:
                                          BorderSide(color: theme.primary),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: Spacing.lg,
                                      vertical: 12,
                                    ),
                                  ),
                                  items: getBarangaysByCity(
                                          tempRegion, tempCity)
                                      .map(
                                        (b) => DropdownMenuItem(
                                          value: b,
                                          child: Text(b),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    setModalState(() {
                                      tempBarangay = value ?? '';
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(height: Spacing.lg),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const ThemedText(
                                        'Caters Outside Area',
                                        type: ThemedTextType.small,
                                      ),
                                      const SizedBox(height: Spacing.xs),
                                      ThemedText(
                                        'Show businesses that travel\nto other locations',
                                        type: ThemedTextType.caption,
                                        lightColor: theme.textSecondary,
                                        darkColor: theme.textSecondary,
                                      ),
                                    ],
                                  ),
                                  Switch(
                                    value: tempTravels,
                                    onChanged: (v) {
                                      setModalState(() {
                                        tempTravels = v;
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: Spacing.lg),
                              const ThemedText(
                                'Minimum Rating',
                                type: ThemedTextType.h4,
                              ),
                              const SizedBox(height: Spacing.sm),
                              Wrap(
                                spacing: Spacing.sm,
                                children: List.generate(
                                  ratingOptions.length,
                                  (i) {
                                    final value = ratingOptions[i];
                                    final selected = value == tempMinRating;
                                    return ChoiceChip(
                                      label: Text(ratingLabels[i]),
                                      selected: selected,
                                      selectedColor: theme.primary,
                                      backgroundColor:
                                          theme.backgroundSecondary,
                                      labelStyle: TextStyle(
                                        color: selected
                                            ? theme.buttonText
                                            : theme.textSecondary,
                                      ),
                                      onSelected: (_) {
                                        setModalState(() {
                                          tempMinRating = value;
                                        });
                                      },
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: Spacing.xl),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(Spacing.lg),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  BorderRadiusValues.full,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).pop({
                                'categoryId': tempCategoryId,
                                'region': tempRegion,
                                'city': tempCity,
                                'barangay': tempBarangay.isEmpty
                                    ? null
                                    : tempBarangay,
                                'travels': tempTravels,
                                'minRating': tempMinRating,
                              });
                            },
                            child: const ThemedText(
                              'Apply Filters',
                              type: ThemedTextType.button,
                              lightColor: Colors.white,
                              darkColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );

    if (result != null && mounted) {
      setState(() {
        _selectedCategoryId = result['categoryId'] as String?;
        _selectedRegion = result['region'] as String;
        _selectedCity = result['city'] as String;
        _selectedBarangay = result['barangay'] as String?;
        _onlyTravels = result['travels'] as bool? ?? false;
        _minRating = result['minRating'] as double?;
      });
    }
  }

  Widget _buildBusinessCard(Business b, {bool compact = false}) {
    final bg = Theme.of(context).brightness == Brightness.dark
        ? AppColors.dark.backgroundDefault
        : AppColors.light.backgroundDefault;

    return Container(
      width: compact ? 220 : double.infinity,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(BorderRadiusValues.lg),
        boxShadow: AppShadows.card,
      ),
      padding: EdgeInsets.all(compact ? Spacing.md : Spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: compact ? 70 : 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(BorderRadiusValues.md),
              gradient: const LinearGradient(
                colors: [Color(0xFFE3F2FF), Color(0xFFF5F9FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          SizedBox(height: compact ? Spacing.sm : Spacing.md),
          ThemedText(b.name, type: ThemedTextType.h4),
          SizedBox(height: compact ? 2 : Spacing.xs),
          ThemedText(
            getCategoryName(b.categoryId),
            type: ThemedTextType.small,
          ),
          SizedBox(height: compact ? 2 : Spacing.xs),
          RatingStars(rating: b.ratingAvg, count: b.ratingCount),
          SizedBox(height: compact ? 2 : Spacing.xs),
          Row(
            children: [
              Expanded(
                child: ThemedText(
                  '${b.location.city}, ${b.location.region}',
                  type: ThemedTextType.small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (b.catersOutsideArea == true) ...[
                const SizedBox(width: Spacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.light.primary,
                    borderRadius:
                        BorderRadius.circular(BorderRadiusValues.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.directions_car_filled_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      ThemedText(
                        'Travels',
                        type: ThemedTextType.caption,
                        lightColor: Colors.white,
                        darkColor: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;

    return Scaffold(
      backgroundColor: colors.backgroundRoot,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.event_available, size: 24),
                SizedBox(width: Spacing.sm),
                ThemedText('lysta', type: ThemedTextType.h3),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            InkWell(
              borderRadius: BorderRadius.circular(BorderRadiusValues.md),
              onTap: () async {
                final result = await showDialog<Map<String, String?>>(
                  context: context,
                  builder: (context) {
                    String tempRegion = _selectedRegion ?? getRegions().first;
                    String tempCity = _selectedCity ??
                        getCitiesByRegion(tempRegion).first;
                    String tempBarangay = _selectedBarangay ??
                        (getBarangaysByCity(tempRegion, tempCity).isNotEmpty
                            ? getBarangaysByCity(tempRegion, tempCity).first
                            : '');
                    return Dialog(
                      insetPadding: const EdgeInsets.all(Spacing.lg),
                      child: StatefulBuilder(
                        builder: (context, setModalState) {
                          final regions = getRegions();
                          final cities = getCitiesByRegion(tempRegion);
                          return Padding(
                            padding: const EdgeInsets.all(Spacing.lg),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const ThemedText(
                                  'Select location',
                                  type: ThemedTextType.h3,
                                ),
                                const SizedBox(height: Spacing.md),
                                ThemedText(
                                  'Region',
                                  type: ThemedTextType.small,
                                ),
                                const SizedBox(height: Spacing.xs),
                                DropdownButton<String>(
                                  isExpanded: true,
                                  value: tempRegion,
                                  items: regions
                                      .map(
                                        (r) => DropdownMenuItem(
                                          value: r,
                                          child: Text(r),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setModalState(() {
                                      tempRegion = value;
                                      final newCities =
                                          getCitiesByRegion(tempRegion);
                                      if (!newCities.contains(tempCity) &&
                                          newCities.isNotEmpty) {
                                        tempCity = newCities.first;
                                      }
                                      final newBarangays =
                                          getBarangaysByCity(
                                              tempRegion, tempCity);
                                      if (!newBarangays
                                              .contains(tempBarangay) &&
                                          newBarangays.isNotEmpty) {
                                        tempBarangay = newBarangays.first;
                                      }
                                    });
                                  },
                                ),
                                const SizedBox(height: Spacing.md),
                                ThemedText(
                                  'City or Municipality',
                                  type: ThemedTextType.small,
                                ),
                                const SizedBox(height: Spacing.xs),
                                DropdownButton<String>(
                                  isExpanded: true,
                                  value: tempCity,
                                  items: cities
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setModalState(() {
                                      tempCity = value;
                                      final newBarangays =
                                          getBarangaysByCity(
                                              tempRegion, tempCity);
                                      if (!newBarangays
                                              .contains(tempBarangay) &&
                                          newBarangays.isNotEmpty) {
                                        tempBarangay = newBarangays.first;
                                      }
                                    });
                                  },
                                ),
                                const SizedBox(height: Spacing.md),
                                const ThemedText(
                                  'Barangay',
                                  type: ThemedTextType.small,
                                ),
                                const SizedBox(height: Spacing.xs),
                                DropdownButton<String>(
                                  isExpanded: true,
                                  value: tempBarangay.isEmpty
                                      ? null
                                      : tempBarangay,
                                  items: getBarangaysByCity(
                                          tempRegion, tempCity)
                                      .map(
                                        (b) => DropdownMenuItem(
                                          value: b,
                                          child: Text(b),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    setModalState(() {
                                      tempBarangay = value ?? '';
                                    });
                                  },
                                ),
                                const SizedBox(height: Spacing.lg),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop({
                                        'region': tempRegion,
                                        'city': tempCity,
                                        'barangay': tempBarangay.isEmpty
                                            ? null
                                            : tempBarangay,
                                      });
                                    },
                                    child: const Text('Apply'),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                );

                if (result != null && mounted) {
                  setState(() {
                    _selectedRegion = result['region'];
                    _selectedCity = result['city'];
                    _selectedBarangay = result['barangay'];
                  });
                }
              },
              child: Row(
                children: [
                  const Icon(Icons.place_outlined, size: 18),
                  const SizedBox(width: Spacing.xs),
                  ThemedText(
                    _selectedRegion != null && _selectedCity != null
                        ? _selectedBarangay != null
                            ? '${_selectedBarangay!}, ${_selectedCity!}'
                            : '${_selectedCity!}, ${_selectedRegion!}'
                        : 'Select Location',
                    type: ThemedTextType.small,
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: 18),
                ],
              ),
            ),
            const SizedBox(height: Spacing.md),
            SearchBarWidget(
              value: _query,
              onChanged: _onSearchChanged,
              placeholder: 'Search event services...',
              showFilter: true,
              onFilterPress: _openFilters,
            ),
            if (_query.isEmpty) ...[
              const SizedBox(height: Spacing.md),
              if (_isLoadingCategories)
                const SizedBox(
                  height: 40,
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Wrap(
                  spacing: Spacing.sm,
                  runSpacing: Spacing.sm,
                  children: [
                    for (final c in _categories)
                      _CategoryChip(
                        label: c['name'] as String,
                        selected: c['id'].toString() == _selectedCategoryId,
                        onTap: () {
                          setState(() {
                            final categoryId = c['id'].toString();
                            _selectedCategoryId =
                                categoryId == _selectedCategoryId ? null : categoryId;
                          });
                        },
                      ),
                  ],
                ),
              const SizedBox(height: Spacing.md),
            ] else ...[
              const SizedBox(height: Spacing.md),
              ThemedText(
                'Search results',
                type: ThemedTextType.h4,
              ),
              const SizedBox(height: Spacing.sm),
            ],
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _query.isNotEmpty
                      ? (_applyFilters(_searchResults).isEmpty
                          ? const EmptyState(
                              imagePath: 'assets/images/empty-services.png',
                              title: 'No businesses found',
                              description:
                                  'Try adjusting your search to discover more services.',
                            )
                          : ListView.separated(
                              itemCount: _applyFilters(_searchResults).length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: Spacing.md),
                              itemBuilder: (context, index) =>
                                  _buildBusinessCard(
                                      _applyFilters(_searchResults)[index]),
                            ))
                      : ListView(
                          shrinkWrap: false,
                          children: [
                            if (_featured.isNotEmpty) ...[
                              const SectionHeader(
                                title: 'Featured',
                                actionLabel: 'See all',
                              ),
                              SizedBox(
                                height: 220,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _featured.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: Spacing.md),
                                  itemBuilder: (context, index) =>
                                      _buildBusinessCard(
                                    _featured[index],
                                    compact: true,
                                  ),
                                ),
                              ),
                              const SizedBox(height: Spacing.xl),
                            ],
                            if (_nearby.isNotEmpty) ...[
                              const SectionHeader(
                                title: 'Nearby Services',
                                actionLabel: 'See all',
                              ),
                              SizedBox(
                                height: 220,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _nearby.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: Spacing.md),
                                  itemBuilder: (context, index) =>
                                      _buildBusinessCard(
                                    _nearby[index],
                                    compact: true,
                                  ),
                                ),
                              ),
                              const SizedBox(height: Spacing.xl),
                            ],
                            if (_recent.isNotEmpty) ...[
                              const SectionHeader(
                                title: 'Recently Added',
                                actionLabel: 'See all',
                              ),
                              SizedBox(
                                height: 220,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _recent.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: Spacing.md),
                                  itemBuilder: (context, index) =>
                                      _buildBusinessCard(
                                    _recent[index],
                                    compact: true,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _CategoryChip({
    required this.label,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).brightness == Brightness.dark
        ? AppColors.dark
        : AppColors.light;
    final bgColor = selected ? theme.primary : theme.backgroundDefault;
    final borderColor = selected ? theme.primary : theme.border;
    final textColor = selected ? theme.buttonText : theme.text;

    return InkWell(
      borderRadius: BorderRadius.circular(BorderRadiusValues.full),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: Spacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(BorderRadiusValues.full),
          border: Border.all(color: borderColor),
        ),
        child: ThemedText(
          label,
          type: ThemedTextType.small,
          lightColor: textColor,
          darkColor: textColor,
        ),
      ),
    );
  }
}


