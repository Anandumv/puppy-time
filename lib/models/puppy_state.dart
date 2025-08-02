import 'package:uuid/uuid.dart';

/// Represents the emotional and physical state of the virtual puppy
class PuppyState {
  final String id;
  PuppyEmotion emotion;
  double happiness; // 0.0 to 100.0
  double energy; // 0.0 to 100.0
  double hunger; // 0.0 to 100.0 (higher = more hungry)
  double health; // 0.0 to 100.0
  DateTime? lastFed;
  DateTime? lastPlayed;
  final DateTime createdAt;
  DateTime updatedAt;
  
  // Screen time impact
  ScreenTimeImpact screenTimeImpact;
  
  // Animation state
  PuppyAnimationType currentAnimationType;
  AnimationTempo animationTempo;
  TrickType? currentTrick;
  ReactionType? reactionState;
  
  // Brain rot allowance system
  Duration brainRotAllowance; // Daily screen time allowance
  Duration usedAllowance; // How much has been used today
  int streakCount; // Consecutive days of meeting goals
  DateTime? lastStreakDate;
  int availableChewToys;
  Set<TrickType> tricksMastered;
  Set<Achievement> achievementsUnlocked;
  
  // Enhanced stats
  double attention; // 0.0 to 100.0 - how much attention puppy needs
  double excitement; // 0.0 to 100.0 - current excitement level
  double trust; // 0.0 to 100.0 - trust in the user
  double playfulness; // 0.0 to 100.0 - desire to play and learn tricks

  PuppyState({
    String? id,
    this.emotion = PuppyEmotion.happy,
    this.happiness = 80.0,
    this.energy = 90.0,
    this.hunger = 20.0,
    this.health = 100.0,
    this.lastFed,
    this.lastPlayed,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.screenTimeImpact = ScreenTimeImpact.neutral,
    this.currentAnimationType = PuppyAnimationType.idle,
    this.animationTempo = AnimationTempo.normal,
    this.currentTrick,
    this.reactionState,
    this.brainRotAllowance = const Duration(hours: 2), // 2 hours default
    this.usedAllowance = Duration.zero,
    this.streakCount = 0,
    this.lastStreakDate,
    this.availableChewToys = 4,
    Set<TrickType>? tricksMastered,
    Set<Achievement>? achievementsUnlocked,
    this.attention = 50.0,
    this.excitement = 60.0,
    this.trust = 70.0,
    this.playfulness = 80.0,
  }) : 
    id = id ?? const Uuid().v4(),
    createdAt = createdAt ?? DateTime.now(),
    updatedAt = updatedAt ?? DateTime.now(),
    tricksMastered = tricksMastered ?? {},
    achievementsUnlocked = achievementsUnlocked ?? {};

  /// Updates puppy state based on screen time data
  void updateFromScreenTime(ScreenTimeData screenTimeData) {
    final impact = _calculateScreenTimeImpact(screenTimeData);
    screenTimeImpact = impact;
    
    switch (impact) {
      case ScreenTimeImpact.positive:
        happiness = (happiness + 5.0).clamp(0.0, 100.0);
        health = (health + 2.0).clamp(0.0, 100.0);
        emotion = _determineEmotion();
        break;
      case ScreenTimeImpact.negative:
        happiness = (happiness - 8.0).clamp(0.0, 100.0);
        health = (health - 3.0).clamp(0.0, 100.0);
        energy = (energy - 5.0).clamp(0.0, 100.0);
        emotion = _determineEmotion();
        break;
      case ScreenTimeImpact.neutral:
        _applyNaturalDecay();
        break;
    }
    
    updatedAt = DateTime.now();
  }

  /// Feeds the puppy
  void feed() {
    hunger = (hunger - 30.0).clamp(0.0, 100.0);
    happiness = (happiness + 10.0).clamp(0.0, 100.0);
    health = (health + 5.0).clamp(0.0, 100.0);
    attention = (attention - 15.0).clamp(0.0, 100.0);
    trust = (trust + 2.0).clamp(0.0, 100.0);
    lastFed = DateTime.now();
    
    currentAnimationType = PuppyAnimationType.eating;
    reactionState = ReactionType.contentment;
    animationTempo = AnimationTempo.normal;
    
    emotion = _determineEmotion();
    updatedAt = DateTime.now();
  }

