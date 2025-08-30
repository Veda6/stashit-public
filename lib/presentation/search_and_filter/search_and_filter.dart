import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../../core/app_export.dart';
import './widgets/filter_bottom_sheet.dart';
import './widgets/filter_chips_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/search_results_widget.dart';
import './widgets/sort_options_widget.dart';

class SearchAndFilter extends StatefulWidget {
  const SearchAndFilter({Key? key}) : super(key: key);

  @override
  State<SearchAndFilter> createState() => _SearchAndFilterState();
}

class _SearchAndFilterState extends State<SearchAndFilter> {
  final TextEditingController _searchController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();

  // Search state
  String _searchQuery = '';
  bool _isSearching = false;
  bool _isRecording = false;
  List<String> _recentSearches = [
    'Italian restaurants near me',
    'Weekend events',
    'Travel destinations Asia',
    'Cooking recipes vegetarian',
    'Learning resources Flutter'
  ];

  // Filter state
  List<String> _selectedCategories = [];
  DateTimeRange? _selectedDateRange;
  String? _selectedLocation;
  double? _locationRadius;
  List<String> _selectedTags = [];
  List<String> _activeFilters = [];

  // Sort state
  String _selectedSort = 'relevance';

  // Results state
  List<Map<String, dynamic>> _searchResults = [];
  List<Map<String, dynamic>> _allContent = [];

