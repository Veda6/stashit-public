import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class LocationAlertsSection extends StatefulWidget {
  final bool isLocationEnabled;
  final double geoFenceRadius;
  final bool travelProximityAlerts;
  final bool foodNearbyAlerts;
  final bool eventVenueAlerts;
  final Function(bool) onLocationToggle;
  final Function(double) onRadiusChange;
  final Function(bool) onTravelToggle;
  final Function(bool) onFoodToggle;
  final Function(bool) onEventToggle;

  const LocationAlertsSection({
    super.key,
    required this.isLocationEnabled,
    required this.geoFenceRadius,
    required this.travelProximityAlerts,
    required this.foodNearbyAlerts,
    required this.eventVenueAlerts,
    required this.onLocationToggle,
    required this.onRadiusChange,
    required this.onTravelToggle,
    required this.onFoodToggle,
    required this.onEventToggle,
  });

  @override
  State<LocationAlertsSection> createState() => _LocationAlertsSectionState();
}

class _LocationAlertsSectionState extends State<LocationAlertsSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getBorderColor(
              Theme.of(context).brightness == Brightness.light),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'location_on',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  'Location-Based Alerts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Switch(
                value: widget.isLocationEnabled,
                onChanged: widget.onLocationToggle,
              ),
            ],
          ),
          if (widget.isLocationEnabled) ...[
            SizedBox(height: 3.h),
            _buildRadiusSlider(),
            SizedBox(height: 2.h),
            _buildLocationOption(
              'Travel Content Proximity',
              'Get alerts when near saved travel locations',
              widget.travelProximityAlerts,
              widget.onTravelToggle,
              'map',
            ),
            SizedBox(height: 1.h),
            _buildLocationOption(
              'Food Recommendations',
              'Discover nearby restaurants from your saved content',
              widget.foodNearbyAlerts,
              widget.onFoodToggle,
              'restaurant',
            ),
            SizedBox(height: 1.h),
            _buildLocationOption(
              'Event Venue Reminders',
              'Get notified when near event venues',
              widget.eventVenueAlerts,
              widget.onEventToggle,
              'event',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRadiusSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Geo-fence Radius',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Text(
              '0.5 km',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Expanded(
              child: Slider(
                value: widget.geoFenceRadius,
                min: 0.5,
                max: 10.0,
                divisions: 19,
                onChanged: widget.onRadiusChange,
              ),
            ),
            Text(
              '10 km',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        Center(
          child: Text(
            '${widget.geoFenceRadius.toStringAsFixed(1)} km',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationOption(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    String iconName,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