  /// Plays with the puppy
  void play() {
    happiness = (happiness + 15.0).clamp(0.0, 100.0);
    energy = (energy - 10.0).clamp(0.0, 100.0);
    hunger = (hunger + 5.0).clamp(0.0, 100.0);
    excitement = (excitement + 20.0).clamp(0.0, 100.0);
    playfulness = (playfulness + 10.0).clamp(0.0, 100.0);
    trust = (trust + 3.0).clamp(0.0, 100.0);
    lastPlayed = DateTime.now();
    
    currentAnimationType = PuppyAnimationType.playing;
    reactionState = ReactionType.celebration;
    animationTempo = AnimationTempo.excited;
    
    emotion = _determineEmotion();
    updatedAt = DateTime.now();
  }

  /// Perform a trick with the puppy
  void performTrick(TrickType trick) {
    if (playfulness > 30.0 && energy > 20.0) {
      happiness = (happiness + 25.0).clamp(0.0, 100.0);
      excitement = (excitement + 30.0).clamp(0.0, 100.0);
      energy = (energy - 15.0).clamp(0.0, 100.0);
      trust = (trust + 5.0).clamp(0.0, 100.0);
      
      tricksMastered.add(trick);
      
      currentAnimationType = PuppyAnimationType.trick;
      currentTrick = trick;
      reactionState = ReactionType.celebration;
      animationTempo = AnimationTempo.victory;
      
      emotion = _determineEmotion();
      updatedAt = DateTime.now();
    }
  }

  /// Update allowance usage and check for violations
  AllowanceStatus updateAllowanceUsage(Duration newUsage) {
    usedAllowance = newUsage;
    
    final remainingAllowance = brainRotAllowance - usedAllowance;
    final usagePercentage = usedAllowance.inSeconds / brainRotAllowance.inSeconds;
    
    if (usagePercentage <= 0.8) {
      // Good usage - positive effects
      happiness = (happiness + 2.0).clamp(0.0, 100.0);
      health = (health + 1.0).clamp(0.0, 100.0);
      trust = (trust + 1.0).clamp(0.0, 100.0);
      reactionState = ReactionType.contentment;
      return AllowanceStatus.withinLimits;
    } else if (usagePercentage <= 1.0) {
      // Close to limit - warning effects
      attention = (attention + 10.0).clamp(0.0, 100.0);
      excitement = (excitement - 5.0).clamp(0.0, 100.0);
      reactionState = ReactionType.surprise;
      animationTempo = AnimationTempo.negative;
      return AllowanceStatus.approaching;
    } else {
      // Over limit - negative effects
      happiness = (happiness - 10.0).clamp(0.0, 100.0);
      health = (health - 5.0).clamp(0.0, 100.0);
      trust = (trust - 3.0).clamp(0.0, 100.0);
      attention = (attention + 20.0).clamp(0.0, 100.0);
      availableChewToys = (availableChewToys - 1).clamp(0, availableChewToys);
      reactionState = ReactionType.disappointment;
      animationTempo = AnimationTempo.negative;
      emotion = _determineEmotion();
      return AllowanceStatus.exceeded;
    }
  }

