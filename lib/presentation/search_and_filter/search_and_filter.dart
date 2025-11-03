import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:smartsave/presentation/search_and_filter/widgets/filter_chips_widget.dart';

import '../../core/app_export.dart';
import '../../models/media_content.dart';
import '../../data/mock_data.dart'; // For categories and categoryCounts
import '../home_feed/widgets/filter_chips_widget.dart'; // Reuse home_feed chips widget
import '../home_feed/widgets/content_card_widget.dart'; // <-- ADDED: Import ContentCardWidget
import './widgets/filter_bottom_sheet.dart';
import './widgets/search_bar_widget.dart';
import './widgets/search_results_widget.dart';
import './widgets/sort_options_widget.dart';

import 'package:smartsave/services/api_service.dart';

class SearchAndFilter extends StatefulWidget {
  const SearchAndFilter({Key? key}) : super(key: key);

  @override
  State<SearchAndFilter> createState() => _SearchAndFilterState();
}

class _SearchAndFilterState extends State<SearchAndFilter> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final ApiService _apiService = ApiService();

  List<MediaContent> _results = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  bool _isRecording = false;
  List<String> _recentSearches = [];

  // --- Use user's categories and counts here ---
  final List<String> _userCategories = categories; // Replace with user's categories if needed
  final Map<String, int> _categoryCounts = categoryCounts; // Replace with user's category counts if needed
  List<String> _selectedCategories = [];
  DateTimeRange? _selectedDateRange;
  String? _selectedLocation;
  double? _locationRadius;
  List<String> _selectedTags = [];
  List<String> _activeFilters = [];

  String _selectedSort = 'relevance';

  // --- NEW: Store all unique tags from current search results ---
  List<String> _allTagsFromResults = [];

  // --- ADDED: Infinite scroll support ---
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  bool _hasNextPage = true;
  int _currentPage = 0;

  // --- ADDED: Bottom navigation support ---
  late TabController _tabController;
  int _currentTabIndex = 2; // Default to Search tab

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 2);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _audioRecorder.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // --- ADDED: Infinite scroll handler ---
  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasNextPage && !_isLoading && _searchQuery.isNotEmpty) {
        _fetchMoreResults();
      }
    }
  }

  // --- ADDED: Fetch more results for infinite scroll ---
  Future<void> _fetchMoreResults() async {
    setState(() {
      _isLoadingMore = true;
    });
    try {
      final nextPage = _currentPage + 1;
      final newResults = await _apiService.search(text: _searchQuery, page: nextPage, size: 10);
      if (newResults.isEmpty || newResults.length < 10) {
        _hasNextPage = false;
      }
      setState(() {
        _results.addAll(_applyFiltersAndSort(newResults));
        _currentPage = nextPage;
        _allTagsFromResults = _extractTagsFromResults(_results);
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load more: $e';
      });
    } finally {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _onSearch(String query) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _searchQuery = query;
      _currentPage = 0; // <-- ADDED: Reset page for new search
      _hasNextPage = true; // <-- ADDED: Reset hasNextPage
    });

    try {
      final results = await _apiService.search(text: query, page: 0, size: 10); // <-- ADDED: Use paging
      setState(() {
        _results = _applyFiltersAndSort(results);
        _allTagsFromResults = _extractTagsFromResults(_results);
      });

      if (!_recentSearches.contains(query)) {
        setState(() {
          _recentSearches.insert(0, query);
          if (_recentSearches.length > 10) {
            _recentSearches.removeLast();
          }
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Search failed: $e';
        _results = [];
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- Existing: Extract unique tags from results ---
  List<String> _extractTagsFromResults(List<MediaContent> results) {
    final Set<String> tagsSet = {};
    for (final content in results) {
      if (content.tags != null) {
        tagsSet.addAll(content.tags!);
      }
    }
    return tagsSet.toList();
  }

  List<MediaContent> _applyFiltersAndSort(List<MediaContent> results) {
    List<MediaContent> filteredResults = List.from(results);

    // --- Filter by selected categories ---
    if (_selectedCategories.isNotEmpty) {
      filteredResults = filteredResults.where((content) => _selectedCategories.any((cat) => content.categories?.contains(cat) ?? false)).toList();
    }

    if (_selectedDateRange != null) {
      filteredResults = filteredResults.where((content) {
        final dateAdded = content.createdAt;
        if (dateAdded == null) return false;
        return dateAdded.isAfter(_selectedDateRange!.start) && dateAdded.isBefore(_selectedDateRange!.end.add(Duration(days: 1)));
      }).toList();
    }

    if (_selectedLocation != null) {
      filteredResults = filteredResults.where((content) {
        if (content.city != null) {
          final locationString = content.city;
          return (locationString ?? '').toLowerCase().contains(_selectedLocation!.toLowerCase());
        }
        return false;
      }).toList();
    }

    if (_selectedTags.isNotEmpty) {
      filteredResults = filteredResults.where((content) {
        final contentTags = content.tags ?? [];
        return _selectedTags.any((selectedTag) => contentTags.any((tag) => (tag).toLowerCase().contains(selectedTag.toLowerCase())));
      }).toList();
    }

    switch (_selectedSort) {
      case 'date_saved':
        filteredResults.sort((a, b) {
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
        break;
      case 'location':
        filteredResults.sort((a, b) {
          final aHasLocation = (a.metadata is Map<String, dynamic> && (a.metadata as Map<String, dynamic>)['location'] != null) ? 0 : 1;
          final bHasLocation = (b.metadata is Map<String, dynamic> && (b.metadata as Map<String, dynamic>)['location'] != null) ? 0 : 1;
          return aHasLocation.compareTo(bHasLocation);
        });
        break;
      case 'relevance':
      default:
        break;
    }
    return filteredResults;
  }

  void _updateActiveFilters() {
    List<String> filters = [];

    if (_selectedCategories.isNotEmpty) {
      filters.addAll(_selectedCategories);
    }

    if (_selectedDateRange != null) {
      filters.add('Date: ${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}');
    }

    if (_selectedLocation != null) {
      filters.add('Location: $_selectedLocation');
    }

    if (_selectedTags.isNotEmpty) {
      filters.addAll(_selectedTags);
    }

    setState(() {
      _activeFilters = filters;
      _results = _applyFiltersAndSort(_results);
      _allTagsFromResults = _extractTagsFromResults(_results);
    });
  }

  Future<void> _startVoiceSearch() async {
    if (_isRecording) {
      await _stopVoiceSearch();
      return;
    }

    try {
      if (kIsWeb) {
        setState(() {
          _isRecording = true;
        });

        await Future.delayed(Duration(seconds: 2));

        setState(() {
          _isRecording = false;
          _searchController.text = 'Italian restaurants';
        });
      } else {
        final hasPermission = await Permission.microphone.request().isGranted;
        if (!hasPermission) return;

        if (await _audioRecorder.hasPermission()) {
          setState(() {
            _isRecording = true;
          });

          await _audioRecorder.start(const RecordConfig(), path: 'voice_search.m4a');

          await Future.delayed(Duration(seconds: 5));
          await _stopVoiceSearch();
        }
      }
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _stopVoiceSearch() async {
    try {
      if (!kIsWeb) {
        await _audioRecorder.stop();
      }

      setState(() {
        _isRecording = false;
      });

      final voiceResults = ['travel destinations', 'food recipes', 'weekend events'];
      final randomResult = voiceResults[DateTime.now().millisecond % voiceResults.length];

      setState(() {
        _searchController.text = randomResult;
      });
    } catch (e) {
      setState(() {
        _isRecording = false;
      });
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        selectedCategories: const [],
        selectedDateRange: _selectedDateRange,
        selectedLocation: _selectedLocation,
        locationRadius: _locationRadius,
        selectedTags: _selectedTags,
        onCategoriesChanged: (_) {},
        onDateRangeChanged: (dateRange) {
          setState(() {
            _selectedDateRange = dateRange;
          });
        },
        onLocationChanged: (location, radius) {
          setState(() {
            _selectedLocation = location;
            _locationRadius = radius;
          });
        },
        onTagsChanged: (tags) {
          setState(() {
            _selectedTags = tags;
          });
        },
        onApplyFilters: () {
          Navigator.pop(context);
          _updateActiveFilters();
        },
        onResetFilters: () {
          setState(() {
            _selectedDateRange = null;
            _selectedLocation = null;
            _locationRadius = null;
            _selectedTags.clear();
          });
          Navigator.pop(context);
          _updateActiveFilters();
        },
        allTags: _allTagsFromResults,
      ),
    );
  }

  void _onContentTap(MediaContent content) {
    Navigator.pushNamed(context, AppRoutes.contentDetailView, arguments: content);
  }

  void _onRecentSearchTap(String search) {
    setState(() {
      _searchController.text = search;
    });
    _onSearch(search);
  }

  void _removeFilter(String filter) {
    setState(() {
      _selectedCategories.remove(filter);
      _selectedTags.remove(filter);

      if (filter.startsWith('Date:')) {
        _selectedDateRange = null;
      }

      if (filter.startsWith('Location:')) {
        _selectedLocation = null;
        _locationRadius = null;
      }
    });

    _updateActiveFilters();
  }

  void _clearAllFilters() {
    setState(() {
      _selectedCategories.clear();
      _selectedDateRange = null;
      _selectedLocation = null;
      _locationRadius = null;
      _selectedTags.clear();
    });

    _updateActiveFilters();
  }

  void _onSortChanged(String sortValue) {
    setState(() {
      _selectedSort = sortValue;
      _results = _applyFiltersAndSort(_results);
      _allTagsFromResults = _extractTagsFromResults(_results);
    });
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  void _onCategoryToggle(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
      _updateActiveFilters();
    });
  }

  // --- ADDED: Bottom navigation handler ---
  void _onTabChanged(int index) {
    setState(() => _currentTabIndex = index);
    if (index == 0) {
      Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
    } else if (index == 1) {
      Navigator.pushReplacementNamed(context, AppRoutes.favorites);
    } else if (index == 2) {
      // Already on Search
    } else if (index == 3) {
      Navigator.pushReplacementNamed(context, AppRoutes.profileAndSettings);
    }
  }

  // --- ADDED: Reuse _buildEmptyState, _buildInitialState, _highlightSearchTerms from SearchResultsWidget ---
  final SearchResultsWidget _searchResultsWidgetHelper = SearchResultsWidget(
    results: const [],
    searchQuery: '',
    onContentTap: (MediaContent _) {},
  );

  Widget _buildEmptyState() => _searchResultsWidgetHelper.buildEmptyState();

  Widget _buildInitialState() => _searchResultsWidgetHelper.buildInitialState();

  TextSpan _highlightSearchTerms(String text, String query, TextStyle baseStyle) => _searchResultsWidgetHelper.highlightSearchTerms(text, query, baseStyle);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Search & Filter'),
        leading: IconButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacementNamed(AppRoutes.homeFeed);
            }
          },
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'history',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
            onPressed: () {
              // Show search history
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SearchBarWidget(
            controller: _searchController,
            onChanged: (value) {},
            onVoiceSearch: _startVoiceSearch,
            onFilterTap: _showFilterBottomSheet,
            recentSearches: _recentSearches,
            onRecentSearchTap: _onRecentSearchTap,
            onSearchResults: (results) {
              setState(() {
                _results = _applyFiltersAndSort(results);
                _isLoading = false;
                _errorMessage = null;
                _searchQuery = _searchController.text;
                _allTagsFromResults = _extractTagsFromResults(_results);
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: FilterChipsWidget(
              categories: _userCategories,
              categoryCounts: _categoryCounts,
              selectedCategories: _selectedCategories,
              onCategoryToggle: _onCategoryToggle,
            ),
          ),
          if (_activeFilters.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: ActiveFilterChipsWidget(
                activeFilters: _activeFilters,
                onRemoveFilter: _removeFilter,
                onClearAll: _clearAllFilters,
              ),
            ),
          Expanded(
            // --- CHANGED: Use infinite scroll and ContentCardWidget for results ---
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(_errorMessage!, style: TextStyle(color: Colors.red)),
                      )
                    : _results.isEmpty && _searchQuery.isNotEmpty
                        ? _buildEmptyState() // <-- Reuse
                        : _results.isEmpty
                            ? _buildInitialState() // <-- Reuse
                            : RefreshIndicator(
                                onRefresh: () async => _onSearch(_searchQuery),
                                color: AppTheme.lightTheme.colorScheme.primary,
                                child: ListView.separated(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  itemCount: _results.length + (_isLoadingMore && _hasNextPage ? 1 : 0),
                                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    if (index == _results.length) {
                                      return const Center(child: CircularProgressIndicator());
                                    }
                                    final content = _results[index];
                                    return ContentCardWidget(
                                      content: content,
                                      onTap: () => _onContentTap(content),
                                      onShare: null,
                                      onArchive: null,
                                      onRecategorize: null,
                                      onDelete: null,
                                      onFavoriteChanged: null,
                                    );
                                  },
                                ),
                              ),
          ),
        ],
      ),
      floatingActionButton: _results.isNotEmpty
          ? SortOptionsWidget(
              selectedSort: _selectedSort,
              onSortChanged: _onSortChanged,
            )
          : null,
      // --- ADDED: Bottom navigation bar ---
      bottomNavigationBar: SafeArea(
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
            controller: _tabController,
            onTap: _onTabChanged,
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
      ),
    );
  }
}
