import 'package:flutter/material.dart';
import 'package:puppy_time/services/haptic_service.dart';
import 'package:puppy_time/utils/theme.dart';

class EnhancedInteractionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool isEnabled;

  const EnhancedInteractionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    this.isEnabled = true,
  });

  @override
  State<EnhancedInteractionButton> createState() => _EnhancedInteractionButtonState();
}

class _EnhancedInteractionButtonState extends State<EnhancedInteractionButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _glowController;
  late AnimationController _rotationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _rotationAnimation;
  
  bool _isPressed = false;
  bool _showFeedback = false;
  String _feedbackText = '';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
    
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _glowController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _onTapDown(),
      onTapUp: (_) => _onTapUp(),
      onTapCancel: () => _onTapCancel(),
      child: AnimatedBuilder(
        animation: Listenable.merge([_scaleController, _glowController, _rotationController]),
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.color,
                      widget.color.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withOpacity(0.3 * _glowAnimation.value),
                      blurRadius: 15 * _glowAnimation.value,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Main button content
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.icon,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    
                    // Feedback overlay
                    if (_showFeedback)
                      Positioned(
                        top: -30,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _feedbackText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    
                    // Disabled overlay
                    if (!widget.isEnabled)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.lock,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _onTapDown() {
    if (!widget.isEnabled) return;
    
    setState(() {
      _isPressed = true;
    });
    
    _scaleController.forward();
    HapticService.lightImpact();
  }

  void _onTapUp() {
    if (!widget.isEnabled) return;
    
    setState(() {
      _isPressed = false;
    });
    
    _scaleController.reverse();
    _glowController.forward();
    _rotationController.forward();
    
    // Trigger haptic feedback
    HapticService.triggerFeedback(FeedbackType.celebration, intensity: 2);
    
    // Show feedback
    _showInteractionFeedback();
    
    // Execute onTap
    widget.onTap();
    
    // Reset animations
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _glowController.reverse();
        _rotationController.reverse();
      }
    });
  }

  void _onTapCancel() {
    if (!widget.isEnabled) return;
    
    setState(() {
      _isPressed = false;
    });
    
    _scaleController.reverse();
  }

  void _showInteractionFeedback() {
    final feedbackTexts = {
      Icons.restaurant: ['Yum!', 'Delicious!', 'Nom nom!'],
      Icons.sports_esports: ['Woof!', 'Fun!', 'Play time!'],
    };
    
    final texts = feedbackTexts[widget.icon] ?? ['Great!', 'Awesome!', 'Nice!'];
    final randomText = texts[DateTime.now().millisecondsSinceEpoch % texts.length];
    
    setState(() {
      _feedbackText = randomText;
      _showFeedback = true;
    });
    
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _showFeedback = false;
        });
      }
    });
  }
} 