  /// Update streak count and reward achievements
  void updateStreak(bool metGoal) {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    
    if (metGoal) {
      // Check if this is a consecutive day
      if (lastStreakDate != null) {
        final lastStreakStart = DateTime(
          lastStreakDate!.year, 
          lastStreakDate!.month, 
          lastStreakDate!.day
        );
        final previousDay = todayStart.subtract(const Duration(days: 1));
        
        if (lastStreakStart.isAtSameMomentAs(previousDay)) {
          streakCount++;
        } else {
          streakCount = 1;
        }
      } else {
        streakCount = 1;
      }
      
      lastStreakDate = todayStart;
      
      // Reward based on streak
      final streakReward = _calculateStreakReward();
      happiness = (happiness + streakReward.happiness).clamp(0.0, 100.0);
      trust = (trust + streakReward.trust).clamp(0.0, 100.0);
      availableChewToys += streakReward.chewToys;
      
      // Add achievements
      final achievement = _checkForAchievement();
      if (achievement != null) {
        achievementsUnlocked.add(achievement);
      }
      
      // Special animation for streaks
      if (streakCount >= 3) {
        reactionState = ReactionType.celebration;
        animationTempo = AnimationTempo.victory;
      }
    } else {
      // Reset streak
      streakCount = 0;
      lastStreakDate = null;
    }
    
    updatedAt = DateTime.now();
  }

  /// Applies natural stat decay over time
  void _applyNaturalDecay() {
    final timeSinceUpdate = DateTime.now().difference(updatedAt);
    final hoursSinceUpdate = timeSinceUpdate.inHours.toDouble();
    
    // Natural decay rates per hour
    happiness = (happiness - (hoursSinceUpdate * 2.0)).clamp(0.0, 100.0);
    energy = (energy - (hoursSinceUpdate * 1.5)).clamp(0.0, 100.0);
    hunger = (hunger + (hoursSinceUpdate * 3.0)).clamp(0.0, 100.0);
    health = (health - (hoursSinceUpdate * 0.5)).clamp(0.0, 100.0);
    
    emotion = _determineEmotion();
  }

  /// Determines puppy emotion based on current stats
  PuppyEmotion _determineEmotion() {
    // Priority order: Sick -> Sleepy -> Sad -> Playful -> Happy
    
    if (health < 30.0 || happiness < 20.0) {
      return PuppyEmotion.sick;
    }
    
    if (energy < 20.0) {
      return PuppyEmotion.sleepy;
    }
    
    if (happiness < 40.0 || hunger > 80.0) {
      return PuppyEmotion.sad;
    }
    
    if (energy > 70.0 && happiness > 60.0 && hunger < 50.0) {
      return PuppyEmotion.playful;
    }
    
    return PuppyEmotion.happy;
  }

  /// Calculates screen time impact based on usage patterns
  ScreenTimeImpact _calculateScreenTimeImpact(ScreenTimeData screenTimeData) {
    const dailyGoal = Duration(hours: 2); // 2 hours daily goal
    final weeklyAverage = screenTimeData.weeklyAverage;
    
    if (weeklyAverage <= dailyGoal * 0.8) {
      return ScreenTimeImpact.positive;
    } else if (weeklyAverage > dailyGoal * 1.5) {
      return ScreenTimeImpact.negative;
    } else {
      return ScreenTimeImpact.neutral;
    }
  }

  /// Calculate reward for current streak
  StreakReward _calculateStreakReward() {
    const baseHappiness = 5.0;
    const baseTrust = 2.0;
    const baseChewToys = 1;
    
    final multiplier = (streakCount * 0.5).clamp(0.0, 3.0); // Cap at 3x multiplier
    
    return StreakReward(
      happiness: baseHappiness * multiplier,
      trust: baseTrust * multiplier,
      chewToys: baseChewToys + (streakCount ~/ 3), // Extra toy every 3 days
    );
  }

  /// Check for new achievements
  Achievement? _checkForAchievement() {
    // First streak achievement
    if (streakCount == 3 && !achievementsUnlocked.contains(Achievement.firstStreak)) {
      return Achievement.firstStreak;
    }
    
    // Week streak achievement
    if (streakCount == 7 && !achievementsUnlocked.contains(Achievement.weekStreak)) {
      return Achievement.weekStreak;
    }
    
    // Master tricks achievement
    if (tricksMastered.length >= 3 && !achievementsUnlocked.contains(Achievement.trickMaster)) {
      return Achievement.trickMaster;
    }
    
    // High trust achievement
    if (trust >= 90.0 && !achievementsUnlocked.contains(Achievement.trustedFriend)) {
      return Achievement.trustedFriend;
    }
    
    return null;
  }

