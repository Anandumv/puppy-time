import 'package:flutter/material.dart';
import 'package:puppy_time/models/puppy_state.dart';
import 'package:puppy_time/services/local_storage_service.dart';

class RewardsProvider extends ChangeNotifier {
  List<Achievement> _unlockedAchievements = [];
  List<Mission> _availableMissions = [];
  List<Mission> _completedMissions = [];
  int _currentStreak = 0;
  int _longestStreak = 0;
  int _totalKibbleEarned = 0;
  int _totalKibbleSpent = 0;
  DateTime? _lastStreakDate;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Achievement> get unlockedAchievements => _unlockedAchievements;
  List<Mission> get availableMissions => _availableMissions;
  List<Mission> get completedMissions => _completedMissions;
  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;
  int get totalKibbleEarned => _totalKibbleEarned;
  int get totalKibbleSpent => _totalKibbleSpent;
  int get currentKibble => _totalKibbleEarned - _totalKibbleSpent;
  DateTime? get lastStreakDate => _lastStreakDate;
  bool get isLoading => _isLoading;
  String? get error => _error;

  RewardsProvider() {
    _loadRewardsData();
    _initializeMissions();
  }

  /// Load rewards data from storage
  Future<void> _loadRewardsData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final savedData = await LocalStorageService.getRewardsData();
      if (savedData != null) {
        _unlockedAchievements = savedData['achievements'] ?? [];
        _currentStreak = savedData['currentStreak'] ?? 0;
        _longestStreak = savedData['longestStreak'] ?? 0;
        _totalKibbleEarned = savedData['totalKibbleEarned'] ?? 0;
        _totalKibbleSpent = savedData['totalKibbleSpent'] ?? 0;
        _lastStreakDate = savedData['lastStreakDate'] != null 
            ? DateTime.parse(savedData['lastStreakDate']) 
            : null;
      }
    } catch (e) {
      _error = 'Failed to load rewards data: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Save rewards data to storage
  Future<void> _saveRewardsData() async {
    try {
      final data = {
        'achievements': _unlockedAchievements.map((a) => a.name).toList(),
        'currentStreak': _currentStreak,
        'longestStreak': _longestStreak,
        'totalKibbleEarned': _totalKibbleEarned,
        'totalKibbleSpent': _totalKibbleSpent,
        'lastStreakDate': _lastStreakDate?.toIso8601String(),
      };
      await LocalStorageService.saveRewardsData(data);
    } catch (e) {
      _error = 'Failed to save rewards data: $e';
      notifyListeners();
    }
  }

  /// Initialize missions
  void _initializeMissions() {
    _availableMissions = [
      Mission(
        id: 'daily_goal',
        title: 'Daily Goal',
        description: 'Stay within your 2-hour screen time limit today',
        reward: 50,
        type: MissionType.daily,
        isCompleted: false,
        progress: 0.0,
        maxProgress: 1.0,
      ),
      Mission(
        id: 'weekly_streak',
        title: 'Weekly Warrior',
        description: 'Maintain a 7-day streak of meeting daily goals',
        reward: 200,
        type: MissionType.weekly,
        isCompleted: false,
        progress: 0.0,
        maxProgress: 7.0,
      ),
      Mission(
        id: 'reduce_usage',
        title: 'Reduce Usage',
        description: 'Use 20% less screen time than yesterday',
        reward: 75,
        type: MissionType.daily,
        isCompleted: false,
        progress: 0.0,
        maxProgress: 1.0,
      ),
      Mission(
        id: 'teach_tricks',
        title: 'Trick Master',
        description: 'Teach your puppy 3 different tricks',
        reward: 150,
        type: MissionType.achievement,
        isCompleted: false,
        progress: 0.0,
        maxProgress: 3.0,
      ),
      Mission(
        id: 'perfect_week',
        title: 'Perfect Week',
        description: 'Complete a week without exceeding screen time limits',
        reward: 300,
        type: MissionType.weekly,
        isCompleted: false,
        progress: 0.0,
        maxProgress: 7.0,
      ),
    ];
  }

  /// Unlock an achievement
  Future<void> unlockAchievement(Achievement achievement) async {
    if (!_unlockedAchievements.contains(achievement)) {
      _unlockedAchievements.add(achievement);
      
      // Award kibble for achievement
      final kibbleReward = _getAchievementKibbleReward(achievement);
      _totalKibbleEarned += kibbleReward;
      
      await _saveRewardsData();
      notifyListeners();
    }
  }

  /// Update streak count
  Future<void> updateStreak(bool metGoal) async {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    
    if (metGoal) {
      // Check if this is a consecutive day
      if (_lastStreakDate != null) {
        final lastStreakStart = DateTime(
          _lastStreakDate!.year, 
          _lastStreakDate!.month, 
          _lastStreakDate!.day
        );
        final previousDay = todayStart.subtract(const Duration(days: 1));
        
        if (lastStreakStart.isAtSameMomentAs(previousDay)) {
          _currentStreak++;
        } else {
          _currentStreak = 1;
        }
      } else {
        _currentStreak = 1;
      }
      
      _lastStreakDate = todayStart;
      
      // Update longest streak
      if (_currentStreak > _longestStreak) {
        _longestStreak = _currentStreak;
      }
      
      // Award kibble for streak
      final kibbleReward = _getStreakKibbleReward(_currentStreak);
      _totalKibbleEarned += kibbleReward;
      
      // Check for streak achievements
      _checkStreakAchievements();
    } else {
      // Reset streak
      _currentStreak = 0;
      _lastStreakDate = null;
    }
    
    await _saveRewardsData();
    notifyListeners();
  }

  /// Complete a mission
  Future<void> completeMission(String missionId) async {
    final missionIndex = _availableMissions.indexWhere((m) => m.id == missionId);
    if (missionIndex != -1 && !_availableMissions[missionIndex].isCompleted) {
      final mission = _availableMissions[missionIndex];
      mission.isCompleted = true;
      mission.progress = mission.maxProgress;
      
      // Move to completed missions
      _completedMissions.add(mission);
      _availableMissions.removeAt(missionIndex);
      
      // Award kibble
      _totalKibbleEarned += mission.reward;
      
      await _saveRewardsData();
      notifyListeners();
    }
  }

  /// Update mission progress
  Future<void> updateMissionProgress(String missionId, double progress) async {
    final missionIndex = _availableMissions.indexWhere((m) => m.id == missionId);
    if (missionIndex != -1) {
      final mission = _availableMissions[missionIndex];
      mission.progress = progress.clamp(0.0, mission.maxProgress);
      
      // Check if mission is completed
      if (mission.progress >= mission.maxProgress && !mission.isCompleted) {
        await completeMission(missionId);
      } else {
        notifyListeners();
      }
    }
  }

  /// Spend kibble
  Future<void> spendKibble(int amount) async {
    if (currentKibble >= amount) {
      _totalKibbleSpent += amount;
      await _saveRewardsData();
      notifyListeners();
    }
  }

  /// Check for streak achievements
  void _checkStreakAchievements() {
    if (_currentStreak == 3 && !_unlockedAchievements.contains(Achievement.firstStreak)) {
      unlockAchievement(Achievement.firstStreak);
    }
    
    if (_currentStreak == 7 && !_unlockedAchievements.contains(Achievement.weekStreak)) {
      unlockAchievement(Achievement.weekStreak);
    }
    
    if (_currentStreak == 30 && !_unlockedAchievements.contains(Achievement.monthStreak)) {
      unlockAchievement(Achievement.monthStreak);
    }
  }

  /// Get kibble reward for achievement
  int _getAchievementKibbleReward(Achievement achievement) {
    switch (achievement) {
      case Achievement.firstStreak:
        return 100;
      case Achievement.weekStreak:
        return 250;
      case Achievement.trickMaster:
        return 200;
      case Achievement.trustedFriend:
        return 300;
      case Achievement.monthStreak:
        return 500;
      case Achievement.perfectWeek:
        return 400;
    }
  }

  /// Get kibble reward for streak
  int _getStreakKibbleReward(int streak) {
    // Base reward of 10 kibble per day, with bonus for longer streaks
    final baseReward = 10;
    final bonus = (streak / 7).floor() * 5; // 5 bonus kibble per week
    return baseReward + bonus;
  }

  /// Get available tricks based on achievements
  List<TrickType> getAvailableTricks() {
    final tricks = <TrickType>[];
    
    // Basic tricks always available
    tricks.addAll([TrickType.spin, TrickType.bow]);
    
    // Unlock more tricks based on achievements
    if (_unlockedAchievements.contains(Achievement.firstStreak)) {
      tricks.addAll([TrickType.highFive, TrickType.jump]);
    }
    
    if (_unlockedAchievements.contains(Achievement.weekStreak)) {
      tricks.add(TrickType.roll);
    }
    
    if (_unlockedAchievements.contains(Achievement.trickMaster)) {
      tricks.add(TrickType.dance);
    }
    
    return tricks;
  }

  /// Get next achievement to unlock
  Achievement? getNextAchievement() {
    final allAchievements = Achievement.values;
    
    for (final achievement in allAchievements) {
      if (!_unlockedAchievements.contains(achievement)) {
        return achievement;
      }
    }
    
    return null;
  }

  /// Get achievement progress
  double getAchievementProgress(Achievement achievement) {
    switch (achievement) {
      case Achievement.firstStreak:
        return (_currentStreak / 3.0).clamp(0.0, 1.0);
      case Achievement.weekStreak:
        return (_currentStreak / 7.0).clamp(0.0, 1.0);
      case Achievement.monthStreak:
        return (_currentStreak / 30.0).clamp(0.0, 1.0);
      case Achievement.trickMaster:
        // This would need to be tracked separately
        return 0.0;
      case Achievement.trustedFriend:
        // This would need trust level from puppy state
        return 0.0;
      case Achievement.perfectWeek:
        // This would need to be tracked separately
        return 0.0;
    }
  }

  /// Get daily missions
  List<Mission> getDailyMissions() {
    return _availableMissions.where((m) => m.type == MissionType.daily).toList();
  }

  /// Get weekly missions
  List<Mission> getWeeklyMissions() {
    return _availableMissions.where((m) => m.type == MissionType.weekly).toList();
  }

  /// Get achievement missions
  List<Mission> getAchievementMissions() {
    return _availableMissions.where((m) => m.type == MissionType.achievement).toList();
  }

  /// Get total missions completed
  int get totalMissionsCompleted => _completedMissions.length;

  /// Get total missions available
  int get totalMissionsAvailable => _availableMissions.length + _completedMissions.length;

  /// Get completion rate
  double get completionRate {
    if (totalMissionsAvailable == 0) return 0.0;
    return totalMissionsCompleted / totalMissionsAvailable;
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset rewards data (for testing)
  Future<void> resetRewardsData() async {
    _unlockedAchievements.clear();
    _completedMissions.clear();
    _currentStreak = 0;
    _longestStreak = 0;
    _totalKibbleEarned = 0;
    _totalKibbleSpent = 0;
    _lastStreakDate = null;
    
    _initializeMissions();
    await _saveRewardsData();
    notifyListeners();
  }
}

// MARK: - Supporting Classes

class Mission {
  final String id;
  final String title;
  final String description;
  final int reward;
  final MissionType type;
  bool isCompleted;
  double progress;
  final double maxProgress;

  Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.reward,
    required this.type,
    this.isCompleted = false,
    this.progress = 0.0,
    required this.maxProgress,
  });

  double get progressPercentage => progress / maxProgress;

  bool get isInProgress => progress > 0.0 && !isCompleted;

  String get statusText {
    if (isCompleted) {
      return 'Completed';
    } else if (isInProgress) {
      return 'In Progress';
    } else {
      return 'Not Started';
    }
  }

  Color get statusColor {
    if (isCompleted) {
      return Colors.green;
    } else if (isInProgress) {
      return Colors.orange;
    } else {
      return Colors.grey;
    }
  }
}

enum MissionType {
  daily,
  weekly,
  achievement;

  String get displayName {
    switch (this) {
      case MissionType.daily: return 'Daily';
      case MissionType.weekly: return 'Weekly';
      case MissionType.achievement: return 'Achievement';
    }
  }

  IconData get icon {
    switch (this) {
      case MissionType.daily: return Icons.today;
      case MissionType.weekly: return Icons.view_week;
      case MissionType.achievement: return Icons.emoji_events;
    }
  }
} 