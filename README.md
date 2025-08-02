# 🐕 PuppyTime - Flutter Digital Wellness App

A beautiful, fluid, and expressive digital wellness app featuring a virtual puppy companion that responds to your screen-time habits. Built with Flutter, this app provides an engaging way to maintain healthy digital habits through gamification and emotional connection.

## ✨ Features

### 🎯 **Enhanced Animation System**
- **Fluid Puppy Animations**: Smooth, expressive animations with micro-expressions and emotion transitions
- **Lottie Integration**: Vector-based animations for crisp, scalable graphics
- **Micro-Expressions**: Random blinking, head tilts, ear wiggles, and tail wags
- **Emotion-Based Visuals**: Puppy appearance changes based on screen time impact

### 🧠 **Brain Rot Allowance System**
- **Visual Chew Toy Metaphor**: Screen time allowance represented as chew toys
- **Progressive Warnings**: Color-coded status indicators (green → orange → red)
- **Interactive Elements**: Tap toys for tooltips and feedback
- **Real-Time Updates**: Immediate visual feedback for usage changes

### 🎮 **Enhanced Interactivity**
- **Haptic Feedback**: Micro-haptics for all interactions with different intensities
- **Visual Feedback**: Particle systems, celebration bursts, disappointment effects
- **Smooth Transitions**: 0.8s ease-in-out emotion changes with overlay transitions
- **Physics-Based Animations**: Realistic kibble drops and toy shattering

### 📊 **Advanced Stats & Progress**
- **Enhanced Stat Cards**: Animated progress bars with shimmer effects and trend indicators
- **Screen-Time Impact**: Visual indicators showing how usage affects the puppy
- **Streak Rewards**: Consecutive day tracking with bonus rewards
- **Mission System**: Daily, weekly, and achievement-based missions

### 🏆 **Achievement & Reward System**
- **Trick Mastery**: Learn and perform tricks with your puppy
- **Streak Rewards**: Unlock new features based on consistency
- **Kibble Economy**: Earn and spend kibble on interactions
- **Achievement Badges**: Unlock achievements for milestones

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Android device or emulator (API level 21+)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/puppy-time-flutter.git
   cd puppy-time-flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Configuration

1. **Android Permissions**: Add the following to `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" />
   <uses-permission android:name="android.permission.VIBRATE" />
   ```

2. **Firebase Setup** (optional): For cloud sync features:
   - Create a Firebase project
   - Add `google-services.json` to `android/app/`
   - Configure Firebase in the project

## 🏗️ Architecture

### **State Management**
- **Provider Pattern**: Centralized state management with ChangeNotifier
- **PuppyProvider**: Manages puppy state, animations, and interactions
- **ScreenTimeProvider**: Handles screen time data and permissions
- **RewardsProvider**: Manages achievements, missions, and rewards

### **Core Components**

#### **Models**
- `PuppyState`: Comprehensive puppy state with emotions, stats, and animations
- `ScreenTimeData`: Screen time usage data and analytics
- `Mission`: Mission system with progress tracking

#### **Providers**
- `PuppyProvider`: Puppy state management and interactions
- `ScreenTimeProvider`: Screen time tracking and permissions
- `RewardsProvider`: Achievement and reward system

#### **Services**
- `LocalStorageService`: Data persistence using SharedPreferences
- `HapticService`: Haptic feedback with custom patterns
- `ScreenTimeService`: Android usage stats integration

#### **Widgets**
- `EnhancedPuppyAnimation`: Main puppy animation with micro-expressions
- `BrainRotAllowanceBar`: Screen time allowance visualization
- `EnhancedInteractionButton`: Interactive buttons with haptic feedback
- `EnhancedStatCard`: Animated stat cards with trends
- `TrickBadge`: Interactive trick badges with sparkle effects

### **Animation System**
- **Lottie Integration**: Vector animations for smooth, scalable graphics
- **Micro-Expressions**: Random subtle animations every 3 seconds
- **Emotion Transitions**: Smooth transitions between emotional states
- **Physics-Based Feedback**: Realistic particle effects and animations

## 🎨 Design System

### **Color Palette**
- **Primary Colors**: Pink (#FF6B9D), Blue (#6B9DFF), Yellow (#FFD93D)
- **Status Colors**: Green (#4CAF50), Orange (#FF9800), Red (#F44336)
- **Background**: Dark theme with gradient backgrounds

### **Typography**
- **Font Family**: Poppins (Regular, Medium, SemiBold, Bold)
- **Hierarchy**: Display, Headline, Title, Body, Label variants

### **Components**
- **Cards**: Rounded corners (16px), subtle shadows, gradient borders
- **Buttons**: Rounded corners (12px), haptic feedback, micro-animations
- **Progress Bars**: Shimmer effects, gradient fills, threshold markers

## 📱 Features in Detail

### **Puppy Emotions**
1. **Happy**: Content and healthy - green color scheme
2. **Sad**: Needs attention - red color scheme
3. **Sleepy**: Tired and needs rest - indigo color scheme
4. **Sick**: Unwell due to excessive screen time - red color scheme
5. **Playful**: Energetic and wants to play - yellow color scheme

### **Screen Time Integration**
- **Real-Time Tracking**: Continuous monitoring of app usage
- **Daily Goals**: 2-hour daily limit with visual feedback
- **Weekly Trends**: Progress tracking and trend analysis
- **App Breakdown**: Detailed usage statistics by application

### **Interaction System**
- **Feed Puppy**: Reduces hunger, increases happiness and health
- **Play with Puppy**: Increases happiness and excitement, reduces energy
- **Perform Tricks**: Unlock new tricks based on achievements
- **Haptic Feedback**: Different patterns for different interactions

### **Reward System**
- **Kibble Economy**: Earn kibble through good habits
- **Streak Rewards**: Bonus rewards for consecutive days
- **Achievement Unlocks**: New features and tricks based on progress
- **Mission Completion**: Structured goals with clear rewards

## 🔧 Technical Implementation

### **Performance Optimizations**
- **60 FPS Target**: Optimized animations for smooth performance
- **Memory Management**: Proper disposal of animation controllers
- **Efficient Rendering**: Minimal rebuilds with proper state management
- **Asset Optimization**: Compressed Lottie files (<200KB each)

### **Platform Integration**
- **Android Usage Stats**: Native integration for screen time tracking
- **Haptic Feedback**: Platform-specific haptic patterns
- **Permissions**: Graceful handling of required permissions
- **Local Storage**: Efficient data persistence

### **Animation Architecture**
- **State Machine**: Emotion-based animation transitions
- **Micro-Expressions**: Random subtle animations
- **Physics Simulation**: Realistic particle effects
- **Performance Monitoring**: Frame rate and memory tracking

## 🚀 Deployment

### **Android Build**
```bash
flutter build apk --release
```

### **App Store Preparation**
```bash
flutter build appbundle --release
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Lottie**: For beautiful vector animations
- **Flutter Team**: For the amazing framework
- **Material Design**: For design inspiration and guidelines
- **Brainrot App**: For the original concept and inspiration

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/puppy-time-flutter/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/puppy-time-flutter/discussions)
- **Email**: support@puppytime.app

---

**Made with ❤️ and 🐕 for better digital wellness**