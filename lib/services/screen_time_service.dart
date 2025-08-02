import 'package:puppy_time/models/puppy_state.dart';

class ScreenTimeService {
  /// Get current screen time data
  static Future<ScreenTimeData> getCurrentScreenTimeData() async {
    // This is a mock implementation
    // In a real app, you would integrate with Android's UsageStatsManager
    // or iOS's Screen Time API
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Mock data for demonstration
    final dailyUsage = Duration(hours: 1, minutes: 45);
    final weeklyAverage = Duration(hours: 2, minutes: 15);
    
    final appUsage = <String, Duration>{
      'com.whatsapp': const Duration(minutes: 45),
      'com.instagram.android': const Duration(minutes: 30),
      'com.google.android.youtube': const Duration(minutes: 20),
      'com.facebook.katana': const Duration(minutes: 10),
    };
    
    return ScreenTimeData(
      dailyUsage: dailyUsage,
      weeklyAverage: weeklyAverage,
      appUsage: appUsage,
      date: today,
    );
  }

  /// Get screen time data for a specific date
  static Future<ScreenTimeData?> getScreenTimeDataForDate(DateTime date) async {
    // Mock implementation
    final dailyUsage = Duration(hours: 1, minutes: 30);
    final weeklyAverage = Duration(hours: 2, minutes: 0);
    
    final appUsage = <String, Duration>{
      'com.whatsapp': const Duration(minutes: 40),
      'com.instagram.android': const Duration(minutes: 25),
      'com.google.android.youtube': const Duration(minutes: 15),
      'com.facebook.katana': const Duration(minutes: 10),
    };
    
    return ScreenTimeData(
      dailyUsage: dailyUsage,
      weeklyAverage: weeklyAverage,
      appUsage: appUsage,
      date: date,
    );
  }

  /// Get app usage breakdown
  static Future<Map<String, Duration>> getAppUsageBreakdown() async {
    // Mock implementation
    return {
      'com.whatsapp': const Duration(minutes: 45),
      'com.instagram.android': const Duration(minutes: 30),
      'com.google.android.youtube': const Duration(minutes: 20),
      'com.facebook.katana': const Duration(minutes: 10),
      'com.twitter.android': const Duration(minutes: 15),
      'com.spotify.music': const Duration(minutes: 25),
      'com.netflix.mediaclient': const Duration(minutes: 35),
      'com.discord': const Duration(minutes: 20),
      'com.reddit.frontpage': const Duration(minutes: 15),
      'com.snapchat.android': const Duration(minutes: 10),
    };
  }

  /// Get weekly screen time summary
  static Future<Map<DateTime, Duration>> getWeeklySummary() async {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    
    final weeklyData = <DateTime, Duration>{};
    
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final data = await getScreenTimeDataForDate(date);
      if (data != null) {
        weeklyData[date] = data.dailyUsage;
      }
    }
    
    return weeklyData;
  }

  /// Get monthly screen time summary
  static Future<Map<DateTime, Duration>> getMonthlySummary() async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    
    final monthlyData = <DateTime, Duration>{};
    
    for (int i = 0; i < 30; i++) {
      final date = monthStart.add(Duration(days: i));
      if (date.isBefore(now) || date.isAtSameMomentAs(now)) {
        final data = await getScreenTimeDataForDate(date);
        if (data != null) {
          monthlyData[date] = data.dailyUsage;
        }
      }
    }
    
    return monthlyData;
  }

  /// Check if app is being used
  static Future<bool> isAppCurrentlyActive(String packageName) async {
    // Mock implementation
    // In a real app, you would check the current foreground app
    return false;
  }

  /// Get current app usage
  static Future<String?> getCurrentApp() async {
    // Mock implementation
    // In a real app, you would get the current foreground app
    return null;
  }

  /// Get screen time trend
  static Future<ScreenTimeTrend> getScreenTimeTrend() async {
    final weeklyData = await getWeeklySummary();
    if (weeklyData.isEmpty) return ScreenTimeTrend.stable;
    
    final values = weeklyData.values.toList();
    if (values.length < 2) return ScreenTimeTrend.stable;
    
    // Calculate trend based on last 7 days
    double sum = 0;
    for (int i = 0; i < values.length - 1; i++) {
      sum += values[i + 1].inMinutes - values[i].inMinutes;
    }
    
    final averageChange = sum / (values.length - 1);
    
    if (averageChange > 30) {
      return ScreenTimeTrend.increasing;
    } else if (averageChange < -30) {
      return ScreenTimeTrend.decreasing;
    } else {
      return ScreenTimeTrend.stable;
    }
  }

  /// Get screen time insights
  static Future<ScreenTimeInsights> getScreenTimeInsights() async {
    final currentData = await getCurrentScreenTimeData();
    final trend = await getScreenTimeTrend();
    final appBreakdown = await getAppUsageBreakdown();
    
    // Calculate insights
    final totalMinutes = currentData.dailyUsage.inMinutes;
    final goalMinutes = 120; // 2 hours
    final goalPercentage = (totalMinutes / goalMinutes) * 100;
    
    // Find most used app
    String? mostUsedApp;
    Duration? mostUsedDuration;
    
    for (final entry in appBreakdown.entries) {
      if (mostUsedDuration == null || entry.value > mostUsedDuration!) {
        mostUsedApp = entry.key;
        mostUsedDuration = entry.value;
      }
    }
    
    return ScreenTimeInsights(
      dailyGoalPercentage: goalPercentage,
      trend: trend,
      mostUsedApp: mostUsedApp,
      mostUsedDuration: mostUsedDuration,
      totalAppsUsed: appBreakdown.length,
      averageSessionLength: Duration(minutes: totalMinutes ~/ appBreakdown.length),
    );
  }
}

// MARK: - Supporting Classes

class ScreenTimeInsights {
  final double dailyGoalPercentage;
  final ScreenTimeTrend trend;
  final String? mostUsedApp;
  final Duration? mostUsedDuration;
  final int totalAppsUsed;
  final Duration averageSessionLength;

  const ScreenTimeInsights({
    required this.dailyGoalPercentage,
    required this.trend,
    this.mostUsedApp,
    this.mostUsedDuration,
    required this.totalAppsUsed,
    required this.averageSessionLength,
  });

  String get goalStatus {
    if (dailyGoalPercentage <= 80) {
      return 'Great job! You\'re well under your daily limit.';
    } else if (dailyGoalPercentage <= 100) {
      return 'You\'re approaching your daily limit.';
    } else {
      return 'You\'ve exceeded your daily limit.';
    }
  }

  String get trendMessage {
    switch (trend) {
      case ScreenTimeTrend.increasing:
        return 'Your screen time is increasing. Consider setting limits.';
      case ScreenTimeTrend.decreasing:
        return 'Great! Your screen time is decreasing.';
      case ScreenTimeTrend.stable:
        return 'Your screen time is stable. Keep up the good work!';
    }
  }
}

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
} 