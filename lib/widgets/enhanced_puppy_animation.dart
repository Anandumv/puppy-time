import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:puppy_time/models/puppy_state.dart';
import 'package:puppy_time/utils/theme.dart';

class EnhancedPuppyAnimation extends StatefulWidget {
  final PuppyState puppyState;
  final String currentAnimation;
  final bool isAnimating;

  const EnhancedPuppyAnimation({
    super.key,
    required this.puppyState,
    required this.currentAnimation,
    required this.isAnimating,
  });

  @override
  State<EnhancedPuppyAnimation> createState() => _EnhancedPuppyAnimationState();
}

class _EnhancedPuppyAnimationState extends State<EnhancedPuppyAnimation>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _microExpressionController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _rotationAnimation;
  
  String _currentAnimationAsset = '';
  bool _showMicroExpression = false;
  String _currentMicroExpression = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startMicroExpressionCycle();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _microExpressionController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: -0.1,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _updateAnimation();
  }

  @override
  void didUpdateWidget(EnhancedPuppyAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentAnimation != widget.currentAnimation ||
        oldWidget.puppyState.emotion != widget.puppyState.emotion) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    _currentAnimationAsset = _getAnimationAsset();
    _animationController.reset();
    _animationController.forward();
  }

  String _getAnimationAsset() {
    // In a real app, you would have actual Lottie files
    // For now, we'll use a placeholder approach
    switch (widget.puppyState.emotion) {
      case PuppyEmotion.happy:
        return 'assets/animations/puppy_happy.json';
      case PuppyEmotion.sad:
        return 'assets/animations/puppy_sad.json';
      case PuppyEmotion.sleepy:
        return 'assets/animations/puppy_sleepy.json';
      case PuppyEmotion.sick:
        return 'assets/animations/puppy_sick.json';
      case PuppyEmotion.playful:
        return 'assets/animations/puppy_playful.json';
    }
  }

  void _startMicroExpressionCycle() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _triggerRandomMicroExpression();
        _startMicroExpressionCycle();
      }
    });
  }

  void _triggerRandomMicroExpression() {
    final microExpressions = ['blink', 'tail_wag', 'ear_wiggle', 'head_tilt'];
    final randomExpression = microExpressions[DateTime.now().millisecondsSinceEpoch % microExpressions.length];
    
    setState(() {
      _currentMicroExpression = randomExpression;
      _showMicroExpression = true;
    });
    
    _microExpressionController.reset();
    _microExpressionController.forward();
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _showMicroExpression = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _microExpressionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Main puppy animation
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: 0.8 + (_bounceAnimation.value * 0.2),
              child: Transform.rotate(
                angle: _rotationAnimation.value,
                child: _buildPuppyWidget(),
              ),
            );
          },
        ),
        
        // Micro expressions overlay
        if (_showMicroExpression)
          AnimatedBuilder(
            animation: _microExpressionController,
            builder: (context, child) {
              return Opacity(
                opacity: _microExpressionController.value,
                child: _buildMicroExpression(),
              );
            },
          ),
        
        // Emotion indicator
        Positioned(
          top: -20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.getEmotionColor(widget.puppyState.emotion),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.puppyState.emotion.displayName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        
        // Animation status indicator
        if (widget.isAnimating)
          Positioned(
            bottom: -20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Animating...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPuppyWidget() {
    // Placeholder puppy widget - in a real app, this would be a Lottie animation
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            _getPuppyColor(),
            _getPuppyColor().withOpacity(0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: _getPuppyColor().withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Puppy face
          Icon(
            _getPuppyIcon(),
            size: 60,
            color: Colors.white,
          ),
          
          // Eyes
          Positioned(
            top: 25,
            left: 25,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            top: 25,
            right: 25,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
          
          // Nose
          Positioned(
            bottom: 35,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.black,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMicroExpression() {
    switch (_currentMicroExpression) {
      case 'blink':
        return _buildBlinkEffect();
      case 'tail_wag':
        return _buildTailWagEffect();
      case 'ear_wiggle':
        return _buildEarWiggleEffect();
      case 'head_tilt':
        return _buildHeadTiltEffect();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBlinkEffect() {
    return Positioned(
      top: 25,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 2,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
          const SizedBox(width: 40),
          Container(
            width: 8,
            height: 2,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTailWagEffect() {
    return Positioned(
      right: -10,
      bottom: 20,
      child: Transform.rotate(
        angle: _microExpressionController.value * 0.5,
        child: Container(
          width: 20,
          height: 4,
          decoration: BoxDecoration(
            color: _getPuppyColor(),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildEarWiggleEffect() {
    return Positioned(
      top: -5,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.rotate(
            angle: _microExpressionController.value * 0.3,
            child: Container(
              width: 12,
              height: 8,
              decoration: BoxDecoration(
                color: _getPuppyColor(),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(width: 80),
          Transform.rotate(
            angle: -_microExpressionController.value * 0.3,
            child: Container(
              width: 12,
              height: 8,
              decoration: BoxDecoration(
                color: _getPuppyColor(),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeadTiltEffect() {
    return Transform.rotate(
      angle: _microExpressionController.value * 0.2,
      child: const SizedBox.shrink(),
    );
  }

  Color _getPuppyColor() {
    switch (widget.puppyState.emotion) {
      case PuppyEmotion.happy:
        return AppTheme.successGreen;
      case PuppyEmotion.sad:
        return AppTheme.errorRed;
      case PuppyEmotion.sleepy:
        return AppTheme.accentIndigo;
      case PuppyEmotion.sick:
        return AppTheme.errorRed;
      case PuppyEmotion.playful:
        return AppTheme.primaryYellow;
    }
  }

  IconData _getPuppyIcon() {
    switch (widget.puppyState.emotion) {
      case PuppyEmotion.happy:
        return Icons.pets;
      case PuppyEmotion.sad:
        return Icons.sentiment_dissatisfied;
      case PuppyEmotion.sleepy:
        return Icons.bedtime;
      case PuppyEmotion.sick:
        return Icons.sick;
      case PuppyEmotion.playful:
        return Icons.sports_esports;
    }
  }
} 