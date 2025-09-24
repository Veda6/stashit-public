import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/category_stat.dart';
import '../../models/category_stats_response.dart';
import '../../services/api_service.dart';
import './widgets/category_card_widget.dart';
import './widgets/category_options_bottom_sheet.dart';
import './widgets/create_tag_bottom_sheet.dart';
import './widgets/custom_tag_chip_widget.dart';
import './widgets/empty_category_placeholder.dart';

class ContentCategories extends StatefulWidget {
  const ContentCategories({Key? key}) : super(key: key);

  @override
  State<ContentCategories> createState() => _ContentCategoriesState();
}

class _ContentCategoriesState extends State<ContentCategories> with TickerProviderStateMixin {
  bool _isGridView = true;
  String _sortBy = 'recent';
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _searchAnimationController;
  late Animation<double> _searchAnimation;

  Map<String, CategoryStat> _categoryStats = {};
  bool _isLoading = true;
  String? _errorMessage;

  late List<Map<String, dynamic>> _customTags;
  List<Map<String, dynamic>> getCustomTags() {
    // Example: return an empty list or add sample tags if needed
    return [];
    // Or, for sample tags:
    // return [
    //   {"id": 1, "name": "Favorites", "itemCount": 5, "color": Colors.blue},
    //   {"id": 2, "name": "To Review", "itemCount": 2, "color": Colors.green},
    // ];
  }

  @override
  void initState() {
    super.initState();
    _customTags = getCustomTags();
    _fetchCategoryStats();
    _searchAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _searchAnimation = CurvedAnimation(
      parent: _searchAnimationController,
      curve: Curves.easeInOut,
    );
    _scrollController.addListener(_onScroll);
  }

  final List<Color> themeColors = [
    AppTheme.primaryLight,
    AppTheme.primaryDark,
    AppTheme.surfaceLight,
    AppTheme.surfaceDark,
    Colors.blue,
    Colors.green,
    Colors.orange,
    // Add more theme colors as needed
  ];

  String getThumbnailForCategory(String name) {
    // Handle special cases where file names don’t follow simple TitleCase
    const specialCases = {
      'diy': 'DIY',
      'self-improvement': 'Self-Improvement',
      'travel tips': 'TravelTips',
    };

    final lower = name.toLowerCase();
    if (specialCases.containsKey(lower)) {
      return 'assets/categories/${specialCases[lower]}.png';
    }

    // Generic: convert to TitleCase and remove spaces/hyphens
    String toTitleCase(String text) {
      return text.split(RegExp(r'[\s-]+')).map((word) => word.isEmpty ? '' : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}').join();
    }

    final fileName = toTitleCase(name);
    return 'assets/categories/$fileName.png';
  }

