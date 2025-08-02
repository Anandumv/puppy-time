import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puppy_time/models/puppy_state.dart';

class LocalStorageService {
  static const String _puppyStateKey = 'puppy_state';
  static const String _rewardsDataKey = 'rewards_data';
  static const String _hasSeenLaunchKey = 'has_seen_launch';
  static const String _screenTimeDataKey = 'screen_time_data';
  static const String _userPreferencesKey = 'user_preferences';

  static SharedPreferences? _prefs;

  /// Initialize the service
  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Save puppy state
  static Future<void> savePuppyState(PuppyState puppyState) async {
    if (_prefs == null) await initialize();
    
    final jsonData = puppyState.toJson();
    await _prefs!.setString(_puppyStateKey, jsonEncode(jsonData));
  }

  /// Get puppy state
  static Future<PuppyState?> getPuppyState() async {
    if (_prefs == null) await initialize();
    
    final jsonString = _prefs!.getString(_puppyStateKey);
    if (jsonString != null) {
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;
      return PuppyState.fromJson(jsonData);
    }
    return null;
  }

  /// Save rewards data
  static Future<void> saveRewardsData(Map<String, dynamic> data) async {
    if (_prefs == null) await initialize();
    
    await _prefs!.setString(_rewardsDataKey, jsonEncode(data));
  }

  /// Get rewards data
  static Future<Map<String, dynamic>?> getRewardsData() async {
    if (_prefs == null) await initialize();
    
    final jsonString = _prefs!.getString(_rewardsDataKey);
    if (jsonString != null) {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    }
    return null;
  }

  /// Set has seen launch
  static Future<void> setHasSeenLaunch(bool hasSeen) async {
    if (_prefs == null) await initialize();
    
    await _prefs!.setBool(_hasSeenLaunchKey, hasSeen);
  }

  /// Get has seen launch
  static Future<bool> getHasSeenLaunch() async {
    if (_prefs == null) await initialize();
    
    return _prefs!.getBool(_hasSeenLaunchKey) ?? false;
  }

  /// Save screen time data
  static Future<void> saveScreenTimeData(Map<String, dynamic> data) async {
    if (_prefs == null) await initialize();
    
    await _prefs!.setString(_screenTimeDataKey, jsonEncode(data));
  }

  /// Get screen time data
  static Future<Map<String, dynamic>?> getScreenTimeData() async {
    if (_prefs == null) await initialize();
    
    final jsonString = _prefs!.getString(_screenTimeDataKey);
    if (jsonString != null) {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    }
    return null;
  }

  /// Save user preferences
  static Future<void> saveUserPreferences(Map<String, dynamic> preferences) async {
    if (_prefs == null) await initialize();
    
    await _prefs!.setString(_userPreferencesKey, jsonEncode(preferences));
  }

  /// Get user preferences
  static Future<Map<String, dynamic>> getUserPreferences() async {
    if (_prefs == null) await initialize();
    
    final jsonString = _prefs!.getString(_userPreferencesKey);
    if (jsonString != null) {
      return jsonDecode(jsonString) as Map<String, dynamic>;
    }
    return {};
  }

  /// Clear all data
  static Future<void> clearAllData() async {
    if (_prefs == null) await initialize();
    
    await _prefs!.clear();
  }

  /// Clear specific data
  static Future<void> clearData(String key) async {
    if (_prefs == null) await initialize();
    
    await _prefs!.remove(key);
  }
} 