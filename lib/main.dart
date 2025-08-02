import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:puppy_time/providers/puppy_provider.dart';
import 'package:puppy_time/providers/rewards_provider.dart';
import 'package:puppy_time/providers/screen_time_provider.dart';
import 'package:puppy_time/views/home_view.dart';
import 'package:puppy_time/views/launch/brainrot_launch_flow.dart';
import 'package:puppy_time/utils/theme.dart';
import 'package:puppy_time/services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize local storage
  await LocalStorageService.initialize();
  
  runApp(const PuppyTimeApp());
}

class PuppyTimeApp extends StatelessWidget {
  const PuppyTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PuppyProvider()),
        ChangeNotifierProvider(create: (_) => RewardsProvider()),
        ChangeNotifierProvider(create: (_) => ScreenTimeProvider()),
      ],
      child: MaterialApp(
        title: 'PuppyTime',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const PuppyTimeHome(),
      ),
    );
  }
}

class PuppyTimeHome extends StatefulWidget {
  const PuppyTimeHome({super.key});

  @override
  State<PuppyTimeHome> createState() => _PuppyTimeHomeState();
}

class _PuppyTimeHomeState extends State<PuppyTimeHome> {
  bool _hasSeenLaunch = false;

  @override
  void initState() {
    super.initState();
    _checkLaunchStatus();
  }

  Future<void> _checkLaunchStatus() async {
    final hasSeenLaunch = await LocalStorageService.getHasSeenLaunch();
    setState(() {
      _hasSeenLaunch = hasSeenLaunch;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasSeenLaunch) {
      return BrainrotLaunchFlow(
        onLaunchComplete: () async {
          await LocalStorageService.setHasSeenLaunch(true);
          setState(() {
            _hasSeenLaunch = true;
          });
        },
      );
    }

    return const HomeView();
  }
} 