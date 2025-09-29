import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:smartsave/presentation/search_and_filter/widgets/filter_bottom_sheet.dart';
import '../../core/app_export.dart';
import '../../models/media_content.dart';
import '../../services/api_service.dart';
import '../home_feed/widgets/content_card_widget.dart';
import '../home_feed/widgets/skeleton_card_widget.dart';
import 'widgets/search_bar_widget.dart';
import 'widgets/filter_chips_widget.dart';

class SearchAndFilterPage extends StatefulWidget {
  const SearchAndFilterPage({Key? key}) : super(key: key);

  @override
  State<SearchAndFilterPage> createState() => _SearchAndFilterPageState();
}

class _SearchAndFilterPageState extends State<SearchAndFilterPage> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<MediaContent> _searchResults = [];
  List<String> _recentSearches = [];
  List<String> _activeFilters = [];
  List<String> _selectedCategories = [];
  List<String> _selectedTags = [];
  DateTimeRange? _selectedDateRange;
  String? _selectedLocation;
  double? _locationRadius;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasNextPage = true;
  int _currentPage = 0;
  String _errorMessage = '';
  String _searchQuery = '';
  int _currentTabIndex = 2; // Search tab

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasNextPage && !_isLoading && _searchQuery.isNotEmpty) {
        _fetchSearchResults(loadMore: true);
      }
    }
  }

  Future<void> _fetchSearchResults({bool loadMore = false}) async {
    if (_isLoading || _isLoadingMore) return;
    if (_searchQuery.trim().isEmpty && _selectedCategories.isEmpty && _selectedTags.isEmpty && _selectedDateRange == null) {
      setState(() {
        _searchResults.clear();
        _hasNextPage = true;
        _currentPage = 0;
      });
      return;
    }

    setState(() {
      if (loadMore) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
        _errorMessage = '';
        if (!loadMore) _searchResults.clear();
        if (!loadMore) _currentPage = 0;
        if (!loadMore) _hasNextPage = true;
      }
    });

    try {
      final int pageToFetch = loadMore ? _currentPage + 1 : 0;
      final results = await _apiService.advancedSearch(
        text: _searchQuery.isNotEmpty ? _searchQuery : null,
        categories: _selectedCategories,
        tags: _selectedTags,
        dateFrom: _selectedDateRange?.start,
        dateTo: _selectedDateRange?.end,
        page: pageToFetch,
        size: 10,
      );
      setState(() {
        if (!loadMore) _searchResults.clear();
        _searchResults.addAll(results);
        _currentPage = pageToFetch;
        _hasNextPage = results.length == 10;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Search failed: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _onRefresh() async {
    await _fetchSearchResults();
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isNotEmpty && !_recentSearches.contains(query)) {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 10) _recentSearches.removeLast();
      }
    });
    _fetchSearchResults();
  }

  void _onFilterChanged({
    List<String>? categories,
    List<String>? tags,
    DateTimeRange? dateRange,
    String? location,
    double? radius,
  }) {
    setState(() {
      if (categories != null) _selectedCategories = categories;
      if (tags != null) _selectedTags = tags;
      if (dateRange != null) _selectedDateRange = dateRange;
      if (location != null) _selectedLocation = location;
      if (radius != null) _locationRadius = radius;
    });
    _fetchSearchResults();
  }

  void _onRemoveFilter(String filter) {
    setState(() {
      _selectedCategories.remove(filter);
      _selectedTags.remove(filter);
      _activeFilters.remove(filter);
    });
    _fetchSearchResults();
  }

  void _onClearAllFilters() {
    setState(() {
      _selectedCategories.clear();
      _selectedTags.clear();
      _selectedDateRange = null;
      _selectedLocation = null;
      _locationRadius = null;
      _activeFilters.clear();
    });
    _fetchSearchResults();
  }

  Widget _buildSearchBar() {
    return SearchBarWidget(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _searchQuery = value);
      },
      onVoiceSearch: () {},
      onFilterTap: () {
        _showFilterBottomSheet();
      },
      recentSearches: _recentSearches,
      onRecentSearchTap: (query) {
        _searchController.text = query;
        _onSearch(query);
      },
      onSearch: _onSearch,
      isLoading: _isLoading,
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FilterBottomSheet(
          selectedCategories: _selectedCategories,
          selectedDateRange: _selectedDateRange,
          selectedLocation: _selectedLocation,
          locationRadius: _locationRadius,
          selectedTags: _selectedTags,
          onCategoriesChanged: (categories) {
            setState(() => _selectedCategories = categories);
          },
          onDateRangeChanged: (range) {
            setState(() => _selectedDateRange = range);
          },
          onLocationChanged: (location, radius) {
            setState(() {
              _selectedLocation = location;
              _locationRadius = radius;
            });
          },
          onTagsChanged: (tags) {
            setState(() => _selectedTags = tags);
          },
          onApplyFilters: () {
            Navigator.pop(context);
            _fetchSearchResults();
          },
          onResetFilters: () {
            setState(() {
              _selectedCategories.clear();
              _selectedTags.clear();
              _selectedDateRange = null;
              _selectedLocation = null;
              _locationRadius = null;
            });
            Navigator.pop(context);
            _fetchSearchResults();
          },
        );
      },
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      ..._selectedCategories,
      ..._selectedTags,
      if (_selectedDateRange != null)
        'Date: ${_selectedDateRange!.start.month}/${_selectedDateRange!.start.day}-${_selectedDateRange!.end.month}/${_selectedDateRange!.end.day}',
      if (_selectedLocation != null) 'Location: $_selectedLocation',
    ];
    if (filters.isEmpty) return const SizedBox.shrink();
    return FilterChipsWidget(
      activeFilters: filters,
      onRemoveFilter: _onRemoveFilter,
      onClearAll: _onClearAllFilters,
    );
  }

  Widget _buildResultsList() {
    if (_isLoading && _searchResults.isEmpty) {
      return ListView.builder(
        itemCount: 3,
        itemBuilder: (context, index) => const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: SkeletonCardWidget(),
        ),
      );
    }
    if (_errorMessage.isNotEmpty && _searchResults.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(iconName: 'error_outline', size: 48, color: Colors.red),
              SizedBox(height: 2.h),
              Text('Search Failed', style: AppTheme.lightTheme.textTheme.titleMedium),
              SizedBox(height: 1.h),
              Text(_errorMessage, style: AppTheme.lightTheme.textTheme.bodySmall, textAlign: TextAlign.center),
              SizedBox(height: 2.h),
              ElevatedButton(
                onPressed: _fetchSearchResults,
                child: const Text('Retry'),
              )
            ],
          ),
        ),
      );
    }
    if (_searchQuery.isEmpty && _selectedCategories.isEmpty && _selectedTags.isEmpty && _selectedDateRange == null) {
      return _buildInitialState();
    }
    if (_searchResults.isEmpty) {
      return _buildEmptyState();
    }
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: ListView.builder(
        controller: _scrollController,
        itemCount: _searchResults.length + (_isLoadingMore && _hasNextPage ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _searchResults.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: SkeletonCardWidget(),
            );
          }
          final content = _searchResults[index];
          return ContentCardWidget(
            content: content,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.contentDetailView, arguments: content);
            },
            onShare: () {},
            onArchive: () {},
            onRecategorize: () {},
            onDelete: () {},
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'search_off',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 64,
            ),
            SizedBox(height: 3.h),
            Text(
              'No results found',
              style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Try adjusting your search terms or filters to find what you\'re looking for.',
              textAlign: TextAlign.center,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 4.h),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _searchController.clear();
                  _searchQuery = '';
                  _onClearAllFilters();
                });
              },
              child: const Text('Clear Search'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'search',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 64,
            ),
            SizedBox(height: 3.h),
            Text(
              'Search your content',
              style: AppTheme.lightTheme.textTheme.headlineSmall,
            ),
            SizedBox(height: 2.h),
            Text(
              'Find saved articles, videos, recipes, and more using keywords, categories, or tags.',
              textAlign: TextAlign.center,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 4.h),
            _buildPopularSearches(),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularSearches() {
    final popularSearches = ['Travel destinations', 'Recipes', 'Events this weekend', 'Learning resources'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Popular searches',
          style: AppTheme.lightTheme.textTheme.titleSmall,
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: popularSearches
              .map((search) => GestureDetector(
                    onTap: () {
                      _searchController.text = search;
                      _onSearch(search);
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        search,
                        style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: AppTheme.getBorderColor(true),
              width: 1,
            ),
          ),
        ),
        child: TabBar(
          controller: TabController(length: 4, vsync: this, initialIndex: _currentTabIndex),
          onTap: (index) {
            if (_currentTabIndex == index && index == 2) {
              _scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
              return;
            }
            setState(() => _currentTabIndex = index);
            if (index == 0) {
              Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
            } else if (index == 1) {
              Navigator.pushReplacementNamed(context, AppRoutes.favorites);
            } else if (index == 2) {
              // Already here
            } else if (index == 3) {
              Navigator.pushReplacementNamed(context, AppRoutes.profileAndSettings);
            }
          },
          tabs: [
            Tab(
              icon: CustomIconWidget(
                iconName: 'home',
                color: _currentTabIndex == 0 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Home',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'favorite',
                color: _currentTabIndex == 1 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Favorites',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'search',
                color: _currentTabIndex == 2 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Search',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'person',
                color: _currentTabIndex == 3 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Profile',
            ),
          ],
          labelColor: AppTheme.lightTheme.colorScheme.primary,
          unselectedLabelColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          indicatorColor: AppTheme.lightTheme.colorScheme.primary,
          labelStyle: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: AppTheme.lightTheme.textTheme.labelSmall,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            _buildFilterChips(),
            Expanded(child: _buildResultsList()),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }
}
