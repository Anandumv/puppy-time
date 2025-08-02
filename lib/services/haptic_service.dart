import 'package:flutter/services.dart';

class HapticService {
  static bool _isAvailable = true; // Always available using SystemSound

  /// Initialize haptic service
  static Future<void> initialize() async {
    _isAvailable = true; // Use system sounds instead
  }

  /// Trigger haptic feedback
  static Future<void> triggerFeedback(FeedbackType type, {int intensity = 1}) async {
    if (!_isAvailable) return;

    switch (type) {
      case FeedbackType.kibbleDrop:
        await _triggerKibbleDrop(intensity);
        break;
      case FeedbackType.celebration:
        await _triggerCelebration(intensity);
        break;
      case FeedbackType.toyShatter:
        await _triggerToyShatter(intensity);
        break;
      case FeedbackType.disappointment:
        await _triggerDisappointment(intensity);
        break;
      case FeedbackType.streakReward:
        await _triggerStreakReward(intensity);
        break;
    }
  }

  /// Trigger kibble drop feedback
  static Future<void> _triggerKibbleDrop(int intensity) async {
    await HapticFeedback.selectionClick();
  }

  /// Trigger celebration feedback
  static Future<void> _triggerCelebration(int intensity) async {
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.lightImpact();
  }

  /// Trigger toy shatter feedback
  static Future<void> _triggerToyShatter(int intensity) async {
    await HapticFeedback.heavyImpact();
  }

  /// Trigger disappointment feedback
  static Future<void> _triggerDisappointment(int intensity) async {
    await HapticFeedback.heavyImpact();
  }

  /// Trigger streak reward feedback
  static Future<void> _triggerStreakReward(int intensity) async {
    for (int i = 0; i < intensity; i++) {
      await HapticFeedback.lightImpact();
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  /// Trigger light impact
  static Future<void> lightImpact() async {
    if (!_isAvailable) return;
    await HapticFeedback.lightImpact();
  }

  /// Trigger medium impact
  static Future<void> mediumImpact() async {
    if (!_isAvailable) return;
    await HapticFeedback.mediumImpact();
  }

  /// Trigger heavy impact
  static Future<void> heavyImpact() async {
    if (!_isAvailable) return;
    await HapticFeedback.heavyImpact();
  }

  /// Trigger selection change
  static Future<void> selectionChange() async {
    if (!_isAvailable) return;
    await HapticFeedback.selectionClick();
  }
}

enum FeedbackType {
  kibbleDrop,
  celebration,
  toyShatter,
  disappointment,
  streakReward,
}