  /// Creates a copy of the puppy state
  PuppyState copyWith({
    String? id,
    PuppyEmotion? emotion,
    double? happiness,
    double? energy,
    double? hunger,
    double? health,
    DateTime? lastFed,
    DateTime? lastPlayed,
    DateTime? createdAt,
    DateTime? updatedAt,
    ScreenTimeImpact? screenTimeImpact,
    PuppyAnimationType? currentAnimationType,
    AnimationTempo? animationTempo,
    TrickType? currentTrick,
    ReactionType? reactionState,
    Duration? brainRotAllowance,
    Duration? usedAllowance,
    int? streakCount,
    DateTime? lastStreakDate,
    int? availableChewToys,
    Set<TrickType>? tricksMastered,
    Set<Achievement>? achievementsUnlocked,
    double? attention,
    double? excitement,
    double? trust,
    double? playfulness,
  }) {
    return PuppyState(
      id: id ?? this.id,
      emotion: emotion ?? this.emotion,
      happiness: happiness ?? this.happiness,
      energy: energy ?? this.energy,
      hunger: hunger ?? this.hunger,
      health: health ?? this.health,
      lastFed: lastFed ?? this.lastFed,
      lastPlayed: lastPlayed ?? this.lastPlayed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      screenTimeImpact: screenTimeImpact ?? this.screenTimeImpact,
      currentAnimationType: currentAnimationType ?? this.currentAnimationType,
      animationTempo: animationTempo ?? this.animationTempo,
      currentTrick: currentTrick ?? this.currentTrick,
      reactionState: reactionState ?? this.reactionState,
      brainRotAllowance: brainRotAllowance ?? this.brainRotAllowance,
      usedAllowance: usedAllowance ?? this.usedAllowance,
      streakCount: streakCount ?? this.streakCount,
      lastStreakDate: lastStreakDate ?? this.lastStreakDate,
      availableChewToys: availableChewToys ?? this.availableChewToys,
      tricksMastered: tricksMastered ?? this.tricksMastered,
      achievementsUnlocked: achievementsUnlocked ?? this.achievementsUnlocked,
      attention: attention ?? this.attention,
      excitement: excitement ?? this.excitement,
      trust: trust ?? this.trust,
      playfulness: playfulness ?? this.playfulness,
    );
  }

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'emotion': emotion.name,
      'happiness': happiness,
      'energy': energy,
      'hunger': hunger,
      'health': health,
      'lastFed': lastFed?.toIso8601String(),
      'lastPlayed': lastPlayed?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'screenTimeImpact': screenTimeImpact.name,
      'currentAnimationType': currentAnimationType.toString(),
      'animationTempo': animationTempo.name,
      'currentTrick': currentTrick?.name,
      'reactionState': reactionState?.name,
      'brainRotAllowance': brainRotAllowance.inSeconds,
      'usedAllowance': usedAllowance.inSeconds,
      'streakCount': streakCount,
      'lastStreakDate': lastStreakDate?.toIso8601String(),
      'availableChewToys': availableChewToys,
      'tricksMastered': tricksMastered.map((t) => t.name).toList(),
      'achievementsUnlocked': achievementsUnlocked.map((a) => a.name).toList(),
      'attention': attention,
      'excitement': excitement,
      'trust': trust,
      'playfulness': playfulness,
    };
  }

  /// Creates from JSON for storage
  factory PuppyState.fromJson(Map<String, dynamic> json) {
    return PuppyState(
      id: json['id'],
      emotion: PuppyEmotion.values.firstWhere((e) => e.name == json['emotion']),
      happiness: json['happiness']?.toDouble() ?? 80.0,
      energy: json['energy']?.toDouble() ?? 90.0,
      hunger: json['hunger']?.toDouble() ?? 20.0,
      health: json['health']?.toDouble() ?? 100.0,
      lastFed: json['lastFed'] != null ? DateTime.parse(json['lastFed']) : null,
      lastPlayed: json['lastPlayed'] != null ? DateTime.parse(json['lastPlayed']) : null,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      screenTimeImpact: ScreenTimeImpact.values.firstWhere((s) => s.name == json['screenTimeImpact']),
                currentAnimationType: PuppyAnimationType.values.firstWhere((t) => t.toString() == json['currentAnimationType'], orElse: () => PuppyAnimationType.idle),
      animationTempo: AnimationTempo.values.firstWhere((a) => a.name == json['animationTempo']),
      currentTrick: json['currentTrick'] != null ? TrickType.values.firstWhere((t) => t.name == json['currentTrick']) : null,
      reactionState: json['reactionState'] != null ? ReactionType.values.firstWhere((r) => r.name == json['reactionState']) : null,
      brainRotAllowance: Duration(seconds: json['brainRotAllowance'] ?? 7200),
      usedAllowance: Duration(seconds: json['usedAllowance'] ?? 0),
      streakCount: json['streakCount'] ?? 0,
      lastStreakDate: json['lastStreakDate'] != null ? DateTime.parse(json['lastStreakDate']) : null,
      availableChewToys: json['availableChewToys'] ?? 4,
      tricksMastered: (json['tricksMastered'] as List<dynamic>? ?? []).map((t) => TrickType.values.firstWhere((type) => type.name == t)).toSet(),
      achievementsUnlocked: (json['achievementsUnlocked'] as List<dynamic>? ?? []).map((a) => Achievement.values.firstWhere((ach) => ach.name == a)).toSet(),
      attention: json['attention']?.toDouble() ?? 50.0,
      excitement: json['excitement']?.toDouble() ?? 60.0,
      trust: json['trust']?.toDouble() ?? 70.0,
      playfulness: json['playfulness']?.toDouble() ?? 80.0,
    );
  }

  
}

