import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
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

class _ContentCategoriesState extends State<ContentCategories>
    with TickerProviderStateMixin {
  bool _isGridView = true;
  String _sortBy = 'recent';
  bool _isSearchVisible = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late AnimationController _searchAnimationController;
  late Animation<double> _searchAnimation;

  // Mock data for categories
  final List<Map<String, dynamic>> _categories = [
    {
      "id": 1,
      "name": "Travel",
      "itemCount": 24,
      "color": const Color(0xFF3B82F6),
      "thumbnail":
          "https://images.unsplash.com/photo-1488646953014-85cb44e25828?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "recentItems": [
        "Paris City Guide",
        "Best Cafes in Tokyo",
        "Mountain Hiking Tips"
      ],
      "hasNotifications": true,
    },
    {
      "id": 2,
      "name": "Food",
      "itemCount": 18,
      "color": const Color(0xFF059669),
      "thumbnail":
          "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "recentItems": [
        "Homemade Pizza Recipe",
        "Best Restaurants NYC",
        "Healthy Meal Prep"
      ],
      "hasNotifications": false,
    },
    {
      "id": 3,
      "name": "Events",
      "itemCount": 12,
      "color": const Color(0xFFD97706),
      "thumbnail":
          "https://images.pixabay.com/photo/2016/11/23/15/48/audience-1853662_1280.jpg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "recentItems": [
        "Tech Conference 2024",
        "Music Festival Tickets",
        "Art Gallery Opening"
      ],
      "hasNotifications": true,
    },
    {
      "id": 4,
      "name": "Education",
      "itemCount": 31,
      "color": const Color(0xFF8B5CF6),
      "thumbnail":
          "https://images.unsplash.com/photo-1481627834876-b7833e8f5570?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
      "recentItems": [
        "Flutter Tutorial",
        "Machine Learning Course",
        "Design Principles"
      ],
      "hasNotifications": false,
    },
    {
      "id": 5,
      "name": "Miscellaneous",
      "itemCount": 7,
      "color": const Color(0xFF64748B),
      "thumbnail":
          "https://images.pexels.com/photos/1181467/pexels-photo-1181467.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "recentItems": ["Funny Memes", "Life Hacks", "Random Articles"],
      "hasNotifications": false,
    },
  ];

  // Mock data for custom tags
  final List<Map<String, dynamic>> _customTags = [
    {
      "id": 1,
      "name": "Work",
      "itemCount": 15,
      "color": const Color(0xFF059669),
    },
    {
      "id": 2,
      "name": "Personal",
      "itemCount": 8,
      "color": const Color(0xFFEC4899),
    },
    {
      "id": 3,
      "name": "Inspiration",
      "itemCount": 22,
      "color": const Color(0xFF8B5CF6),
    },
    {
      "id": 4,
      "name": "Shopping",
      "itemCount": 5,
      "color": const Color(0xFFF97316),
    },
  ];

  @override
  void initState() {
    super.initState();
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
                          color: isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight,
                        )
                      : null,
                  onTap: () {
                    setState(() {
                      _sortBy = option['value'] as String;
                    });
                    Navigator.pop(context);
                  },
                )),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showCategoryOptions(Map<String, dynamic> category) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => CategoryOptionsBottomSheet(
        categoryName: category['name'],
        currentColor: category['color'],
        onRename: () {
          Navigator.pop(context);
          _showRenameDialog(category);
        },
        onChangeColor: () {
          Navigator.pop(context);
          _showColorPicker(category);
        },
        onNotificationSettings: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
        },
        onDelete: () {
          Navigator.pop(context);
          _showDeleteConfirmation(category);
        },
      ),
    );
  }

  void _showRenameDialog(Map<String, dynamic> category) {
    final TextEditingController controller =
        TextEditingController(text: category['name']);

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
              if (controller.text.trim().isNotEmpty) {
                setState(() {
                  category['name'] = controller.text.trim();
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showColorPicker(Map<String, dynamic> category) {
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

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Color'),
        content: Wrap(
          spacing: 3.w,
          runSpacing: 1.h,
          children: colors
              .map((color) => GestureDetector(
                    onTap: () {
                      setState(() {
                        category['color'] = color;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: category['color'] == color
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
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

  void _showDeleteConfirmation(Map<String, dynamic> category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
            'Are you sure you want to delete "${category['name']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _categories.removeWhere((cat) => cat['id'] == category['id']);
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? AppTheme.errorDark
                  : AppTheme.errorLight,
            ),
            child: const Text('Delete'),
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

  void _onCategoryTap(Map<String, dynamic> category) {
    Navigator.pushNamed(context, AppRoutes.contentDetailView);
  }

  void _onTagTap(Map<String, dynamic> tag) {
    Navigator.pushNamed(context, AppRoutes.searchAndFilter);
  }

  void _onSaveContent() {
    Navigator.pushNamed(context, AppRoutes.shareExtensionInterface);
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      // Simulate refreshing category counts
      for (var category in _categories) {
        category['itemCount'] =
            (category['itemCount'] as int) + (DateTime.now().millisecond % 3);
      }
    });
  }

  List<Map<String, dynamic>> get _filteredCategories {
    var filtered = List<Map<String, dynamic>>.from(_categories);

    if (_searchController.text.isNotEmpty) {
      filtered = filtered
          .where((category) => (category['name'] as String)
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    }

    switch (_sortBy) {
      case 'count':
        filtered.sort(
            (a, b) => (b['itemCount'] as int).compareTo(a['itemCount'] as int));
        break;
      case 'name':
        filtered.sort(
            (a, b) => (a['name'] as String).compareTo(b['name'] as String));
        break;
      case 'recent':
      default:
        // Keep original order for recent
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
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
                backgroundColor:
                    isDark ? AppTheme.backgroundDark : AppTheme.backgroundLight,
                elevation: 0,
                title: Text(
                  'Categories',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                      ),
                ),
                actions: [
                  IconButton(
                    onPressed: _toggleView,
                    icon: CustomIconWidget(
                      iconName: _isGridView ? 'view_list' : 'grid_view',
                      size: 24,
                      color: isDark
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
                    ),
                  ),
                  IconButton(
                    onPressed: _showSortOptions,
                    icon: CustomIconWidget(
                      iconName: 'sort',
                      size: 24,
                      color: isDark
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight,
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
                      margin:
                          EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search categories and tags...',
                          prefixIcon: Padding(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'search',
                              size: 20,
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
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
                                    color: isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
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
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.textPrimaryDark
                                      : AppTheme.textPrimaryLight,
                                ),
                      ),
                      const Spacer(),
                      if (_categories
                          .any((cat) => cat['hasNotifications'] == true))
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: (isDark
                                    ? AppTheme.warningDark
                                    : AppTheme.warningLight)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomIconWidget(
                                iconName: 'notifications_active',
                                size: 16,
                                color: isDark
                                    ? AppTheme.warningDark
                                    : AppTheme.warningLight,
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                'Alerts',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: isDark
                                          ? AppTheme.warningDark
                                          : AppTheme.warningLight,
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

              // Categories Grid/List
              _filteredCategories.isEmpty
                  ? SliverToBoxAdapter(
                      child: EmptyCategoryPlaceholder(
                        categoryName: 'matching',
                        onSaveContent: _onSaveContent,
                      ),
                    )
                  : _isGridView
                      ? SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 2.w,
                            mainAxisSpacing: 1.h,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final category = _filteredCategories[index];
                              return CategoryCardWidget(
                                title: category['name'],
                                itemCount: category['itemCount'],
                                thumbnailUrl: category['thumbnail'],
                                categoryColor: category['color'],
                                recentItems: (category['recentItems'] as List)
                                    .cast<String>(),
                                onTap: () => _onCategoryTap(category),
                                onLongPress: () =>
                                    _showCategoryOptions(category),
                              );
                            },
                            childCount: _filteredCategories.length,
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final category = _filteredCategories[index];
                              return Container(
                                margin: EdgeInsets.symmetric(
                                    horizontal: 4.w, vertical: 1.h),
                                child: CategoryCardWidget(
                                  title: category['name'],
                                  itemCount: category['itemCount'],
                                  thumbnailUrl: category['thumbnail'],
                                  categoryColor: category['color'],
                                  recentItems: (category['recentItems'] as List)
                                      .cast<String>(),
                                  onTap: () => _onCategoryTap(category),
                                  onLongPress: () =>
                                      _showCategoryOptions(category),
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
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppTheme.textPrimaryDark
                                      : AppTheme.textPrimaryLight,
                                ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: _showCreateTagBottomSheet,
                        icon: CustomIconWidget(
                          iconName: 'add',
                          size: 16,
                          color: isDark
                              ? AppTheme.primaryDark
                              : AppTheme.primaryLight,
                        ),
                        label: Text(
                          'Create Tag',
                          style: TextStyle(
                            color: isDark
                                ? AppTheme.primaryDark
                                : AppTheme.primaryLight,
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
                        margin: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 2.h),
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.surfaceDark
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.borderDark
                                : AppTheme.borderLight,
                          ),
                        ),
                        child: Column(
                          children: [
                            CustomIconWidget(
                              iconName: 'label',
                              size: 32,
                              color: isDark
                                  ? AppTheme.textSecondaryDark
                                  : AppTheme.textSecondaryLight,
                            ),
                            SizedBox(height: 1.h),
                            Text(
                              'No custom tags yet',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
                                  ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              'Create tags to organize your content',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: isDark
                                        ? AppTheme.textSecondaryDark
                                        : AppTheme.textSecondaryLight,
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
