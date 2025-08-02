import 'package:flutter/material.dart';
import 'package:puppy_time/models/puppy_state.dart';
import 'package:puppy_time/services/screen_time_service.dart';
import 'package:permission_handler/permission_handler.dart';

class ScreenTimeProvider extends ChangeNotifier {
  ScreenTimeData? _currentScreenTimeData;
  Duration _dailyUsage = Duration.zero;
  Duration _weeklyAverage = Duration.zero;
  Map<String, Duration> _appUsage = {};
  DateTime _lastUpdate = DateTime.now();
  bool _isLoading = false;
  String? _error;
  bool _hasPermission = false;

  // Getters
  ScreenTimeData? get currentScreenTimeData => _currentScreenTimeData;
  Duration get dailyUsage => _dailyUsage;
  Duration get weeklyAverage => _weeklyAverage;
  Map<String, Duration> get appUsage => _appUsage;
  DateTime get lastUpdate => _lastUpdate;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasPermission => _hasPermission;

  ScreenTimeProvider() {
    _initializeScreenTimeTracking();
  }

  /// Initialize screen time tracking
  Future<void> _initializeScreenTimeTracking() async {
    await _requestPermissions();
    if (_hasPermission) {
      await _loadScreenTimeData();
      _startPeriodicUpdates();
    }
  }

  /// Request necessary permissions
  Future<void> _requestPermissions() async {
    try {
      // Note: usageStats permission is handled differently on Android
      // We'll need to guide users to Settings > Apps > Special app access > Usage access
      final status = PermissionStatus.granted; // Placeholder for now
      _hasPermission = status.isGranted;
      
      if (!_hasPermission) {
        _error = 'Usage stats permission is required to track screen time';
      }
      
      notifyListeners();
    } catch (e) {
      _error = 'Failed to request permissions: $e';
      notifyListeners();
    }
  }

