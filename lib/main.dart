import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers.dart';
import 'repositories/user_repository.dart';
import 'services/supabase_config.dart';
import 'theme/karma_colors.dart';
import 'theme/karma_theme.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/login_screen.dart' hide LoginAuthState;
import 'screens/onboarding/profile_setup_screen.dart';
import 'screens/discovery/discovery_screen.dart';
import 'screens/inventory/inventory_screen.dart';
import 'screens/likes/likes_screen.dart';
import 'screens/matches/matches_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(
    MultiProvider(
      providers: appProviders,
      child: const KarmaApp(),
    ),
  );
}

class KarmaApp extends StatelessWidget {
  const KarmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Karma',
      theme: KarmaTheme.theme,
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<AuthState> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = Supabase.instance.client.auth.onAuthStateChange;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _authStream,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) {
          return const AuthenticatedFlow();
        }
        return const UnauthenticatedFlow();
      },
    );
  }
}

class UnauthenticatedFlow extends StatefulWidget {
  const UnauthenticatedFlow({super.key});

  @override
  State<UnauthenticatedFlow> createState() => _UnauthenticatedFlowState();
}

class _UnauthenticatedFlowState extends State<UnauthenticatedFlow> {
  bool _onboardingCompleted = false;

  @override
  Widget build(BuildContext context) {
    if (_onboardingCompleted) {
      return const LoginScreen();
    }
    return OnboardingScreen(
      onFinish: () => setState(() => _onboardingCompleted = true),
    );
  }
}

class AuthenticatedFlow extends StatefulWidget {
  const AuthenticatedFlow({super.key});

  @override
  State<AuthenticatedFlow> createState() => _AuthenticatedFlowState();
}

class _AuthenticatedFlowState extends State<AuthenticatedFlow> {
  bool _profileCheckDone = false;
  bool _hasProfile = false;
  bool _profileSetupCompleted = false;

  @override
  void initState() {
    super.initState();
    _checkProfile();
  }

  Future<void> _checkProfile() async {
    try {
      final userRepo = context.read<UserRepository>();
      final user = await userRepo.getCurrentUser();
      setState(() {
        _hasProfile = user != null;
        _profileCheckDone = true;
      });
    } catch (_) {
      setState(() {
        _hasProfile = false;
        _profileCheckDone = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_profileCheckDone) {
      return Scaffold(
        backgroundColor: KarmaColors.cream,
        body: const Center(
          child: CircularProgressIndicator(color: KarmaColors.amber),
        ),
      );
    }

    if (_hasProfile || _profileSetupCompleted) {
      return const KarmaMainScreen();
    }

    return ProfileSetupScreen(
      onComplete: () => setState(() => _profileSetupCompleted = true),
    );
  }
}

class KarmaMainScreen extends StatefulWidget {
  const KarmaMainScreen({super.key});

  @override
  State<KarmaMainScreen> createState() => _KarmaMainScreenState();
}

class _KarmaMainScreenState extends State<KarmaMainScreen> {
  int _selectedIndex = 0;

  final _screens = const [
    DiscoveryScreen(),
    InventoryScreen(),
    LikesScreen(),
    MatchesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2),
            label: 'Loot Box',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications),
            label: 'Likes',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite),
            label: 'Matches',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