// MARK: - Supporting Enums

enum PuppyEmotion {
  happy,
  sad,
  sleepy,
  sick,
  playful;

  String get displayName {
    switch (this) {
      case PuppyEmotion.happy: return 'Happy';
      case PuppyEmotion.sad: return 'Sad';
      case PuppyEmotion.sleepy: return 'Sleepy';
      case PuppyEmotion.sick: return 'Sick';
      case PuppyEmotion.playful: return 'Playful';
    }
  }

  String get description {
    switch (this) {
      case PuppyEmotion.happy: return 'Your puppy is content and healthy!';
      case PuppyEmotion.sad: return 'Your puppy needs attention and care.';
      case PuppyEmotion.sleepy: return 'Your puppy is tired and needs rest.';
      case PuppyEmotion.sick: return 'Your puppy isn\'t feeling well.';
      case PuppyEmotion.playful: return 'Your puppy is energetic and wants to play!';
    }
  }

  String get animationName => 'puppy_$name';
}

enum ScreenTimeImpact {
  positive,
  neutral,
  negative;

  String get displayName {
    switch (this) {
      case ScreenTimeImpact.positive: return 'Great Job!';
      case ScreenTimeImpact.neutral: return 'Keep Going';
      case ScreenTimeImpact.negative: return 'Too Much Screen Time';
    }
  }

  String get description {
    switch (this) {
      case ScreenTimeImpact.positive: return 'Your healthy screen time habits are making your puppy happy!';
      case ScreenTimeImpact.neutral: return 'Your screen time is okay, but there\'s room for improvement.';
      case ScreenTimeImpact.negative: return 'Excessive screen time is making your puppy sad. Try to reduce usage.';
    }
  }
}

enum PuppyAnimationType {
  idle,
  happy,
  eating,
  playing,
  sleeping,
  tailWag,
  transition,
  trick,
  reaction;

  static PuppyAnimationType getTrick(TrickType trickType) {
    return PuppyAnimationType.trick;
  }

