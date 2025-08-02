import 'package:flutter/material.dart';
import 'package:puppy_time/utils/theme.dart';
import 'package:puppy_time/models/puppy_state.dart';

class BrainRotAllowanceBar extends StatefulWidget {
  final Duration usedAllowance;
  final Duration totalAllowance;
  final int availableChewToys;

  const BrainRotAllowanceBar({
    super.key,
    required this.usedAllowance,
    required this.totalAllowance,
    required this.availableChewToys,
  });

  @override
  State<BrainRotAllowanceBar> createState() => _BrainRotAllowanceBarState();
}

class _BrainRotAllowanceBarState extends State<BrainRotAllowanceBar>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _shakeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shakeAnimation;
  
  bool _showTooltip = false;
  String _tooltipText = '';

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
    
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _shakeAnimation = Tween<double>(
      begin: -5.0,
      end: 5.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final usagePercentage = widget.usedAllowance.inSeconds / widget.totalAllowance.inSeconds;
    final allowanceStatus = _getAllowanceStatus(usagePercentage);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.getAllowanceStatusColor(allowanceStatus),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Brain Rot Allowance',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.getAllowanceStatusColor(allowanceStatus),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  allowanceStatus.name.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Progress bar
          Stack(
            children: [
              // Background
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              
              // Progress
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                height: 8,
                width: MediaQuery.of(context).size.width * 0.8 * usagePercentage.clamp(0.0, 1.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _getProgressColors(usagePercentage),
                  ),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.getAllowanceStatusColor(allowanceStatus).withOpacity(0.5),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              
              // Threshold markers
              ..._buildThresholdMarkers(),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Chew toys
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chew Toys Remaining:',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
              Row(
                children: _buildChewToys(),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          // Usage info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Used: ${_formatDuration(widget.usedAllowance)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
              Text(
                'Remaining: ${_formatDuration(widget.totalAllowance - widget.usedAllowance)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          
          // Tooltip
          if (_showTooltip)
            Positioned(
              top: -40,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _tooltipText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildThresholdMarkers() {
    final markers = <Widget>[];
    final width = MediaQuery.of(context).size.width * 0.8;
    
    // 80% marker
    markers.add(
      Positioned(
        left: width * 0.8 - 1,
        child: Container(
          width: 2,
          height: 8,
          color: AppTheme.warningOrange,
        ),
      ),
    );
    
    // 100% marker
    markers.add(
      Positioned(
        left: width - 1,
        child: Container(
          width: 2,
          height: 8,
          color: AppTheme.errorRed,
        ),
      ),
    );
    
    return markers;
  }

  List<Widget> _buildChewToys() {
    final chewToys = <Widget>[];
    final maxChewToys = 4;
    
    for (int i = 0; i < maxChewToys; i++) {
      final isAvailable = i < widget.availableChewToys;
      chewToys.add(
        GestureDetector(
          onTap: () => _showChewToyTooltip(i, isAvailable),
          child: AnimatedBuilder(
            animation: isAvailable ? _pulseAnimation : _shakeAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: isAvailable ? _pulseAnimation.value : 1.0,
                child: Transform.translate(
                  offset: isAvailable ? Offset.zero : Offset(_shakeAnimation.value, 0),
                  child: Container(
                    margin: const EdgeInsets.only(right: 4),
                    child: Icon(
                      Icons.pets,
                      color: isAvailable ? AppTheme.primaryYellow : Colors.grey,
                      size: 20,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }
    
    return chewToys;
  }

  void _showChewToyTooltip(int index, bool isAvailable) {
    setState(() {
      _tooltipText = isAvailable 
          ? 'Chew toy ${index + 1} - Tap to use for extra time!'
          : 'Chew toy ${index + 1} - Used up!';
      _showTooltip = true;
    });
    
    if (!isAvailable) {
      _shakeController.reset();
      _shakeController.forward();
    }
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showTooltip = false;
        });
      }
    });
  }

  AllowanceStatus _getAllowanceStatus(double usagePercentage) {
    if (usagePercentage <= 0.8) {
      return AllowanceStatus.withinLimits;
    } else if (usagePercentage <= 1.0) {
      return AllowanceStatus.approaching;
    } else {
      return AllowanceStatus.exceeded;
    }
  }

  List<Color> _getProgressColors(double usagePercentage) {
    if (usagePercentage <= 0.8) {
      return [AppTheme.successGreen, AppTheme.primaryGreen];
    } else if (usagePercentage <= 1.0) {
      return [AppTheme.warningOrange, AppTheme.accentOrange];
    } else {
      return [AppTheme.errorRed, Colors.red.shade700];
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) {
      return '0m';
    }
    
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
} 