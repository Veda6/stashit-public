// lib/data/profile_mock_data.dart
import 'package:flutter/material.dart';

const Map<String, dynamic> mockUserData = {
  "name": "Sarah Johnson",
  "email": "sarah.johnson@email.com",
  "avatar":
      "https://images.unsplash.com/photo-1494790108755-2616b612b786?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8M3x8cHJvZmlsZXxlbnwwfHwwfHx8MA%3D%3D",
  "totalSavedItems": 1247,
  "categoriesCreated": 8,
  "daysActive": 127,
};

const Map<String, String> mockUsageStats = {
  "Total Items Saved": "1,247",
  "Categories Created": "8",
  "Days Active": "127",
  "Items Shared": "89",
  "Search Queries": "234",
};

const Map<String, String> mockOfflineContentStats = {
  "Travel Content": "45 items",
  "Food Content": "32 items",
  "Education Content": "28 items",
  "Total Storage": "1.2 GB",
};

const Map<String, String> mockSyncStats = {
  "Sync across devices": "Enabled",
  "Auto-sync": "Every 30 minutes",
  "Last sync": "2 minutes ago",
  "Devices connected": "3",
};

const Map<String, String> mockBackupStats = {
  "Last backup": "Yesterday at 3:24 PM",
  "Includes":
      "All saved content, Categories and tags, App preferences, Notification settings",
};

const Map<String, Map<String, dynamic>> mockPermissions = {
  "Location Access": {
    "status": "Enabled",
    "icon": "location_on",
    "color": Colors.green,
  },
  "Notifications": {
    "status": "Enabled",
    "icon": "notifications",
    "color": Colors.green,
  },
  "Camera Access": {
    "status": "Enabled",
    "icon": "camera_alt",
    "color": Colors.green,
  },
};

const Map<String, String> mockAppInfo = {
  "App Version": "v1.2.3 (Build 45)",
  "Privacy Policy": "https://smartsave.app/privacy",
  "Terms of Service": "https://smartsave.app/terms",
  "Support Email": "support@smartsave.app",
  "FAQ": "https://smartsave.app/faq",
};