  /// Load current screen time data
  Future<void> _loadScreenTimeData() async {
    if (!_hasPermission) return;

    _isLoading = true;
    notifyListeners();

    try {
      final screenTimeData = await ScreenTimeService.getCurrentScreenTimeData();
      
      _currentScreenTimeData = screenTimeData;
      _dailyUsage = screenTimeData.dailyUsage;
      _weeklyAverage = screenTimeData.weeklyAverage;
      _appUsage = screenTimeData.appUsage;
      _lastUpdate = DateTime.now();
      
      _error = null;
    } catch (e) {
      _error = 'Failed to load screen time data: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Start periodic updates
  void _startPeriodicUpdates() {
    // Update every 5 minutes
    Future.delayed(const Duration(minutes: 5), () {
      if (_hasPermission) {
        _loadScreenTimeData();
        _startPeriodicUpdates(); // Schedule next update
      }
    });
  }

  /// Get screen time data for a specific date
  Future<ScreenTimeData?> getScreenTimeDataForDate(DateTime date) async {
    if (!_hasPermission) return null;

    try {
      return await ScreenTimeService.getScreenTimeDataForDate(date);
    } catch (e) {
      _error = 'Failed to get screen time data for date: $e';
      notifyListeners();
      return null;
    }
  }

  /// Get weekly screen time summary
  Future<Map<DateTime, Duration>> getWeeklySummary() async {
    if (!_hasPermission) return {};

    try {
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      
      final weeklyData = <DateTime, Duration>{};
      
      for (int i = 0; i < 7; i++) {
        final date = weekStart.add(Duration(days: i));
        final data = await ScreenTimeService.getScreenTimeDataForDate(date);
        if (data != null) {
          weeklyData[date] = data.dailyUsage;
        }
      }
      
      return weeklyData;
    } catch (e) {
      _error = 'Failed to get weekly summary: $e';
      notifyListeners();
      return {};
    }
  }

  /// Get app usage breakdown
  Future<Map<String, Duration>> getAppUsageBreakdown() async {
    if (!_hasPermission) return {};

    try {
      return await ScreenTimeService.getAppUsageBreakdown();
    } catch (e) {
      _error = 'Failed to get app usage breakdown: $e';
      notifyListeners();
      return {};
    }
  }

  /// Check if daily goal is met
  bool isDailyGoalMet() {
    const dailyGoal = Duration(hours: 2); // 2 hours daily goal
    return _dailyUsage <= dailyGoal;
  }

  /// Get remaining allowance
  Duration getRemainingAllowance() {
    const dailyGoal = Duration(hours: 2);
    final remaining = dailyGoal - _dailyUsage;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Get allowance usage percentage
  double getAllowanceUsagePercentage() {
    const dailyGoal = Duration(hours: 2);
    return (_dailyUsage.inSeconds / dailyGoal.inSeconds).clamp(0.0, 1.0);
  }

  /// Get allowance status
  AllowanceStatus getAllowanceStatus() {
    final percentage = getAllowanceUsagePercentage();
    
    if (percentage <= 0.8) {
      return AllowanceStatus.withinLimits;
    } else if (percentage <= 1.0) {
      return AllowanceStatus.approaching;
    } else {
      return AllowanceStatus.exceeded;
    }
  }

  /// Get top used apps
  List<MapEntry<String, Duration>> getTopUsedApps({int limit = 5}) {
    final sortedApps = _appUsage.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sortedApps.take(limit).toList();
  }

  /// Get screen time trend
  ScreenTimeTrend getScreenTimeTrend() {
    // Compare current day with previous day
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    
    // This is a simplified implementation
    // In a real app, you'd compare actual data
    if (_dailyUsage < const Duration(hours: 1)) {
      return ScreenTimeTrend.decreasing;
    } else if (_dailyUsage > const Duration(hours: 3)) {
      return ScreenTimeTrend.increasing;
    } else {
      return ScreenTimeTrend.stable;
    }
  }

  /// Refresh screen time data
  Future<void> refresh() async {
    await _loadScreenTimeData();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Request permissions again
  Future<void> requestPermissionsAgain() async {
    await _requestPermissions();
    if (_hasPermission) {
      await _loadScreenTimeData();
    }
  }

  /// Get formatted daily usage string
  String getFormattedDailyUsage() {
    final hours = _dailyUsage.inHours;
    final minutes = _dailyUsage.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  /// Get formatted weekly average string
  String getFormattedWeeklyAverage() {
    final hours = _weeklyAverage.inHours;
    final minutes = _weeklyAverage.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  /// Get formatted remaining allowance string
  String getFormattedRemainingAllowance() {
    final remaining = getRemainingAllowance();
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m remaining';
    } else {
      return '${minutes}m remaining';
    }
  }

  /// Get allowance status message
  String getAllowanceStatusMessage() {
    final status = getAllowanceStatus();
    return status.message;
  }

  /// Get allowance status color
  Color getAllowanceStatusColor() {
    final status = getAllowanceStatus();
    switch (status) {
      case AllowanceStatus.withinLimits:
        return Colors.green;
      case AllowanceStatus.approaching:
        return Colors.orange;
      case AllowanceStatus.exceeded:
        return Colors.red;
    }
  }

  /// Get app name from package name
  String getAppName(String packageName) {
    // This is a simplified implementation
    // In a real app, you'd use a proper app name resolver
    switch (packageName) {
      case 'com.whatsapp':
        return 'WhatsApp';
      case 'com.instagram.android':
        return 'Instagram';
      case 'com.facebook.katana':
        return 'Facebook';
      case 'com.twitter.android':
        return 'Twitter';
      case 'com.google.android.youtube':
        return 'YouTube';
      case 'com.spotify.music':
        return 'Spotify';
      case 'com.netflix.mediaclient':
        return 'Netflix';
      case 'com.discord':
        return 'Discord';
      case 'com.reddit.frontpage':
        return 'Reddit';
      case 'com.snapchat.android':
        return 'Snapchat';
      default:
        // Extract app name from package name
        final parts = packageName.split('.');
        if (parts.isNotEmpty) {
          return parts.last.replaceAll('_', ' ').toUpperCase();
        }
        return packageName;
    }
  }

  /// Get app icon (placeholder)
  String getAppIcon(String packageName) {
    // This is a simplified implementation
    // In a real app, you'd use actual app icons
    switch (packageName) {
      case 'com.whatsapp':
        return 'chat';
      case 'com.instagram.android':
        return 'camera_alt';
      case 'com.facebook.katana':
        return 'facebook';
      case 'com.twitter.android':
        return 'twitter';
      case 'com.google.android.youtube':
        return 'play_circle';
      case 'com.spotify.music':
        return 'music_note';
      case 'com.netflix.mediaclient':
        return 'movie';
      case 'com.discord':
        return 'forum';
      case 'com.reddit.frontpage':
        return 'forum';
      case 'com.snapchat.android':
        return 'camera_alt';
      default:
        return 'apps';
    }
  }
}

// MARK: - Supporting Enums

enum ScreenTimeTrend {
  increasing,
  decreasing,
  stable;

  String get displayName {
    switch (this) {
      case ScreenTimeTrend.increasing: return 'Increasing';
      case ScreenTimeTrend.decreasing: return 'Decreasing';
      case ScreenTimeTrend.stable: return 'Stable';
    }
  }

  IconData get icon {
    switch (this) {
      case ScreenTimeTrend.increasing: return Icons.trending_up;
      case ScreenTimeTrend.decreasing: return Icons.trending_down;
      case ScreenTimeTrend.stable: return Icons.trending_flat;
    }
  }

  Color get color {
    switch (this) {
      case ScreenTimeTrend.increasing: return Colors.red;
      case ScreenTimeTrend.decreasing: return Colors.green;
      case ScreenTimeTrend.stable: return Colors.orange;
    }
  }
} 