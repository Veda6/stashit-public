// lib/presentation/ai_planner/widgets/plan_detail_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/app_export.dart';
import '../../../models/plan.dart';
import '../../../models/plan_block.dart';
import '../../../models/media_content.dart';
import '../../../services/api_service.dart';

class PlanDetailSheet extends StatefulWidget {
  final Plan plan;
  final VoidCallback? onViewMap;
  final VoidCallback? onSavePlan;
  final Function(MediaContent)? onMediaContentTap;

  const PlanDetailSheet({
    Key? key,
    required this.plan,
    this.onViewMap,
    this.onSavePlan,
    this.onMediaContentTap,
  }) : super(key: key);

  @override
  State<PlanDetailSheet> createState() => _PlanDetailSheetState();
}

class _PlanDetailSheetState extends State<PlanDetailSheet> {
  final ApiService _apiService = ApiService();
  Map<String, MediaContent> _loadedContent = {};
  bool _isLoading = true;
  Set<int> _expandedDays = {};
  List<Map<String, dynamic>> _weatherForecast = [];
  bool _isLoadingWeather = false;
  final MapController _mapController = MapController();
  double _currentZoom = 12.0;
  Set<String> _savedContentIds = {}; // Track inline contents that have been saved
  Set<String> _savingContentIds = {}; // Track contents currently being saved
  Set<String> _expandedHighlights = {}; // Track which cards have expanded highlights
  Set<String> _expandedDescriptions = {}; // Track which cards have expanded descriptions

  @override
  void initState() {
    super.initState();
    _loadMediaContent();
    _loadWeatherForecast();
    _expandedDays.add(0);
  }

