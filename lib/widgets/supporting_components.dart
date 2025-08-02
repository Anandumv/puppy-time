import 'package:flutter/material.dart';
import 'package:puppy_time/models/puppy_state.dart';
import 'package:puppy_time/utils/theme.dart';

class ScreenTimeImpactIndicator extends StatelessWidget {
  final ScreenTimeImpact impact;

  const ScreenTimeImpactIndicator({
    super.key,
    required this.impact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.getScreenTimeImpactColor(impact).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getScreenTimeImpactColor(impact),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getImpactIcon(),
            color: AppTheme.getScreenTimeImpactColor(impact),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  impact.displayName,
                  style: TextStyle(
                    color: AppTheme.getScreenTimeImpactColor(impact),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  impact.description,
                  style: const TextStyle(
                    color: AppTheme.textSecondaryDark,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getImpactIcon() {
    switch (impact) {
      case ScreenTimeImpact.positive:
        return Icons.trending_up;
      case ScreenTimeImpact.neutral:
        return Icons.trending_flat;
      case ScreenTimeImpact.negative:
        return Icons.trending_down;
    }
  }
}

class DailyProgressIndicator extends StatelessWidget {
  final Duration dailyUsage;
  final Duration dailyGoal;

  const DailyProgressIndicator({
    super.key,
    required this.dailyUsage,
    required this.dailyGoal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = dailyUsage.inMinutes / dailyGoal.inMinutes;
    final status = _getProgressStatus(progress);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getAllowanceStatusColor(status),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Progress',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppTheme.textPrimaryDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(
                  color: AppTheme.getAllowanceStatusColor(status),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.grey.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
              AppTheme.getAllowanceStatusColor(status),
            ),
            minHeight: 6,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Used: ${_formatDuration(dailyUsage)}',
                style: const TextStyle(
                  color: AppTheme.textSecondaryDark,
                  fontSize: 12,
                ),
              ),
              Text(
                'Goal: ${_formatDuration(dailyGoal)}',
                style: const TextStyle(
                  color: AppTheme.textSecondaryDark,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  AllowanceStatus _getProgressStatus(double progress) {
    if (progress <= 0.8) {
      return AllowanceStatus.withinLimits;
    } else if (progress <= 1.0) {
      return AllowanceStatus.approaching;
    } else {
      return AllowanceStatus.exceeded;
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
}

class MissionCompletionIndicator extends StatelessWidget {
  final int completedMissions;
  final int totalMissions;

  const MissionCompletionIndicator({
    super.key,
    required this.completedMissions,
    required this.totalMissions,
  });

  @override
  Widget build(BuildContext context) {
    final completionRate = totalMissions > 0 ? completedMissions / totalMissions : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryPink.withOpacity(0.1),
            AppTheme.primaryPurple.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryPink.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryPink,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.emoji_events,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mission Progress',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$completedMissions of $totalMissions completed',
                  style: const TextStyle(
                    color: AppTheme.textSecondaryDark,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${(completionRate * 100).toInt()}%',
            style: TextStyle(
              color: AppTheme.primaryPink,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class EnhancedStatCard extends StatefulWidget {
  final String title;
  final int value;
  final int maxValue;
  final IconData icon;
  final Color color;
  final String trend;

  const EnhancedStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.maxValue,
    required this.icon,
    required this.color,
    required this.trend,
  });

  @override
  State<EnhancedStatCard> createState() => _EnhancedStatCardState();
}

class _EnhancedStatCardState extends State<EnhancedStatCard>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _shimmerController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
    
    _pulseController.repeat(reverse: true);
    _shimmerController.repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.value / widget.maxValue;
    
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.color.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      widget.icon,
                      color: widget.color,
                      size: 20,
                    ),
                    _buildTrendIcon(),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.textSecondaryDark,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.value}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.textPrimaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Container(
                      height: 4,
                      width: (MediaQuery.of(context).size.width * 0.35) * progress,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            widget.color,
                            widget.color.withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    // Shimmer effect
                    AnimatedBuilder(
                      animation: _shimmerAnimation,
                      builder: (context, child) {
                        return Positioned(
                          left: (MediaQuery.of(context).size.width * 0.35) * progress * _shimmerAnimation.value,
                          child: Container(
                            width: 20,
                            height: 4,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withOpacity(0.5),
                                  Colors.transparent,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrendIcon() {
    IconData icon;
    Color color;
    
    switch (widget.trend) {
      case 'up':
        icon = Icons.trending_up;
        color = AppTheme.successGreen;
        break;
      case 'down':
        icon = Icons.trending_down;
        color = AppTheme.errorRed;
        break;
      case 'stable':
        icon = Icons.trending_flat;
        color = AppTheme.warningOrange;
        break;
      default:
        icon = Icons.trending_flat;
        color = AppTheme.warningOrange;
        break;
    }
    
    return Icon(
      icon,
      color: color,
      size: 16,
    );
  }
}

class QuickActionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final double progress;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.progress,
    required this.onTap,
  });

  @override
  State<QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends State<QuickActionCard>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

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
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) {
        _scaleController.reverse();
        widget.onTap();
      },
      onTapCancel: () => _scaleController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryPink.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        widget.icon,
                        color: AppTheme.primaryPink,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.textPrimaryDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      color: AppTheme.textSecondaryDark,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: widget.progress.clamp(0.0, 1.0),
                    backgroundColor: Colors.grey.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryPink),
                    minHeight: 4,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class EnhancedMissionCard extends StatefulWidget {
  final String title;
  final String description;
  final int reward;
  final bool isCompleted;
  final double progress;
  final VoidCallback onTap;

  const EnhancedMissionCard({
    super.key,
    required this.title,
    required this.description,
    required this.reward,
    required this.isCompleted,
    required this.progress,
    required this.onTap,
  });

  @override
  State<EnhancedMissionCard> createState() => _EnhancedMissionCardState();
}

class _EnhancedMissionCardState extends State<EnhancedMissionCard>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
            if (widget.progress > 0.0 && !widget.isCompleted) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (widget.isCompleted ? Colors.green : Colors.orange).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: (widget.isCompleted ? Colors.green : Colors.orange).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      color: widget.isCompleted ? Colors.green : Colors.orange,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.textPrimaryDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.description,
                          style: const TextStyle(
                            color: AppTheme.textSecondaryDark,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: widget.progress,
                                backgroundColor: Colors.grey.withOpacity(0.3),
                                valueColor: AlwaysStoppedAnimation<Color>(widget.isCompleted ? Colors.green : Colors.orange),
                                minHeight: 4,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${widget.reward}',
                              style: TextStyle(
                                color: AppTheme.primaryYellow,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const Icon(
                              Icons.pets,
                              color: AppTheme.primaryYellow,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.isCompleted ? Colors.green : Colors.orange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.isCompleted ? 'Completed' : 'In Progress',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class TrickBadge extends StatefulWidget {
  final TrickType trick;
  final bool isMastered;
  final VoidCallback onTap;

  const TrickBadge({
    super.key,
    required this.trick,
    required this.isMastered,
    required this.onTap,
  });

  @override
  State<TrickBadge> createState() => _TrickBadgeState();
}

class _TrickBadgeState extends State<TrickBadge>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _sparkleController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _sparkleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _sparkleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));
    
    _sparkleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _sparkleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_rotationController, _sparkleController]),
        builder: (context, child) {
          return Transform.rotate(
            angle: widget.isMastered ? _rotationAnimation.value * 0.1 : 0.0,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.isMastered
                      ? [AppTheme.primaryYellow, AppTheme.accentOrange]
                      : [Colors.grey.withOpacity(0.3), Colors.grey.withOpacity(0.1)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.isMastered ? AppTheme.primaryYellow : Colors.grey,
                  width: 2,
                ),
                boxShadow: widget.isMastered
                    ? [
                        BoxShadow(
                          color: AppTheme.primaryYellow.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Main content
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getTrickIcon(),
                        color: widget.isMastered ? Colors.white : Colors.grey,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.trick.displayName,
                        style: TextStyle(
                          color: widget.isMastered ? Colors.white : Colors.grey,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (widget.isMastered)
                        const Icon(
                          Icons.star,
                          color: Colors.white,
                          size: 12,
                        ),
                    ],
                  ),
                  
                  // Sparkle effect for mastered tricks
                  if (widget.isMastered)
                    ..._buildSparkles(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getTrickIcon() {
    switch (widget.trick) {
      case TrickType.spin:
        return Icons.rotate_right;
      case TrickType.highFive:
        return Icons.pan_tool;
      case TrickType.roll:
        return Icons.flip;
      case TrickType.jump:
        return Icons.keyboard_arrow_up;
      case TrickType.dance:
        return Icons.music_note;
      case TrickType.bow:
        return Icons.keyboard_arrow_down;
    }
  }

  List<Widget> _buildSparkles() {
    final sparkles = <Widget>[];
    final positions = [
      const Offset(-20, -20),
      const Offset(20, -20),
      const Offset(-20, 20),
      const Offset(20, 20),
    ];
    
    for (int i = 0; i < positions.length; i++) {
      sparkles.add(
        Positioned(
          left: 50 + positions[i].dx,
          top: 50 + positions[i].dy,
          child: AnimatedBuilder(
            animation: _sparkleAnimation,
            builder: (context, child) {
              return Opacity(
                opacity: (0.5 + 0.5 * _sparkleAnimation.value) * (i % 2 == 0 ? 1.0 : 0.7),
                child: const Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 8,
                ),
              );
            },
          ),
        ),
      );
    }
    
    return sparkles;
  }
} 