  Future<void> _fetchCategoryStats() async {
    try {
      final stats = await ApiService().getCategoryStats();
      final random = Random();
      final Map<String, CategoryStat> coloredStats = {};
      stats.categories.forEach((name, stat) {
        if (stat.count > 0) {
          coloredStats[name] = CategoryStat(
            count: stat.count,
            recentTitles: stat.recentTitles,
            categoryColor: themeColors[random.nextInt(themeColors.length)],
            thumbnailUrl: getThumbnailForCategory(name),
          );
        }
      });
      setState(() {
        _categoryStats = coloredStats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _searchAnimationController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 100 && _isSearchVisible) {
      setState(() {
        _isSearchVisible = false;
      });
      _searchAnimationController.reverse();
    } else if (_scrollController.offset <= 100 && !_isSearchVisible) {
      setState(() {
        _isSearchVisible = true;
      });
      _searchAnimationController.forward();
    }
  }

  void _toggleView() {
    setState(() {
      _isGridView = !_isGridView;
    });
  }

  void _showSortOptions() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Sort Categories',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),
            ...[
              {'value': 'recent', 'label': 'Most Recent'},
              {'value': 'count', 'label': 'Item Count'},
              {'value': 'name', 'label': 'Alphabetical'},
            ].map((option) => ListTile(
                  title: Text(option['label'] as String),
                  trailing: _sortBy == option['value']
                      ? CustomIconWidget(
                          iconName: 'check',
                          size: 20,
                          color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                        )
                      : null,
                  onTap: () {
                    setState(() {
                      _sortBy = option['value'] as String;
                    });
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                )),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showCategoryOptions(String categoryName) {
    final stat = _categoryStats[categoryName];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => CategoryOptionsBottomSheet(
        categoryName: categoryName,
        currentColor: stat?.categoryColor ?? Colors.grey,
        onRename: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          _showRenameDialog(categoryName);
        },
        onChangeColor: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          _showColorPicker(categoryName);
        },
        onNotificationSettings: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
        },
        onDelete: () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
          setState(() {
            _categoryStats.remove(categoryName);
          });
        },
      ),
    );
  }

  void _showColorPicker(String categoryName) {
    final List<Color> colors = [
      const Color(0xFF3B82F6),
      const Color(0xFF059669),
      const Color(0xFFD97706),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
      const Color(0xFF06B6D4),
      const Color(0xFF84CC16),
      const Color(0xFFF97316),
    ];
    final stat = _categoryStats[categoryName];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Color'),
        content: Wrap(
          spacing: 12,
          children: colors
              .map((color) => GestureDetector(
                    onTap: () {
                      setState(() {
                        final stat = _categoryStats[categoryName];
                        if (stat != null) {
                          _categoryStats[categoryName] = CategoryStat(
                            count: stat.count,
                            recentTitles: stat.recentTitles,
                            categoryColor: color,
                            thumbnailUrl: stat.thumbnailUrl,
                          );
                        }
                      });
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: stat?.categoryColor == color ? Border.all(color: Colors.white, width: 3) : null,
                      ),
                    ),
                  ))
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showRenameDialog(String oldCategoryName) {
    final TextEditingController controller = TextEditingController(text: oldCategoryName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Category'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'Enter new name',
          ),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != oldCategoryName) {
                setState(() {
                  final stat = _categoryStats.remove(oldCategoryName);
                  if (stat != null) {
                    _categoryStats[newName] = stat;
                  }
                });
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showCreateTagBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CreateTagBottomSheet(
          onCreateTag: (tagName, tagColor) {
            setState(() {
              _customTags.add({
                "id": _customTags.length + 1,
                "name": tagName,
                "itemCount": 0,
                "color": tagColor,
              });
            });
          },
        ),
      ),
    );
  }

  void _onCategoryTap(String categoryName) {
    Navigator.pushNamed(context, AppRoutes.contentDetailView);
  }

  void _onTagTap(Map<String, dynamic> tag) {
    Navigator.pushNamed(context, AppRoutes.searchAndFilter);
  }

  void _onSaveContent() {
    Navigator.pushNamed(context, AppRoutes.shareExtensionInterface);
  }

  Future<void> _onRefresh() async {
    await _fetchCategoryStats();
  }

  List<MapEntry<String, CategoryStat>> get _filteredCategories {
    if (_categoryStats == null) return [];
    var entries = _categoryStats.entries.toList();

    if (_searchController.text.isNotEmpty) {
      entries = entries.where((entry) => entry.key.toLowerCase().contains(_searchController.text.toLowerCase())).toList();
    }

    switch (_sortBy) {
      case 'count':
        entries.sort((a, b) => b.value.count.compareTo(a.value.count));
        break;
      case 'name':
        entries.sort((a, b) => a.key.compareTo(b.key));
        break;
      case 'recent':
      default:
        // Keep original order
        break;
    }

    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                pinned: false,
                backgroundColor: isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(context).pushReplacementNamed(AppRoutes.homeFeed);
                    }
                  },
                ),
                title: Text(
                  'Categories',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                      ),
                ),
                actions: [
                  IconButton(
                    onPressed: _toggleView,
                    icon: CustomIconWidget(
                      iconName: _isGridView ? 'view_list' : 'grid_view',
                      size: 24,
                      color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                    ),
                  ),
                  IconButton(
                    onPressed: _showSortOptions,
                    icon: CustomIconWidget(
                      iconName: 'sort',
                      size: 24,
                      color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                    ),
                  ),
                ],
              ),

              // Search Bar
              SliverToBoxAdapter(
                child: AnimatedBuilder(
                  animation: _searchAnimation,
                  builder: (context, child) => SizeTransition(
                    sizeFactor: _searchAnimation,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search categories and tags...',
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'search',
                              size: 20,
                              color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                            ),
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: CustomIconWidget(
                                    iconName: 'clear',
                                    size: 20,
                                    color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                                  ),
                                )
                              : null,
                        ),
                        onChanged: (value) => setState(() {}),
                      ),
                    ),
                  ),
                ),
              ),

              // Categories Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: Row(
                    children: [
                      Text(
                        'Content Categories',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                            ),
                      ),
                      const Spacer(),
                      if (_categoryStats.values.any((catStat) => catStat.hasNotifications == true))
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: (isDark ? AppTheme.warningDark : AppTheme.warningLight).withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomIconWidget(
                                iconName: 'notifications_active',
                                size: 16,
                                color: isDark ? AppTheme.warningDark : AppTheme.warningLight,
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                'Alerts',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: isDark ? AppTheme.warningDark : AppTheme.warningLight,
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Loading/Error/Empty States
              if (_isLoading)
                SliverToBoxAdapter(
                  child: const Center(child: CircularProgressIndicator()),
                )
              else if (_errorMessage != null)
                SliverToBoxAdapter(
                  child: Center(child: Text(_errorMessage!)),
                )
              else if (_filteredCategories.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyCategoryPlaceholder(
                    categoryName: 'matching',
                    onSaveContent: _onSaveContent,
                  ),
                )
              else
                _isGridView
                    ? SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 2.w,
                          mainAxisSpacing: 1.h,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final entry = _filteredCategories[index];
                            final categoryName = entry.key;
                            final stat = entry.value;
                            return CategoryCardWidget(
                              title: categoryName,
                              itemCount: stat.count,
                              thumbnailUrl: 'assets/categories/${categoryName}.png',
                              categoryColor: stat.categoryColor,
                              recentItems: stat.recentTitles,
                              onTap: () => _onCategoryTap(categoryName),
                              onLongPress: () => _showCategoryOptions(categoryName),
                            );
                          },
                          childCount: _filteredCategories.length,
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final entry = _filteredCategories[index];
                            final categoryName = entry.key;
                            final stat = entry.value;
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                              child: CategoryCardWidget(
                                title: categoryName,
                                itemCount: stat.count,
                                thumbnailUrl: stat.thumbnailUrl ?? '',
                                categoryColor: stat.categoryColor,
                                recentItems: stat.recentTitles,
                                onTap: () => _onCategoryTap(categoryName),
                                onLongPress: () => _showCategoryOptions(categoryName),
                              ),
                            );
                          },
                          childCount: _filteredCategories.length,
                        ),
                      ),

              // Custom Tags Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(4.w, 3.h, 4.w, 1.h),
                  child: Row(
                    children: [
                      Text(
                        'Custom Tags',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight,
                            ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _showCreateTagBottomSheet,
                        icon: CustomIconWidget(
                          iconName: 'add',
                          size: 16,
                          color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                        ),
                        label: Text(
                          'Create Tag',
                          style: TextStyle(
                            color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Custom Tags List
              SliverToBoxAdapter(
                child: _customTags.isEmpty
                    ? Container(
                        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                          ),
                        ),
                        child: Column(
                          children: [
                            CustomIconWidget(
                              iconName: 'label',
                              size: 32,
                              color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'No custom tags yet',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                                  ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              'Create tags to organize your content',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                                  ),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        height: 8.h,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          itemCount: _customTags.length,
                          itemBuilder: (context, index) {
                            final tag = _customTags[index];
                            return CustomTagChipWidget(
                              tagName: tag['name'],
                              itemCount: tag['itemCount'],
                              tagColor: tag['color'],
                              onTap: () => _onTagTap(tag),
                              onDelete: () {
                                setState(() {
                                  _customTags.removeAt(index);
                                });
                              },
                            );
                          },
                        ),
                      ),
              ),

              // Bottom spacing
              SliverToBoxAdapter(
                child: SizedBox(height: 10.h),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