  @override
  void initState() {
    super.initState();
    _initializeMockData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _initializeMockData() {
    _allContent = [
      {
        "id": 1,
        "title": "Best Italian Restaurants in Rome",
        "description":
            "Discover authentic Italian cuisine in the heart of Rome. From traditional trattorias to modern bistros, explore the culinary gems that locals love.",
        "category": "Food",
        "image":
            "https://images.pexels.com/photos/1279330/pexels-photo-1279330.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 2)),
        "dateCreated": DateTime.now().subtract(Duration(days: 5)),
        "location": "Rome, Italy",
        "tags": ["Italian", "Restaurants", "Travel", "Food"],
        "url": "https://example.com/rome-restaurants"
      },
      {
        "id": 2,
        "title": "Weekend Music Festival in Central Park",
        "description":
            "Join us for an amazing weekend of live music featuring local and international artists. Food trucks, art installations, and family-friendly activities.",
        "category": "Events",
        "image":
            "https://images.pexels.com/photos/1105666/pexels-photo-1105666.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(hours: 6)),
        "dateCreated": DateTime.now().add(Duration(days: 3)),
        "location": "New York, NY",
        "tags": ["Music", "Festival", "Weekend", "Family"],
        "url": "https://example.com/music-festival"
      },
      {
        "id": 3,
        "title": "Complete Flutter Development Course",
        "description":
            "Learn Flutter from scratch with this comprehensive course. Build real-world apps, understand state management, and master cross-platform development.",
        "category": "Education",
        "image":
            "https://images.pexels.com/photos/574071/pexels-photo-574071.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 1)),
        "dateCreated": DateTime.now().subtract(Duration(days: 10)),
        "location": null,
        "tags": ["Flutter", "Programming", "Mobile Development", "Learning"],
        "url": "https://example.com/flutter-course"
      },
      {
        "id": 4,
        "title": "Hidden Beaches of Bali",
        "description":
            "Escape the crowds and discover Bali's secret beaches. Crystal clear waters, pristine sand, and breathtaking sunsets await at these hidden gems.",
        "category": "Travel",
        "image":
            "https://images.pexels.com/photos/1450353/pexels-photo-1450353.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 7)),
        "dateCreated": DateTime.now().subtract(Duration(days: 15)),
        "location": "Bali, Indonesia",
        "tags": ["Beach", "Travel", "Bali", "Hidden Gems"],
        "url": "https://example.com/bali-beaches"
      },
      {
        "id": 5,
        "title": "Healthy Meal Prep Ideas for Busy Professionals",
        "description":
            "Save time and eat healthy with these meal prep strategies. Quick recipes, storage tips, and weekly planning guides for busy schedules.",
        "category": "Food",
        "image":
            "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(hours: 12)),
        "dateCreated": DateTime.now().subtract(Duration(days: 3)),
        "location": null,
        "tags": ["Healthy", "Meal Prep", "Recipes", "Professional"],
        "url": "https://example.com/meal-prep"
      },
      {
        "id": 6,
        "title": "Art Gallery Opening Downtown",
        "description":
            "Contemporary art exhibition featuring emerging local artists. Wine reception, artist talks, and exclusive previews of new collections.",
        "category": "Events",
        "image":
            "https://images.pexels.com/photos/1839919/pexels-photo-1839919.jpeg",
        "dateAdded": DateTime.now().subtract(Duration(days: 3)),
        "dateCreated": DateTime.now().add(Duration(days: 1)),
        "location": "San Francisco, CA",
        "tags": ["Art", "Gallery", "Culture", "Local"],
        "url": "https://example.com/art-gallery"
      }
    ];

    _searchResults = List.from(_allContent);
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    setState(() {
      _searchQuery = query;
      _isSearching = query.isNotEmpty;
    });

    if (query.isNotEmpty) {
      _performSearch(query);
    } else {
      _resetSearch();
    }
  }

  void _performSearch(String query) {
    final filteredResults = _allContent.where((content) {
      final titleMatch = (content['title'] as String)
          .toLowerCase()
          .contains(query.toLowerCase());
      final descriptionMatch = (content['description'] as String)
          .toLowerCase()
          .contains(query.toLowerCase());
      final categoryMatch = (content['category'] as String)
          .toLowerCase()
          .contains(query.toLowerCase());
      final tagsMatch = (content['tags'] as List).any(
          (tag) => (tag as String).toLowerCase().contains(query.toLowerCase()));

      return titleMatch || descriptionMatch || categoryMatch || tagsMatch;
    }).toList();

    setState(() {
      _searchResults = _applyFiltersAndSort(filteredResults);
    });

    // Add to recent searches if not already present
    if (!_recentSearches.contains(query)) {
      setState(() {
        _recentSearches.insert(0, query);
        if (_recentSearches.length > 10) {
          _recentSearches.removeLast();
        }
      });
    }
  }

  void _resetSearch() {
    setState(() {
      _searchResults = _applyFiltersAndSort(_allContent);
      _isSearching = false;
    });
  }

  List<Map<String, dynamic>> _applyFiltersAndSort(
      List<Map<String, dynamic>> results) {
    List<Map<String, dynamic>> filteredResults = List.from(results);

    // Apply category filter
    if (_selectedCategories.isNotEmpty) {
      filteredResults = filteredResults
          .where((content) =>
              _selectedCategories.contains(content['category'] as String))
          .toList();
    }

    // Apply date range filter
    if (_selectedDateRange != null) {
      filteredResults = filteredResults.where((content) {
        final dateAdded = content['dateAdded'] as DateTime;
        return dateAdded.isAfter(_selectedDateRange!.start) &&
            dateAdded.isBefore(_selectedDateRange!.end.add(Duration(days: 1)));
      }).toList();
    }

    // Apply location filter
    if (_selectedLocation != null) {
      filteredResults = filteredResults
          .where((content) =>
              content['location'] != null &&
              (content['location'] as String)
                  .toLowerCase()
                  .contains(_selectedLocation!.toLowerCase()))
          .toList();
    }

    // Apply tags filter
    if (_selectedTags.isNotEmpty) {
      filteredResults = filteredResults.where((content) {
        final contentTags = content['tags'] as List;
        return _selectedTags.any((selectedTag) => contentTags.any((tag) =>
            (tag as String).toLowerCase().contains(selectedTag.toLowerCase())));
      }).toList();
    }

    // Apply sorting
    switch (_selectedSort) {
      case 'date_saved':
        filteredResults.sort((a, b) =>
            (b['dateAdded'] as DateTime).compareTo(a['dateAdded'] as DateTime));
        break;
      case 'date_created':
        filteredResults.sort((a, b) => (b['dateCreated'] as DateTime)
            .compareTo(a['dateCreated'] as DateTime));
        break;
      case 'location':
        // Mock location sorting - in real app would use actual distance calculation
        filteredResults.sort((a, b) {
          final aHasLocation = a['location'] != null ? 0 : 1;
          final bHasLocation = b['location'] != null ? 0 : 1;
          return aHasLocation.compareTo(bHasLocation);
        });
        break;
      case 'relevance':
      default:
        // Keep original order for relevance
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
      filters.add(
          'Date: ${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}');
    }

    if (_selectedLocation != null) {
      filters.add('Location: $_selectedLocation');
    }

    if (_selectedTags.isNotEmpty) {
      filters.addAll(_selectedTags);
    }

    setState(() {
      _activeFilters = filters;
      _searchResults =
          _applyFiltersAndSort(_isSearching ? _searchResults : _allContent);
    });
  }

  Future<void> _startVoiceSearch() async {
    if (_isRecording) {
      await _stopVoiceSearch();
      return;
    }

    try {
      if (kIsWeb) {
        // Web implementation - simplified
        setState(() {
          _isRecording = true;
        });

        // Simulate voice search on web
        await Future.delayed(Duration(seconds: 2));

        setState(() {
          _isRecording = false;
          _searchController.text = 'Italian restaurants';
        });
      } else {
        // Mobile implementation
        final hasPermission = await Permission.microphone.request().isGranted;
        if (!hasPermission) return;

        if (await _audioRecorder.hasPermission()) {
          setState(() {
            _isRecording = true;
          });

          await _audioRecorder.start(const RecordConfig(),
              path: 'voice_search.m4a');

          // Auto-stop after 5 seconds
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

      // Mock voice recognition result
      final voiceResults = [
        'travel destinations',
        'food recipes',
        'weekend events'
      ];
      final randomResult =
          voiceResults[DateTime.now().millisecond % voiceResults.length];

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
        selectedCategories: _selectedCategories,
        selectedDateRange: _selectedDateRange,
        selectedLocation: _selectedLocation,
        locationRadius: _locationRadius,
        selectedTags: _selectedTags,
        onCategoriesChanged: (categories) {
          setState(() {
            _selectedCategories = categories;
          });
        },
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
            _selectedCategories.clear();
            _selectedDateRange = null;
            _selectedLocation = null;
            _locationRadius = null;
            _selectedTags.clear();
          });
          Navigator.pop(context);
          _updateActiveFilters();
        },
      ),
    );
  }

  void _onContentTap(Map<String, dynamic> content) {
    Navigator.pushNamed(context, AppRoutes.contentDetailView,
        arguments: content);
  }

  void _onRecentSearchTap(String search) {
    setState(() {
      _searchController.text = search;
    });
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
      _searchResults = _applyFiltersAndSort(_searchResults);
    });
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Search & Filter'),
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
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
            // Handled by listener
            onVoiceSearch: _startVoiceSearch,
            onFilterTap: _showFilterBottomSheet,
            recentSearches: _recentSearches,
            onRecentSearchTap: _onRecentSearchTap,
          ),
          FilterChipsWidget(
            activeFilters: _activeFilters,
            onRemoveFilter: _removeFilter,
            onClearAll: _clearAllFilters,
          ),
          Expanded(
            child: SearchResultsWidget(
              results: _searchResults,
              searchQuery: _searchQuery,
              onContentTap: _onContentTap,
              isLoading: false,
            ),
          ),
        ],
      ),
      floatingActionButton: _searchResults.isNotEmpty
          ? SortOptionsWidget(
              selectedSort: _selectedSort,
              onSortChanged: _onSortChanged,
            )
          : null,
    );
  }
}