  @override
  String toString() {
    switch (this) {
      case PuppyAnimationType.idle: return 'idle';
      case PuppyAnimationType.happy: return 'happy';
      case PuppyAnimationType.eating: return 'eating';
      case PuppyAnimationType.playing: return 'playing';
      case PuppyAnimationType.sleeping: return 'sleeping';
      case PuppyAnimationType.tailWag: return 'tailWag';
      case PuppyAnimationType.transition: return 'transition';
      case PuppyAnimationType.trick: return 'trick';
      case PuppyAnimationType.reaction: return 'reaction';
    }
  }
}

enum AnimationTempo {
  idle,      // 1 Hz (slow breathing)
  normal,    // Standard speed
  victory,   // 2 Hz
  negative,  // Half-speed for sadness
  excited;   // Fast movements
}

enum TrickType {
  spin,
  highFive,
  roll,
  jump,
  dance,
  bow;

  String get displayName {
    switch (this) {
      case TrickType.spin: return 'Spin';
      case TrickType.highFive: return 'High Five';
      case TrickType.roll: return 'Roll Over';
      case TrickType.jump: return 'Jump';
      case TrickType.dance: return 'Dance';
      case TrickType.bow: return 'Bow';
    }
  }

  int get difficulty {
    switch (this) {
      case TrickType.spin:
      case TrickType.bow: return 1;
      case TrickType.jump:
      case TrickType.highFive: return 2;
      case TrickType.roll:
      case TrickType.dance: return 3;
    }
  }
}

enum ReactionType {
  kibbleDrop,
  toyShatter,
  celebration,
  disappointment,
  surprise,
  contentment;
}

enum AllowanceStatus {
  withinLimits,
  approaching,
  exceeded;

  String get message {
    switch (this) {
      case AllowanceStatus.withinLimits: return 'Great job! You\'re managing your screen time well!';
      case AllowanceStatus.approaching: return 'Watch out! You\'re getting close to your limit.';
      case AllowanceStatus.exceeded: return 'Oh no! You\'ve exceeded your daily allowance.';
    }
  }
}

enum Achievement {
  firstStreak,
  weekStreak,
  trickMaster,
  trustedFriend,
  monthStreak,
  perfectWeek;

  String get displayName {
    switch (this) {
      case Achievement.firstStreak: return 'First Streak';
      case Achievement.weekStreak: return 'Week Warrior';
      case Achievement.trickMaster: return 'Trick Master';
      case Achievement.trustedFriend: return 'Trusted Friend';
      case Achievement.monthStreak: return 'Month Master';
      case Achievement.perfectWeek: return 'Perfect Week';
    }
  }

  String get description {
    switch (this) {
      case Achievement.firstStreak: return 'Maintained a 3-day streak!';
      case Achievement.weekStreak: return 'Completed a full week of healthy habits!';
      case Achievement.trickMaster: return 'Taught your puppy 3 different tricks!';
      case Achievement.trustedFriend: return 'Built maximum trust with your puppy!';
      case Achievement.monthStreak: return 'Incredible! A full month of consistency!';
      case Achievement.perfectWeek: return 'A perfect week with no allowance violations!';
    }
  }

  String get icon {
    switch (this) {
      case Achievement.firstStreak: return 'flame';
      case Achievement.weekStreak: return 'star_circle';
      case Achievement.trickMaster: return 'graduation_cap';
      case Achievement.trustedFriend: return 'heart_circle';
      case Achievement.monthStreak: return 'crown';
      case Achievement.perfectWeek: return 'diamond';
    }
  }
}

// MARK: - Supporting Classes

class StreakReward {
  final double happiness;
  final double trust;
  final int chewToys;

  const StreakReward({
    required this.happiness,
    required this.trust,
    required this.chewToys,
  });
}

class ScreenTimeData {
  final Duration dailyUsage;
  final Duration weeklyAverage;
  final Map<String, Duration> appUsage;
  final DateTime date;

  const ScreenTimeData({
    required this.dailyUsage,
    required this.weeklyAverage,
    required this.appUsage,
    required this.date,
  });
} 