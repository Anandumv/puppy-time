import 'package:flutter/material.dart';
import 'package:puppy_time/models/puppy_state.dart';
import 'package:puppy_time/services/local_storage_service.dart';
import 'package:puppy_time/services/haptic_service.dart';

class PuppyProvider extends ChangeNotifier {
  PuppyState _puppyState = PuppyState();
  bool _isAnimating = false;
  String _currentAnimation = '';
  bool _showInteractionButton = true;
  DateTime? _lastInteractionTime;
  String _puppyMessage = '';
  bool _isLoading = false;
  String? _error;

  // Getters
  PuppyState get puppyState => _puppyState;
  bool get isAnimating => _isAnimating;
  String get currentAnimation => _currentAnimation;
  bool get showInteractionButton => _showInteractionButton;
  DateTime? get lastInteractionTime => _lastInteractionTime;
  String get puppyMessage => _puppyMessage;
  bool get isLoading => _isLoading;
  String? get error => _error;

  PuppyProvider() {
    _loadPuppyState();
    _startAnimationCycle();
  }

  /// Load puppy state from storage
  Future<void> _loadPuppyState() async {
    _isLoading = true;
    notifyListeners();

    try {
      final savedState = await LocalStorageService.getPuppyState();
      if (savedState != null) {
        _puppyState = savedState;
        _updatePuppyMessage();
        _triggerIdleAnimation();
      }
    } catch (e) {
      _error = 'Failed to load puppy state: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Save puppy state to storage
  Future<void> _savePuppyState() async {
    try {
      await LocalStorageService.savePuppyState(_puppyState);
    } catch (e) {
      _error = 'Failed to save puppy state: $e';
      notifyListeners();
    }
  }

  /// Feed the puppy
  Future<void> feedPuppy() async {
    if (!_canInteractWithPuppy()) return;

    _puppyState.feed();
    _lastInteractionTime = DateTime.now();

    _updatePuppyMessage();
    _triggerFeedAnimation();
    await _savePuppyState();
    _scheduleNextReminder();

    // Haptic feedback
    HapticService.triggerFeedback(FeedbackType.kibbleDrop, intensity: 2);

    notifyListeners();
  }

  /// Play with the puppy
  Future<void> playWithPuppy() async {
    if (!_canInteractWithPuppy()) return;

    _puppyState.play();
    _lastInteractionTime = DateTime.now();

    _updatePuppyMessage();
    _triggerPlayAnimation();
    await _savePuppyState();
    _scheduleNextReminder();

    // Haptic feedback
    HapticService.triggerFeedback(FeedbackType.celebration, intensity: 3);

    notifyListeners();
  }

  /// Perform a trick with the puppy
  Future<void> performTrick(TrickType trick) async {
    if (_puppyState.playfulness > 30.0 && _puppyState.energy > 20.0) {
      _puppyState.performTrick(trick);
      _lastInteractionTime = DateTime.now();

      _updatePuppyMessage();
      _triggerTrickAnimation(trick);
      await _savePuppyState();

      // Haptic feedback
      HapticService.triggerFeedback(FeedbackType.celebration, intensity: 4);

      notifyListeners();
    }
  }

  /// Update puppy state based on screen time data
  Future<void> updateFromScreenTime(ScreenTimeData screenTimeData) async {
    final previousEmotion = _puppyState.emotion;

    _puppyState.updateFromScreenTime(screenTimeData);

    // Trigger appropriate animation if emotion changed
    if (_puppyState.emotion != previousEmotion) {
      _triggerEmotionChangeAnimation(previousEmotion, _puppyState.emotion);
    }

    _updatePuppyMessage();
    await _savePuppyState();

    // Send notification if puppy needs attention
    if (_puppyState.emotion == PuppyEmotion.sad || _puppyState.emotion == PuppyEmotion.sick) {
      // TODO: Implement notification service
    }

    notifyListeners();
  }

  /// Update allowance usage
  Future<void> updateAllowanceUsage(Duration newUsage) async {
    final status = _puppyState.updateAllowanceUsage(newUsage);
    
    // Trigger appropriate feedback based on status
    switch (status) {
      case AllowanceStatus.withinLimits:
        HapticService.triggerFeedback(FeedbackType.celebration, intensity: 1);
        break;
      case AllowanceStatus.approaching:
        HapticService.triggerFeedback(FeedbackType.disappointment, intensity: 1);
        break;
      case AllowanceStatus.exceeded:
        HapticService.triggerFeedback(FeedbackType.toyShatter, intensity: 2);
        break;
    }

    await _savePuppyState();
    notifyListeners();
  }

  /// Update streak count
  Future<void> updateStreak(bool metGoal) async {
    _puppyState.updateStreak(metGoal);
    await _savePuppyState();
    notifyListeners();
  }

  /// Check if can interact with puppy
  bool _canInteractWithPuppy() {
    if (_lastInteractionTime == null) return true;

    // Allow interaction every 30 minutes
    final timeSinceLastInteraction = DateTime.now().difference(_lastInteractionTime!);
    return timeSinceLastInteraction.inMinutes > 30;
  }

  /// Update puppy message based on current emotion
  void _updatePuppyMessage() {
    switch (_puppyState.emotion) {
      case PuppyEmotion.happy:
        _puppyMessage = _getHappyMessage();
        break;
      case PuppyEmotion.sad:
        _puppyMessage = _getSadMessage();
        break;
      case PuppyEmotion.sleepy:
        _puppyMessage = _getSleepyMessage();
        break;
      case PuppyEmotion.sick:
        _puppyMessage = _getSickMessage();
        break;
      case PuppyEmotion.playful:
        _puppyMessage = _getPlayfulMessage();
        break;
    }
  }

  String _getHappyMessage() {
    final messages = [
      'I\'m so happy! Thanks for taking good care of me! 🐕',
      'Woof! Your screen time habits are making me proud!',
      'Life is great when we balance screen time together!',
      'I love spending quality time with you! 💖'
    ];
    return messages[DateTime.now().millisecondsSinceEpoch % messages.length];
  }

  String _getSadMessage() {
    final messages = [
      'I\'m feeling a bit down... Maybe we could play together? 🥺',
      'Too much screen time is making me sad...',
      'I miss when we spent more time together!',
      'Could you take a break and play with me?'
    ];
    return messages[DateTime.now().millisecondsSinceEpoch % messages.length];
  }

  String _getSleepyMessage() {
    final messages = [
      'I\'m getting sleepy... Time for a digital sunset? 😴',
      'Yawn... Maybe it\'s time to put the devices away?',
      'I need some rest, and so do you!',
      'Let\'s both take a break and recharge! 💤'
    ];
    return messages[DateTime.now().millisecondsSinceEpoch % messages.length];
  }

  String _getSickMessage() {
    final messages = [
      'I\'m not feeling well... Too much screen time hurts! 🤒',
      'Excessive screen time is making me sick...',
      'I need you to reduce screen time to feel better!',
      'Please help me get healthy again!'
    ];
    return messages[DateTime.now().millisecondsSinceEpoch % messages.length];
  }

  String _getPlayfulMessage() {
    final messages = [
      'I\'m full of energy! Let\'s play together! 🎾',
      'Woof woof! I want to play and have fun!',
      'Your great screen time habits give me so much energy!',
      'Let\'s celebrate your healthy digital habits!'
    ];
    return messages[DateTime.now().millisecondsSinceEpoch % messages.length];
  }

  /// Start animation cycle
  void _startAnimationCycle() {
    _triggerIdleAnimation();

    // Periodic idle animation
    Future.delayed(const Duration(seconds: 5), () {
      if (!_isAnimating) {
        _triggerIdleAnimation();
      }
    });
  }

  /// Trigger idle animation
  void _triggerIdleAnimation() {
    final idleAnimations = _getIdleAnimationsForEmotion();
    _currentAnimation = idleAnimations[DateTime.now().millisecondsSinceEpoch % idleAnimations.length];
    _startAnimation();
  }

  /// Trigger feed animation
  void _triggerFeedAnimation() {
    _currentAnimation = 'feed_${_puppyState.emotion.name}';
    _startAnimation();

    // Return to idle after animation
    Future.delayed(const Duration(seconds: 2), () {
      _triggerIdleAnimation();
    });
  }

  /// Trigger play animation
  void _triggerPlayAnimation() {
    _currentAnimation = 'play_${_puppyState.emotion.name}';
    _startAnimation();

    // Return to idle after animation
    Future.delayed(const Duration(seconds: 2), () {
      _triggerIdleAnimation();
    });
  }

  /// Trigger trick animation
  void _triggerTrickAnimation(TrickType trick) {
    _currentAnimation = 'trick_${trick.name}';
    _startAnimation();

    // Return to idle after animation
    Future.delayed(const Duration(seconds: 2), () {
      _triggerIdleAnimation();
    });
  }

  /// Trigger emotion change animation
  void _triggerEmotionChangeAnimation(PuppyEmotion fromEmotion, PuppyEmotion toEmotion) {
    _currentAnimation = 'transition_${fromEmotion.name}_to_${toEmotion.name}';
    _startAnimation();

    // Return to new emotion idle after animation
    Future.delayed(const Duration(seconds: 1), () {
      _triggerIdleAnimation();
    });
  }

  /// Start animation
  void _startAnimation() {
    _isAnimating = true;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 500), () {
      _isAnimating = false;
      notifyListeners();
    });
  }

