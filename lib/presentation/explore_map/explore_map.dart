// lib/presentation/explore_map/explore_map.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../../core/app_export.dart';
import '../../models/media_content.dart';
import '../../services/api_service.dart';
import '../../services/map_service.dart';
import '../../widgets/common_header_widget.dart';
import './widgets/map_content_preview_card.dart';
import './widgets/map_category_filter_widget.dart';

class ExploreMap extends StatefulWidget {
  const ExploreMap({Key? key}) : super(key: key);

  @override
  State<ExploreMap> createState() => _ExploreMapState();
}

class _ExploreMapState extends State<ExploreMap> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final MapService _mapService = MapConfig.getService();
  final MapController _mapController = MapController();
  late TabController _tabController;
  late StreamSubscription _intentDataStreamSubscription;

  List<MediaContent> _contentWithLocation = [];
  MediaContent? _selectedContent;
  bool _isLoading = true;
  String? _errorMessage;
  int _currentTabIndex = 3; // Map tab index

  // User's current location
  LatLng _currentLocation = LatLng(37.7749, -122.4194); // Default: San Francisco
  bool _locationLoaded = false;

  // Category filter
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Food', 'Travel', 'Events'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: 3);
    _getCurrentLocation();
    _fetchContentWithLocation();

    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    });
    _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    }, onError: (err) {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mapController.dispose();
    _intentDataStreamSubscription.cancel();
    super.dispose();
  }

  void _handleSharedMedia(List<SharedMediaFile> sharedFiles) {
    if (sharedFiles.isEmpty) return;
    final firstFile = sharedFiles.first;
    final Map<String, String> routeArguments = {};
    if (firstFile.type == SharedMediaType.text || firstFile.type == SharedMediaType.url) {
      if (firstFile.path.isNotEmpty) routeArguments["url"] = firstFile.path;
    } else if (firstFile.type == SharedMediaType.image || firstFile.type == SharedMediaType.video || firstFile.type == SharedMediaType.file) {
      if (firstFile.path.isNotEmpty) routeArguments["filePath"] = firstFile.path;
    }
    if (routeArguments.isNotEmpty) {
      ReceiveSharingIntent.instance.reset();
      Navigator.of(context).pushNamed(AppRoutes.shareExtensionInterface, arguments: routeArguments);
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _locationLoaded = true;
      });

      // Move map to user's location
      _mapController.move(_currentLocation, 13.0);
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _fetchContentWithLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Fetch all content and filter those with valid location
      final allContent = await _apiService.listMediaByCategory('All', page: 0, size: 100);

      final contentWithLocation = allContent.where((content) {
        return content.location != null && content.location!.latitude != 0 && content.location!.longitude != 0;
      }).toList();

      setState(() {
        _contentWithLocation = contentWithLocation;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load content: $e';
        _isLoading = false;
      });
    }
  }

  List<MediaContent> get _filteredContent {
    if (_selectedCategory == 'All') {
      return _contentWithLocation;
    }
    return _contentWithLocation.where((content) {
      return content.categories?.any((cat) => cat.toLowerCase() == _selectedCategory.toLowerCase()) ?? false;
    }).toList();
  }

  void _onMarkerTap(MediaContent content) {
    HapticFeedback.lightImpact();
    setState(() {
      _selectedContent = content;
    });
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _selectedContent = null;
    });
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
      _selectedContent = null;
    });
  }

  void _navigateToContentDetail(MediaContent content) {
    Navigator.pushNamed(context, AppRoutes.contentDetailView, arguments: content);
  }

  void _centerOnUserLocation() {
    if (_locationLoaded) {
      _mapController.move(_currentLocation, 14.0);
    }
  }

  Color _getMarkerColor(MediaContent content) {
    if (content.isFavorite) {
      return Colors.red;
    }
    return AppTheme.lightTheme.colorScheme.primary;
  }

  IconData _getCategoryIcon(MediaContent content) {
    final category = content.categories?.firstOrNull?.toLowerCase() ?? '';
    switch (category) {
      case 'food':
        return Icons.restaurant;
      case 'travel':
        return Icons.flight;
      case 'events':
        return Icons.event;
      case 'education':
        return Icons.school;
      case 'recipes':
        return Icons.restaurant_menu;
      case 'music':
        return Icons.music_note;
      case 'sports':
        return Icons.sports_soccer;
      case 'movies':
        return Icons.movie;
      case 'nature':
        return Icons.park;
      default:
        return Icons.place;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const CommonHeaderWidget(
              title: 'Explore',
              showBackButton: false,
            ),
            Expanded(
              child: Stack(
                children: [
                  // Map
                  _buildMap(),

                  // Category Filter Chips
                  Positioned(
                    top: 8,
                    left: 0,
                    right: 0,
                    child: MapCategoryFilterWidget(
                      categories: _categories,
                      selectedCategory: _selectedCategory,
                      onCategoryChanged: _onCategoryChanged,
                    ),
                  ),

                  // Loading indicator
                  if (_isLoading)
                    const Center(
                      child: CircularProgressIndicator(),
                    ),

                  // Error message
                  if (_errorMessage != null)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                  // Center on user location button
                  Positioned(
                    right: 16,
                    bottom: _selectedContent != null ? 180 : 100,
                    child: FloatingActionButton.small(
                      onPressed: _centerOnUserLocation,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.my_location,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ),

                  // Content preview card
                  if (_selectedContent != null)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: MapContentPreviewCard(
                        content: _selectedContent!,
                        onTap: () => _navigateToContentDetail(_selectedContent!),
                        onClose: () => setState(() => _selectedContent = null),
                        currentLocation: _locationLoaded ? _currentLocation : null,
                        mapService: _mapService,
                      ),
                    ),
                ],
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLocation,
        initialZoom: 12.0,
        onTap: _onMapTap,
      ),
      children: [
        // Tile layer (OpenStreetMap)
        TileLayer(
          urlTemplate: _mapService.getTileLayerUrl(),
          userAgentPackageName: 'com.saveitai.app',
        ),

        // User location marker
        if (_locationLoaded)
          MarkerLayer(
            markers: [
              Marker(
                point: _currentLocation,
                width: 30,
                height: 30,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.blue, width: 2),
                  ),
                  child: Center(
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

        // Content markers
        MarkerLayer(
          markers: _filteredContent.map((content) {
            final isSelected = _selectedContent?.id == content.id;
            return Marker(
              point: LatLng(
                content.location!.latitude,
                content.location!.longitude,
              ),
              width: isSelected ? 50 : 40,
              height: isSelected ? 50 : 40,
              child: GestureDetector(
                onTap: () => _onMarkerTap(content),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: _getMarkerColor(content),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: isSelected ? 3 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: isSelected ? 8 : 4,
                        offset: Offset(0, isSelected ? 4 : 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    _getCategoryIcon(content),
                    color: Colors.white,
                    size: isSelected ? 24 : 20,
                  ),
                ),
              ),
            );
          }).toList(),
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
          controller: _tabController,
          onTap: (index) {
            setState(() => _currentTabIndex = index);
            if (index == 0) {
              Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
            } else if (index == 1) {
              Navigator.pushReplacementNamed(context, AppRoutes.reels);
            } else if (index == 2) {
              Navigator.pushReplacementNamed(context, AppRoutes.favorites);
            } else if (index == 3) {
              // Already on Explore
            } else if (index == 4) {
              Navigator.pushReplacementNamed(context, AppRoutes.aiPlanner);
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
              icon: Icon(
                Icons.play_circle_outline_rounded,
                color: _currentTabIndex == 1 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Reels',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'favorite',
                color: _currentTabIndex == 2 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Favs',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'map',
                color: _currentTabIndex == 3 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Explore',
            ),
            Tab(
              icon: Icon(
                Icons.auto_awesome,
                color: _currentTabIndex == 4 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'AI Plan',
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
}
