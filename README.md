# 🐕 PuppyTime - Digital Wellness Companion

A Flutter-based digital wellness app featuring a fluid, expressive puppy that responds to your screen-time habits. Built with love for better digital wellness.

## ✨ Features

### 🎯 Core Features
- **Virtual Puppy Companion**: An animated puppy that responds to your screen time habits
- **Brain Rot Allowance**: Think of screen time as "brain rot allowance" - your daily limit to keep your mind healthy
- **Emotion System**: Puppy has 5 distinct emotions (Happy, Sad, Sleepy, Sick, Playful) that change based on your usage
- **Interactive Elements**: Feed and play with your puppy to improve their mood
- **Mission System**: Complete daily missions to earn rewards and keep your puppy happy
- **Trick System**: Master various tricks with your puppy as rewards for good habits

### 🎨 Design Features
- **Fluid Animations**: Smooth, expressive animations using Lottie
- **Parallax Effects**: Subtle background effects that respond to device tilt
- **Dark Theme**: Beautiful dark theme optimized for digital wellness
- **Micro-haptics**: Tactile feedback for interactions
- **Responsive UI**: Works seamlessly across different screen sizes

### 📊 Wellness Features
- **Screen Time Tracking**: Monitor your daily device usage
- **Progress Visualization**: Beautiful charts and progress indicators
- **Streak System**: Build and maintain healthy habits with streaks
- **Daily Goals**: Set and track daily screen time limits
- **Rewards System**: Earn kibble and unlock new features

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Android SDK (API level 22+)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/Anandumv/puppy-time.git
   cd puppy-time
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Platform Support
- ✅ Android (API 22+)
- 🔄 iOS (Coming Soon)
- 🔄 Web (Coming Soon)

## 🏗️ Architecture

### State Management
- **Provider Pattern**: Clean separation of concerns with Provider
- **ChangeNotifier**: Reactive state management for UI updates
- **Local Storage**: Persistent data storage with SharedPreferences

### Key Components
```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   └── puppy_state.dart     # Puppy state and enums
├── providers/               # State management
│   ├── puppy_provider.dart  # Puppy state management
│   ├── rewards_provider.dart # Rewards and missions
│   └── screen_time_provider.dart # Screen time tracking
├── services/               # Business logic
│   ├── haptic_service.dart # Haptic feedback
│   ├── local_storage_service.dart # Data persistence
│   └── screen_time_service.dart # Screen time logic
├── utils/                  # Utilities
│   └── theme.dart         # App theming
├── views/                 # UI screens
│   ├── home_view.dart     # Main app screen
│   └── launch/           # Onboarding flow
└── widgets/              # Reusable components
    ├── brain_rot_allowance_bar.dart
    ├── enhanced_puppy_animation.dart
    └── supporting_components.dart
```

## 🎮 How It Works

### Puppy Emotions
The puppy's emotion changes based on your screen time habits:
- **Happy**: Within daily limits, good habits
- **Sad**: Exceeding limits, poor habits
- **Sleepy**: Late night usage
- **Sick**: Excessive usage over time
- **Playful**: Active engagement, good progress

### Brain Rot Allowance
- **Daily Limit**: 2 hours of screen time
- **Chew Toys**: 4 toys represent your daily allowance
- **Visual Feedback**: Real-time progress indicators
- **Smart Notifications**: Gentle reminders when approaching limits

### Mission System
- **Daily Missions**: Complete tasks to earn kibble
- **Progress Tracking**: Visual progress indicators
- **Rewards**: Unlock new tricks and features
- **Streaks**: Build momentum with consecutive completions

## 🛠️ Technical Stack

### Core Technologies
- **Flutter**: Cross-platform UI framework
- **Dart**: Programming language
- **Provider**: State management
- **Lottie**: Animation system
- **SharedPreferences**: Local storage

### Dependencies
```yaml
dependencies:
  flutter: sdk: flutter
  provider: ^6.1.1
  lottie: ^2.7.0
  flutter_animate: ^4.2.0+1
  sensors_plus: ^4.0.2
  shared_preferences: ^2.2.2
  permission_handler: ^11.1.0
```

## 🎨 Design Philosophy

### Visual Design
- **Rounded Elements**: Soft, friendly appearance
- **Warm Colors**: Pastel palette for comfort
- **Smooth Animations**: 60fps fluid interactions
- **Accessibility**: High contrast and readable text

### User Experience
- **Intuitive**: Easy to understand and use
- **Engaging**: Fun interactions that encourage good habits
- **Non-judgmental**: Supportive rather than punitive
- **Personal**: Adapts to individual usage patterns

## 🔮 Future Features

### Planned Enhancements
- [ ] **iOS Support**: Full iOS compatibility
- [ ] **Web Version**: Browser-based experience
- [ ] **Advanced Analytics**: Detailed usage insights
- [ ] **Social Features**: Share progress with friends
- [ ] **Customization**: Personalize puppy appearance
- [ ] **Notifications**: Smart reminder system
- [ ] **Offline Mode**: Work without internet
- [ ] **Backup & Sync**: Cloud data synchronization

### Technical Improvements
- [ ] **Performance**: Optimize animations and rendering
- [ ] **Testing**: Comprehensive unit and widget tests
- [ ] **CI/CD**: Automated build and deployment
- [ ] **Documentation**: API documentation and guides

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Setup
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Flutter Team**: For the amazing framework
- **Lottie**: For beautiful animations
- **Digital Wellness Community**: For inspiration and feedback
- **Open Source Contributors**: For the tools and libraries

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/Anandumv/puppy-time/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Anandumv/puppy-time/discussions)
- **Email**: [Contact Us](mailto:support@puppytime.app)

---

**Made with ❤️ and 🐕 for better digital wellness**

*Help your puppy stay happy by maintaining healthy screen time habits!*