  /// Get idle animations for current emotion
  List<String> _getIdleAnimationsForEmotion() {
    switch (_puppyState.emotion) {
      case PuppyEmotion.happy:
        return ['idle_happy', 'tail_wag', 'happy_bounce'];
      case PuppyEmotion.sad:
        return ['idle_sad', 'sad_sit', 'look_down'];
      case PuppyEmotion.sleepy:
        return ['idle_sleepy', 'yawn', 'sleepy_sit'];
      case PuppyEmotion.sick:
        return ['idle_sick', 'sick_lie', 'weak_movement'];
      case PuppyEmotion.playful:
        return ['idle_playful', 'jump', 'spin', 'play_bow'];
    }
  }

  /// Schedule next care reminder
  void _scheduleNextReminder() {
    // TODO: Implement notification scheduling
    final hoursUntilNextCare = switch (_puppyState.emotion) {
      PuppyEmotion.happy || PuppyEmotion.playful => 4.0,
      PuppyEmotion.sad => 2.0,
      PuppyEmotion.sick => 1.0,
      PuppyEmotion.sleepy => 6.0,
    };

    // Schedule notification for hoursUntilNextCare hours from now
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset puppy state (for testing)
  Future<void> resetPuppyState() async {
    _puppyState = PuppyState();
    _updatePuppyMessage();
    await _savePuppyState();
    notifyListeners();
  }
}

 