  Future<void> _loadMediaContent() async {
    setState(() => _isLoading = true);

    final blocksToLoad = widget.plan.blocks.where((b) => b.mediaContentId != null && b.mediaContent == null).toList();

    for (final block in blocksToLoad) {
      try {
        final content = await _apiService.getMediaContentById(block.mediaContentId!);
        _loadedContent[block.mediaContentId!] = content;
      } catch (e) {
        debugPrint('Failed to load content ${block.mediaContentId}: $e');
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadWeatherForecast() async {
    final location = widget.plan.context?.location;
    if (location == null) return;

    setState(() => _isLoadingWeather = true);

    try {
      // Try to fetch weather from backend
      final response = await _apiService.getWeatherForecast(
        location.latitude ?? 0,
        location.longitude ?? 0,
        5, // Always fetch 5-day forecast
      );
      if (mounted) {
        setState(() {
          _weatherForecast = response;
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      debugPrint('Failed to load weather forecast: $e');
      // Fallback to context weather if available
      if (mounted) {
        setState(() {
          _weatherForecast = _generateWeatherDays();
          _isLoadingWeather = false;
        });
      }
    }
  }

  MediaContent? _getMediaContent(PlanBlock block) {
    if (block.mediaContent != null) return block.mediaContent;
    if (block.mediaContentId != null && _loadedContent.containsKey(block.mediaContentId)) {
      return _loadedContent[block.mediaContentId];
    }
    return null;
  }

  void _navigateToContentDetail(MediaContent content) {
    // Close the bottom sheet first
    Navigator.pop(context);
    // Then navigate to content detail - the onMediaContentTap callback handles this
    widget.onMediaContentTap?.call(content);
  }

  /// Check if a block's content is AI-suggested inline (not from user's saved content)
  bool _isInlineContent(PlanBlock block) {
    // If this block was already saved by the user in this session, it's no longer inline
    if (_savedContentIds.contains(block.id)) {
      return false;
    }
    // If content was loaded from backend by ID, it's saved
    if (block.mediaContentId != null && _loadedContent.containsKey(block.mediaContentId)) {
      return false;
    }
    // If it has inline mediaContent but no mediaContentId, it's AI-suggested
    if (block.mediaContent != null && block.mediaContentId == null) {
      return true;
    }
    // If it has a mediaContentId but wasn't loaded (backend couldn't find it), treat inline mediaContent as AI-suggested
    if (block.mediaContent != null && block.mediaContentId != null && !_loadedContent.containsKey(block.mediaContentId)) {
      return true;
    }
    return false;
  }

  /// Save an AI-suggested inline MediaContent to the user's library
  Future<void> _saveInlineContent(MediaContent content, PlanBlock block) async {
    final contentKey = block.id;
    if (_savedContentIds.contains(contentKey) || _savingContentIds.contains(contentKey)) return;

    setState(() => _savingContentIds.add(contentKey));

    try {
      final saved = await _apiService.saveMediaContentDirect(content);
      if (mounted) {
        setState(() {
          _savedContentIds.add(contentKey);
          _savingContentIds.remove(contentKey);
          _loadedContent[saved.id] = saved;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved "${content.title ?? 'Content'}" to your library'),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Failed to save content: $e');
      if (mounted) {
        setState(() => _savingContentIds.remove(contentKey));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save content'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.95,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Color(0xFFF9FAFB),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              _buildHandleBar(),
              Expanded(
                child: _isLoading
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: AppTheme.primaryLight),
                            SizedBox(height: 16),
                            Text('Loading your plan...', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                          ],
                        ),
                      )
                    : CustomScrollView(
                        controller: scrollController,
                        slivers: [
                          // Hero Header with Plan Title & Budget
                          SliverToBoxAdapter(child: _buildHeroHeader()),
                          // Route Map with all pins (larger, numbered)
                          SliverToBoxAdapter(child: _buildRouteMap()),
                          // Weather Strip (integrated with backend)
                          SliverToBoxAdapter(child: _buildWeatherStrip()),
                          // Day Sections (no Day 1 tag for single day)
                          SliverToBoxAdapter(child: _buildDayAccordions()),
                          SliverToBoxAdapter(child: SizedBox(height: 100)),
                        ],
                      ),
              ),
              _buildBottomActions(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHandleBar() {
    return Container(
      margin: EdgeInsets.only(top: 12, bottom: 8),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeroHeader() {
    final coverImage = _getCoverImage();
    final title = widget.plan.title;
    final dates = _formatDateRange();
    final location = widget.plan.context?.location?.name;
    final budget = widget.plan.context?.budget;
    final planType = widget.plan.planType.toLowerCase();

    // Check if this plan type has map/location context
    final hasLocationContext = planType != 'recipe' && planType != 'workout';

    // Count only blocks that have actual location data
    final locationStopCount = widget.plan.activityBlocks.where((b) {
      final content = _getMediaContent(b);
      return content?.location != null;
    }).length;

    return Container(
      height: 240,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Cover Image
          coverImage != null
              ? CachedNetworkImage(
                  imageUrl: coverImage,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: AppTheme.primaryLight.withValues(alpha: 0.3)),
                  errorWidget: (_, __, ___) => Container(
                    color: AppTheme.primaryLight.withValues(alpha: 0.3),
                    child: Icon(Icons.landscape, size: 60, color: Colors.white54),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.primaryLight, AppTheme.primaryLight.withValues(alpha: 0.7)],
                    ),
                  ),
                  child: Icon(Icons.landscape, size: 60, color: Colors.white54),
                ),
          // Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
              ),
            ),
          ),
          // Close button
          Positioned(
            top: 16,
            right: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white, size: 22),
              ),
            ),
          ),
          // Content
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges row - Plan Type + Budget
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _formatPlanType(widget.plan.planType),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (budget != null) ...[
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Color(0xFF10B981).withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.account_balance_wallet_outlined, size: 14, color: Colors.white),
                              SizedBox(width: 4),
                              Text(
                                budget.formatted,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 10),
                  // Plan Title
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 10),
                  // Meta info - only show relevant chips
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _buildHeaderChip(Icons.calendar_today_outlined, dates),
                      if (hasLocationContext && locationStopCount > 0) _buildHeaderChip(Icons.place_outlined, '$locationStopCount stops'),
                      if (location != null && hasLocationContext) _buildHeaderChip(Icons.location_on_outlined, location),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.9)),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildRouteMap() {
    final locations = <Map<String, dynamic>>[];

    // Add user's starting location as pin #1 if available from plan context
    final planLocation = widget.plan.context?.location;
    if (planLocation != null && planLocation.latitude != null && planLocation.longitude != null) {
      locations.add({
        'lat': planLocation.latitude!,
        'lng': planLocation.longitude!,
        'index': 0, // 0 = start marker
        'title': planLocation.name ?? 'Start',
        'isStart': true,
      });
    }

    int index = 1;
    for (final block in widget.plan.activityBlocks) {
      final content = _getMediaContent(block);
      if (content?.location != null) {
        locations.add({
          'lat': content!.location!.latitude,
          'lng': content.location!.longitude,
          'index': index,
          'title': content.title ?? 'Stop $index',
          'isStart': false,
        });
        index++;
      }
    }

    if (locations.isEmpty) return SizedBox.shrink();

    // Build Google Maps Directions URL with waypoints
    final fullMapUrl = _buildGoogleMapsUrl(locations);

    // Calculate center and zoom for the map
    final lats = locations.map((l) => l['lat'] as double).toList();
    final lngs = locations.map((l) => l['lng'] as double).toList();
    final minLat = lats.reduce((a, b) => a < b ? a : b);
    final maxLat = lats.reduce((a, b) => a > b ? a : b);
    final minLng = lngs.reduce((a, b) => a < b ? a : b);
    final maxLng = lngs.reduce((a, b) => a > b ? a : b);
    final centerLat = (minLat + maxLat) / 2;
    final centerLng = (minLng + maxLng) / 2;

    // Calculate initial zoom based on bounds
    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;
    if (maxDiff > 0.5) {
      _currentZoom = 10;
    } else if (maxDiff > 0.2) {
      _currentZoom = 11;
    } else if (maxDiff > 0.1) {
      _currentZoom = 12;
    } else if (maxDiff > 0.05) {
      _currentZoom = 13;
    } else {
      _currentZoom = 14;
    }

    return Container(
      margin: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Route Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[900],
                ),
              ),
              TextButton.icon(
                onPressed: () => _openFullMap(fullMapUrl),
                icon: Icon(Icons.open_in_new, size: 16),
                label: Text('Full Map'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryLight,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          // Map container with flutter_map
          Container(
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey[200]!),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: Offset(0, 4)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  // Interactive Flutter Map
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: LatLng(centerLat, centerLng),
                      initialZoom: _currentZoom,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      // OpenStreetMap tiles
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.saveitai.app',
                      ),
                      // Route polyline connecting all stops
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: locations.map((l) => LatLng(l['lat'] as double, l['lng'] as double)).toList(),
                            color: AppTheme.primaryLight,
                            strokeWidth: 3.0,
                          ),
                        ],
                      ),
                      // Numbered markers for each stop
                      MarkerLayer(
                        markers: locations.map((loc) {
                          final idx = loc['index'] as int;
                          final isStart = loc['isStart'] == true;
                          return Marker(
                            point: LatLng(loc['lat'] as double, loc['lng'] as double),
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isStart ? Color(0xFF22C55E) : AppTheme.primaryLight,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: isStart
                                    ? Icon(Icons.person_pin_circle, size: 16, color: Colors.white)
                                    : Text(
                                        '$idx',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  // Zoom controls
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Column(
                      children: [
                        _buildZoomButton(Icons.add, () {
                          final newZoom = (_currentZoom + 1).clamp(3.0, 18.0);
                          _mapController.move(_mapController.camera.center, newZoom);
                          setState(() => _currentZoom = newZoom);
                        }),
                        SizedBox(height: 4),
                        _buildZoomButton(Icons.remove, () {
                          final newZoom = (_currentZoom - 1).clamp(3.0, 18.0);
                          _mapController.move(_mapController.camera.center, newZoom);
                          setState(() => _currentZoom = newZoom);
                        }),
                      ],
                    ),
                  ),
                  // Info badges
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            '${locations.length} stops',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            '${widget.plan.numberOfDays} day${widget.plan.numberOfDays > 1 ? 's' : ''}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Open route button
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => _openFullMap(fullMapUrl),
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: AppTheme.primaryLight.withValues(alpha: 0.3), blurRadius: 8)],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.directions, size: 16, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              'Open Route',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Icon(icon, size: 18, color: Colors.grey[700]),
      ),
    );
  }

  String _buildGoogleMapsUrl(List<Map<String, dynamic>> locations) {
    if (locations.isEmpty) return '';

    // Build Google Maps URL with directions
    final origin = '${locations.first['lat']},${locations.first['lng']}';
    final destination = '${locations.last['lat']},${locations.last['lng']}';

    String waypoints = '';
    if (locations.length > 2) {
      final middle = locations.sublist(1, locations.length - 1);
      waypoints = '&waypoints=${middle.map((l) => '${l['lat']},${l['lng']}').join('%7C')}';
    }

    return 'https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$destination$waypoints&travelmode=driving';
  }

  Widget _buildWeatherStrip() {
    if (_weatherForecast.isEmpty && !_isLoadingWeather) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEFF6FF), Color(0xFFEEF2FF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weather Forecast',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[800]),
                ),
                Text(
                  widget.plan.context?.location?.name ?? '',
                  style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          _isLoadingWeather
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryLight),
                  ),
                )
              : Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _weatherForecast.asMap().entries.map((entry) {
                      final day = entry.value;
                      // Determine if this weather day falls within the plan dates
                      final isPlanDay = _isWeatherDayInPlan(day);
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2),
                          child: _buildWeatherDay(day, isPlanDay),
                        ),
                      );
                    }).toList(),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildWeatherDay(Map<String, dynamic> day, bool isPlanDay) {
    // Get date from the day data
    final dayName = day['dayName'] ?? day['day'] ?? '';
    final dateStr = day['date'] ?? '';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      decoration: BoxDecoration(
        color: isPlanDay ? Colors.white : Colors.white.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: isPlanDay ? Border.all(color: Color(0xFFDBEAFE), width: 2) : null,
        boxShadow: isPlanDay ? [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: Offset(0, 2))] : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Day name (SAT, SUN, etc)
          Text(
            dayName,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isPlanDay ? Color(0xFF2563EB) : Colors.grey[400],
            ),
          ),
          // Date (19th, 20th)
          Text(
            dateStr,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isPlanDay ? Color(0xFF2563EB) : Colors.grey[500],
            ),
          ),
          SizedBox(height: 4),
          Icon(
            _getWeatherIcon(day['condition']),
            size: 24,
            color: isPlanDay ? Color(0xFF3B82F6) : Colors.grey[300],
          ),
          SizedBox(height: 4),
          Text(
            '${day['high'] ?? '--'}°',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isPlanDay ? Colors.grey[900] : Colors.grey[500]),
          ),
          Text(
            '${day['low'] ?? '--'}°',
            style: TextStyle(fontSize: 11, color: isPlanDay ? Colors.grey[400] : Colors.grey[300]),
          ),
        ],
      ),
    );
  }

  /// Check if a weather day falls within the plan's date range
  bool _isWeatherDayInPlan(Map<String, dynamic> day) {
    try {
      // Try to get the full date from weather data
      final fullDate = day['fullDate']?.toString() ?? day['dateISO']?.toString();
      if (fullDate != null) {
        final weatherDate = DateTime.tryParse(fullDate);
        if (weatherDate != null) {
          return _dateIsInPlanRange(weatherDate);
        }
      }

      // Fall back: match by dayName + date number against plan dates
      final dateStr = day['date']?.toString() ?? '';
      final dayNum = int.tryParse(dateStr.replaceAll(RegExp(r'[^0-9]'), ''));
      if (dayNum == null) return false;

      // Get plan date range
      final startDate = widget.plan.startDate != null ? DateTime.tryParse(widget.plan.startDate!) : null;
      final endDate = widget.plan.endDate != null ? DateTime.tryParse(widget.plan.endDate!) : startDate;
      if (startDate == null) return false;

      final actualEnd = endDate ?? startDate;
      // Check if any day in the plan range matches this day number
      for (var d = startDate; !d.isAfter(actualEnd); d = d.add(Duration(days: 1))) {
        if (d.day == dayNum) return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  bool _dateIsInPlanRange(DateTime date) {
    final startDate = widget.plan.startDate != null ? DateTime.tryParse(widget.plan.startDate!) : null;
    final endDate = widget.plan.endDate != null ? DateTime.tryParse(widget.plan.endDate!) : startDate;
    if (startDate == null) return false;

    final actualEnd = endDate ?? startDate;
    final dateOnly = DateTime(date.year, date.month, date.day);
    final startOnly = DateTime(startDate.year, startDate.month, startDate.day);
    final endOnly = DateTime(actualEnd.year, actualEnd.month, actualEnd.day);
    return !dateOnly.isBefore(startOnly) && !dateOnly.isAfter(endOnly);
  }

  Widget _buildDayAccordions() {
    final uniqueDates = widget.plan.uniqueDates;
    final isSingleDay = uniqueDates.length <= 1;

    if (uniqueDates.isEmpty) {
      // No dates - show all blocks without day header
      return Padding(
        padding: EdgeInsets.all(16),
        child: _buildActivitiesTimeline(widget.plan.blocks),
      );
    }

    // Single day - show without accordion, no "Day 1" tag
    if (isSingleDay) {
      final blocks = widget.plan.getBlocksForDate(uniqueDates.first);
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: _buildActivitiesTimeline(blocks),
        ),
      );
    }

    // Multi-day - show with accordions
    return Column(
      children: uniqueDates.asMap().entries.map((entry) {
        final dayIndex = entry.key;
        final date = entry.value;
        final blocks = widget.plan.getBlocksForDate(date);
        final isExpanded = _expandedDays.contains(dayIndex);

        return _buildDayAccordion(dayIndex, date, blocks, isExpanded);
      }).toList(),
    );
  }

  Widget _buildDayAccordion(int dayIndex, String dateString, List<PlanBlock> blocks, bool isExpanded) {
    String formattedDate = dateString;
    String dayName = 'Day ${dayIndex + 1}';
    try {
      final date = DateTime.parse(dateString);
      formattedDate = DateFormat('MMMM d, EEEE').format(date);
    } catch (e) {
      // Use raw string
    }

    final activityCount = blocks.where((b) => b.blockType == PlanBlockType.activity).length;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          // Accordion Header
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                if (isExpanded) {
                  _expandedDays.remove(dayIndex);
                } else {
                  _expandedDays.add(dayIndex);
                }
              });
            },
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(12),
              bottom: isExpanded ? Radius.zero : Radius.circular(12),
            ),
            child: Container(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      dayName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formattedDate,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[900],
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '$activityCount activities',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey[400],
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: SizedBox.shrink(),
            secondChild: Container(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: _buildActivitiesTimeline(blocks),
            ),
            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesTimeline(List<PlanBlock> blocks) {
    final sortedBlocks = List<PlanBlock>.from(blocks)..sort((a, b) => a.sequence.compareTo(b.sequence));

    return Column(
      children: sortedBlocks.asMap().entries.map((entry) {
        final index = entry.key;
        final block = entry.value;
        final isLast = index == sortedBlocks.length - 1;

        return _buildTimelineItem(block, isLast);
      }).toList(),
    );
  }

  Widget _buildTimelineItem(PlanBlock block, bool isLast) {
    switch (block.blockType) {
      case PlanBlockType.activity:
        return _buildActivityCard(block, isLast);
      case PlanBlockType.instruction:
        return _buildInstructionItem(block, isLast);
      case PlanBlockType.transition:
        return _buildTravelSegment(block);
      case PlanBlockType.note:
        return _buildNoteItem(block, isLast);
    }
  }

  Widget _buildActivityCard(PlanBlock block, bool isLast) {
    final content = _getMediaContent(block);

    final category =
        content?.categories?.firstOrNull?.toLowerCase() ?? block.planProperties['category']?.toString().toLowerCase() ?? widget.plan.planType.toLowerCase();
    final iconColor = _getCategoryColor(category);
    final icon = _getCategoryIcon(category);
    final time = block.timeSlot?.startTime ?? '';

    // Check if this is a recipe
    final isRecipe = category == 'recipe' || category == 'recipes';

    // For recipes, show a simplified card with hint to view details
    if (isRecipe && content != null) {
      return _buildRecipeCard(block, content, isLast, iconColor, icon, time);
    }

    final title = content?.title ?? block.planProperties['title']?.toString() ?? block.instruction ?? 'Activity';

    // Location: prefer address from metadata > city > planProperties > skip coordinates
    final metadataMap = content?.metadata is Map ? content?.metadata as Map : null;
    final address = metadataMap?['address']?.toString();
    final location = address ?? content?.city ?? block.planProperties['location']?.toString() ?? '';

    final description = content?.description ?? block.planProperties['description']?.toString();

    final imageUrl = content?.imageUrl ?? block.planProperties['imageUrl']?.toString();

    final phone = metadataMap?['phone']?.toString();
    final mapUrl = content?.mapUrl ??
        (content?.location != null ? 'https://www.google.com/maps/search/?api=1&query=${content!.location!.latitude},${content.location!.longitude}' : null);

    // Extract rating and highlights from metadata
    final rating = metadataMap?['rating'];
    final double? ratingValue = rating is num ? rating.toDouble() : (rating is String ? double.tryParse(rating) : null);
    final highlights = metadataMap?['highlights'] is List ? List<String>.from(metadataMap!['highlights']) : <String>[];

    // Check if this is AI-suggested inline content (not saved by user)
    final isInline = _isInlineContent(block);
    final isSaved = _savedContentIds.contains(block.id);
    final isSaving = _savingContentIds.contains(block.id);

    return Container(
      margin: EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column with icon
          SizedBox(
            width: 52,
            child: Column(
              children: [
                // Icon circle
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: iconColor.withValues(alpha: 0.3), blurRadius: 8, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                // Timeline line
                if (!isLast)
                  Container(
                    width: 2,
                    height: 50,
                    color: Colors.grey[200],
                  ),
              ],
            ),
          ),
          SizedBox(width: 12),
          // Card content
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[100]!),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image header
                  if (imageUrl != null && imageUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
                      child: Stack(
                        children: [
                          CachedNetworkImage(
                            imageUrl: imageUrl,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              height: 140,
                              color: iconColor.withValues(alpha: 0.1),
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: iconColor)),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              height: 140,
                              color: iconColor.withValues(alpha: 0.1),
                              child: Icon(icon, size: 48, color: iconColor.withValues(alpha: 0.5)),
                            ),
                          ),
                          // Gradient overlay
                          Container(
                            height: 140,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black.withValues(alpha: 0.4)],
                              ),
                            ),
                          ),
                          // Time badge - top left
                          if (time.isNotEmpty)
                            Positioned(
                              top: 10,
                              left: 10,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.schedule, size: 14, color: Colors.grey[700]),
                                    SizedBox(width: 4),
                                    Text(
                                      time,
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // Rating badge - bottom left of image
                          if (ratingValue != null && ratingValue > 0)
                            Positioned(
                              bottom: 10,
                              left: 10,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star, size: 14, color: Color(0xFFFBBF24)),
                                    SizedBox(width: 3),
                                    Text(
                                      ratingValue.toStringAsFixed(1),
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey[800]),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // Top right buttons row
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Plus/Save button for AI-suggested inline content
                                if (isInline && content != null && !isSaved)
                                  Padding(
                                    padding: EdgeInsets.only(right: 8),
                                    child: GestureDetector(
                                      onTap: isSaving ? null : () => _saveInlineContent(content, block),
                                      child: Container(
                                        padding: EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.95),
                                          shape: BoxShape.circle,
                                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                        ),
                                        child: isSaving
                                            ? SizedBox(
                                                width: 18,
                                                height: 18,
                                                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10B981)),
                                              )
                                            : Icon(Icons.add, size: 18, color: Color(0xFF10B981)),
                                      ),
                                    ),
                                  ),
                                // Saved checkmark for already saved inline content
                                if (isInline && isSaved)
                                  Padding(
                                    padding: EdgeInsets.only(right: 8),
                                    child: Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Color(0xFF10B981),
                                        shape: BoxShape.circle,
                                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                      ),
                                      child: Icon(Icons.check, size: 18, color: Colors.white),
                                    ),
                                  ),
                                // View button (eye icon)
                                if (content != null)
                                  GestureDetector(
                                    onTap: () => _navigateToContentDetail(content),
                                    child: Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.95),
                                        shape: BoxShape.circle,
                                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                                      ),
                                      child: Icon(Icons.visibility_outlined, size: 18, color: AppTheme.primaryLight),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Time + rating row for no-image cards
                        if ((imageUrl == null || imageUrl.isEmpty))
                          Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                if (time.isNotEmpty) ...[
                                  Icon(Icons.schedule, size: 16, color: Colors.grey[500]),
                                  SizedBox(width: 6),
                                  Text(time, style: TextStyle(fontSize: 14, color: Colors.grey[500], fontWeight: FontWeight.w500)),
                                ],
                                if (time.isNotEmpty && ratingValue != null && ratingValue > 0) SizedBox(width: 12),
                                if (ratingValue != null && ratingValue > 0) ...[
                                  Icon(Icons.star, size: 14, color: Color(0xFFFBBF24)),
                                  SizedBox(width: 3),
                                  Text(
                                    ratingValue.toStringAsFixed(1),
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[900],
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // Action buttons when no image
                            if ((imageUrl == null || imageUrl.isEmpty)) ...[
                              // Plus/Save button for inline content
                              if (isInline && content != null && !isSaved)
                                Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: GestureDetector(
                                    onTap: isSaving ? null : () => _saveInlineContent(content, block),
                                    child: Container(
                                      padding: EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: Color(0xFF10B981).withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: isSaving
                                          ? SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10B981)),
                                            )
                                          : Icon(Icons.add, size: 18, color: Color(0xFF10B981)),
                                    ),
                                  ),
                                ),
                              if (isInline && isSaved)
                                Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Container(
                                    padding: EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.check, size: 18, color: Colors.white),
                                  ),
                                ),
                              // View button
                              if (content != null)
                                Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: GestureDetector(
                                    onTap: () => _navigateToContentDetail(content),
                                    child: Container(
                                      padding: EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryLight.withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(Icons.visibility_outlined, size: 18, color: AppTheme.primaryLight),
                                    ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                        if (location.isNotEmpty) ...[
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  location,
                                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (description != null && description.isNotEmpty) ...[
                          SizedBox(height: 10),
                          _buildExpandableDescription(description, block.id, iconColor),
                        ],
                        // Expandable highlights chip
                        if (highlights.isNotEmpty) ...[
                          SizedBox(height: 8),
                          _buildExpandableHighlights(highlights, block.id, iconColor),
                        ],
                        if (mapUrl != null || phone != null) ...[
                          SizedBox(height: 14),
                          Container(
                            padding: EdgeInsets.only(top: 12),
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: Colors.grey[100]!)),
                            ),
                            child: Row(
                              children: [
                                if (mapUrl != null)
                                  Expanded(
                                    child: _buildActionButton(
                                      icon: Icons.directions_outlined,
                                      label: 'Directions',
                                      color: Color(0xFF3B82F6),
                                      bgColor: Color(0xFFEFF6FF),
                                      onTap: () => _openUrl(mapUrl),
                                    ),
                                  ),
                                if (mapUrl != null && phone != null) SizedBox(width: 8),
                                if (phone != null)
                                  Expanded(
                                    child: _buildActionButton(
                                      icon: Icons.phone_outlined,
                                      label: 'Call',
                                      color: Colors.grey[700]!,
                                      bgColor: Colors.grey[50]!,
                                      onTap: () => _openUrl('tel:$phone'),
                                    ),
                                  ),
                              ],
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
        ],
      ),
    );
  }

  /// Issue 7: Expandable description with show more/less
  Widget _buildExpandableDescription(String description, String blockId, Color iconColor) {
    final isExpanded = _expandedDescriptions.contains(blockId);
    final needsExpansion = description.length > 120; // roughly 3 lines

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          description,
          style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5),
          maxLines: isExpanded ? null : 3,
          overflow: isExpanded ? null : TextOverflow.ellipsis,
        ),
        if (needsExpansion)
          GestureDetector(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedDescriptions.remove(blockId);
                } else {
                  _expandedDescriptions.add(blockId);
                }
              });
            },
            child: Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                isExpanded ? 'Show less' : 'Show more',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: iconColor,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Issue 6: Expandable ✨ Highlights chip
  Widget _buildExpandableHighlights(List<String> highlights, String blockId, Color iconColor) {
    final isExpanded = _expandedHighlights.contains(blockId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              if (isExpanded) {
                _expandedHighlights.remove(blockId);
              } else {
                _expandedHighlights.add(blockId);
              }
            });
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: iconColor.withValues(alpha: 0.15)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('✨', style: TextStyle(fontSize: 12)),
                SizedBox(width: 4),
                Text(
                  '${highlights.length} highlight${highlights.length > 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: iconColor),
                ),
                SizedBox(width: 4),
                Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: 16,
                  color: iconColor,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: highlights
                .map((h) => Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: iconColor.withValues(alpha: 0.12)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline, size: 12, color: iconColor),
                          SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              h,
                              style: TextStyle(fontSize: 12, color: iconColor, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildRecipeCard(PlanBlock block, MediaContent content, bool isLast, Color iconColor, IconData icon, String time) {
    final title = content.title ?? block.planProperties['title']?.toString() ?? 'Recipe';
    final imageUrl = content.imageUrl ?? block.planProperties['imageUrl']?.toString();

    return Container(
      margin: EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column with icon
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: iconColor.withValues(alpha: 0.3), blurRadius: 8, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 50,
                    color: Colors.grey[200],
                  ),
              ],
            ),
          ),
          SizedBox(width: 12),
          // Card content
          Expanded(
            child: GestureDetector(
              onTap: () => _navigateToContentDetail(content),
              child: Container(
                margin: EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[100]!),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image header
                    if (imageUrl != null && imageUrl.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
                        child: Stack(
                          children: [
                            CachedNetworkImage(
                              imageUrl: imageUrl,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                height: 120,
                                color: iconColor.withValues(alpha: 0.1),
                                child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: iconColor)),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                height: 120,
                                color: iconColor.withValues(alpha: 0.1),
                                child: Icon(icon, size: 48, color: iconColor.withValues(alpha: 0.5)),
                              ),
                            ),
                            // Gradient overlay
                            Container(
                              height: 120,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.4)],
                                ),
                              ),
                            ),
                            // Time badge
                            if (time.isNotEmpty)
                              Positioned(
                                top: 10,
                                left: 10,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.95),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.schedule, size: 14, color: Colors.grey[700]),
                                      SizedBox(width: 4),
                                      Text(
                                        time,
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey[700]),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            // Recipe badge
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: iconColor,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.restaurant_menu, size: 14, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'Recipe',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[900],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 12),
                          // Hint to view details
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: iconColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: iconColor.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, size: 20, color: iconColor),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Tap to view full recipe with ingredients & instructions',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: iconColor.withValues(alpha: 0.9),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios, size: 14, color: iconColor),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTravelSegment(PlanBlock block) {
    final mode = block.getPlanProperty<String>('travelMode', 'car');
    final duration = block.getPlanProperty<String>('travelTime', '');
    final distance = block.planProperties['distanceKm'] is num ? (block.planProperties['distanceKm'] as num).toDouble() : null;
    final tip = block.instruction;

    final modeConfig = _getTravelModeConfig(mode);

    return Container(
      margin: EdgeInsets.only(top: 8, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Container(width: 2, height: 16, color: Colors.grey[200]),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
                Container(width: 2, height: 16, color: Colors.grey[200]),
              ],
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: modeConfig['bgColor'],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(modeConfig['icon'], size: 18, color: modeConfig['color']),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (duration.isNotEmpty)
                              Text(
                                duration,
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey[900]),
                              ),
                            if (distance != null)
                              Text(
                                '• ${distance.toStringAsFixed(0)} km',
                                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                              ),
                            Text(
                              '• ${modeConfig['label']}',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: modeConfig['color']),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (tip != null && tip.isNotEmpty) ...[
                    SizedBox(height: 10),
                    Container(
                      padding: EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: Colors.grey[200]!)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, size: 16, color: Color(0xFFF59E0B)),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tip,
                              style: TextStyle(fontSize: 13, color: Colors.grey[600], height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(PlanBlock block, bool isLast) {
    final time = block.timeSlot?.startTime ?? '';

    return Container(
      margin: EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: block.icon != null ? Text(block.icon!, style: TextStyle(fontSize: 16)) : Icon(Icons.info_outline, size: 18, color: Colors.grey[600]),
                  ),
                ),
                if (!isLast) Container(width: 2, height: 28, color: Colors.grey[200]),
              ],
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: 8),
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[100]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (time.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text(time, style: TextStyle(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w500)),
                    ),
                  Text(
                    block.instruction ?? '',
                    style: TextStyle(fontSize: 15, color: Colors.grey[800]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteItem(PlanBlock block, bool isLast) {
    return Container(
      margin: EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lightbulb_outline, size: 18, color: Color(0xFFF59E0B)),
                ),
                if (!isLast) Container(width: 2, height: 28, color: Colors.grey[200]),
              ],
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: 8),
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0xFFFED7AA)),
              ),
              child: Text(
                block.instruction ?? '',
                style: TextStyle(fontSize: 14, color: Color(0xFF92400E), height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  final locations = <Map<String, dynamic>>[];
                  int index = 1;
                  for (final block in widget.plan.activityBlocks) {
                    final content = _getMediaContent(block);
                    if (content?.location != null) {
                      locations.add({
                        'lat': content!.location!.latitude,
                        'lng': content.location!.longitude,
                        'index': index++,
                      });
                    }
                  }
                  if (locations.isNotEmpty) {
                    _openFullMap(_buildGoogleMapsUrl(locations));
                  } else {
                    widget.onViewMap?.call();
                  }
                },
                icon: Icon(Icons.map_outlined, size: 20),
                label: Text('View Map', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  side: BorderSide(color: AppTheme.primaryLight, width: 1.5),
                  foregroundColor: AppTheme.primaryLight,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  widget.onSavePlan?.call();
                },
                icon: Icon(Icons.bookmark_add_outlined, size: 20),
                label: Text('Save Plan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: AppTheme.primaryLight,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods
  String? _getCoverImage() {
    for (final block in widget.plan.activityBlocks) {
      final content = _getMediaContent(block);
      if (content?.imageUrl != null && content!.imageUrl!.isNotEmpty) {
        return content.imageUrl;
      }
      final fallbackImage = block.planProperties['imageUrl']?.toString();
      if (fallbackImage != null && fallbackImage.isNotEmpty) {
        return fallbackImage;
      }
    }
    return null;
  }

  String _formatDateRange() {
    if (widget.plan.startDate == null) return 'Upcoming';
    try {
      final start = DateTime.parse(widget.plan.startDate!);
      final fmt = DateFormat('MMM d');
      if (widget.plan.endDate != null) {
        final end = DateTime.parse(widget.plan.endDate!);
        // If same day, show single date
        if (start.year == end.year && start.month == end.month && start.day == end.day) {
          return '${fmt.format(start)}, ${start.year}';
        }
        return '${fmt.format(start)} - ${fmt.format(end)}, ${start.year}';
      }
      return '${fmt.format(start)}, ${start.year}';
    } catch (_) {
      return widget.plan.startDate ?? 'Upcoming';
    }
  }

  String _formatPlanType(String type) {
    return type.replaceAll('_', ' ').split(' ').map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}' : '').join(' ');
  }

  List<Map<String, dynamic>> _generateWeatherDays() {
    final weather = widget.plan.context?.weather;
    if (weather == null) return [];

    final days = <Map<String, dynamic>>[];
    final baseTemp = weather.temperature ?? 20;
    final conditions = ['sunny', 'cloudy', 'partly_cloudy', 'rainy'];

    // Use plan start date or current date
    DateTime startDate;
    try {
      startDate = widget.plan.startDate != null ? DateTime.parse(widget.plan.startDate!) : DateTime.now();
    } catch (_) {
      startDate = DateTime.now();
    }

    // Always show 5 days regardless of trip duration
    for (int i = 0; i < 5; i++) {
      final date = startDate.add(Duration(days: i));
      final dayOfMonth = date.day;

      days.add({
        'dayName': DateFormat('EEE').format(date).toUpperCase(),
        'date': '$dayOfMonth', // Just the number, no suffix
        'condition': i == 0 ? weather.condition : conditions[i % conditions.length],
        'high': (baseTemp + (i % 3) - 1).round(),
        'low': (baseTemp - 5 + (i % 2)).round(),
      });
    }
    return days;
  }

  IconData _getWeatherIcon(String? condition) {
    final c = condition?.toLowerCase() ?? '';
    if (c.contains('rain')) return Icons.water_drop;
    if (c.contains('cloud')) return Icons.cloud;
    if (c.contains('partly')) return Icons.cloud_queue;
    if (c.contains('snow')) return Icons.ac_unit;
    if (c.contains('wind')) return Icons.air;
    return Icons.wb_sunny;
  }

  Color _getCategoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'travel':
      case 'flight':
      case 'weekend_trip':
      case 'day_trip':
        return Color(0xFF3B82F6);
      case 'food':
      case 'restaurant':
      case 'dinner':
      case 'dinner_night':
        return Color(0xFFF59E0B);
      case 'recipe':
      case 'recipes':
        return Color(0xFFEF4444); // Red for recipes
      case 'hotel':
      case 'accommodation':
        return Color(0xFF8B5CF6);
      case 'sightseeing':
      case 'attraction':
      case 'camera':
        return Color(0xFFEC4899);
      case 'shopping':
        return Color(0xFF10B981);
      case 'events':
      case 'event':
        return Color(0xFF8B5CF6);
      default:
        return Color(0xFF3B82F6);
    }
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'travel':
      case 'flight':
        return Icons.flight;
      case 'food':
      case 'restaurant':
      case 'dinner':
      case 'dinner_night':
        return Icons.restaurant;
      case 'recipe':
      case 'recipes':
        return Icons.restaurant_menu;
      case 'hotel':
      case 'accommodation':
        return Icons.hotel;
      case 'sightseeing':
      case 'attraction':
      case 'camera':
        return Icons.camera_alt;
      case 'shopping':
        return Icons.shopping_bag;
      case 'events':
      case 'event':
        return Icons.event;
      case 'weekend_trip':
      case 'day_trip':
        return Icons.explore;
      default:
        return Icons.place;
    }
  }

  Map<String, dynamic> _getTravelModeConfig(String mode) {
    switch (mode.toLowerCase()) {
      case 'walk':
      case 'walking':
        return {
          'icon': Icons.directions_walk,
          'label': 'Walk',
          'color': Color(0xFF16A34A),
          'bgColor': Color(0xFFDCFCE7),
        };
      case 'train':
      case 'rail':
      case 'transit':
        return {
          'icon': Icons.train,
          'label': 'Train',
          'color': Color(0xFF9333EA),
          'bgColor': Color(0xFFF3E8FF),
        };
      case 'bus':
        return {
          'icon': Icons.directions_bus,
          'label': 'Bus',
          'color': Color(0xFF0891B2),
          'bgColor': Color(0xFFCFFAFE),
        };
      case 'flight':
      case 'plane':
        return {
          'icon': Icons.flight,
          'label': 'Flight',
          'color': Color(0xFF3B82F6),
          'bgColor': Color(0xFFDBEAFE),
        };
      default:
        return {
          'icon': Icons.directions_car,
          'label': 'Drive',
          'color': Color(0xFF2563EB),
          'bgColor': Color(0xFFDBEAFE),
        };
    }
  }

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openFullMap(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
