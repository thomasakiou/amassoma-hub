import 'package:flutter/material.dart';
import 'models/learner_profile.dart';
import 'models/vocab_entry.dart';
import 'pages/learning_path_page.dart';
import 'pages/lesson_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/placement_results_page.dart';
import 'pages/placement_test_page.dart';
import 'pages/profile_page.dart';
import 'pages/word_hub_page.dart';
import 'pages/auth_page.dart';
import 'services/learning_api.dart';
import 'theme.dart';
import 'widgets/stat_bar.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  static const _api = LearningApi();

  LearnerProfile _profile = LearnerProfile(name: 'Learner');
  List<VocabEntry> _vocab = [];
  bool _loading = true;
  bool _authenticated = false;

  // flow: auth → onboarding → placement → results → main
  bool _onboarded = false;
  bool _placementDone = false;
  bool _showResults = false;

  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    try {
      final entries = await _api.fetchVocabulary();
      final p = await _api.getProfile();

      if (mounted) {
        setState(() {
          _vocab = entries;
          if (p != null) {
            _profile = p;
            _authenticated = true;
            _onboarded = p.goal.isNotEmpty;
            _placementDone = p.placementDone;
          }
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onLoginSuccess(LearnerProfile p) {
    setState(() {
      _profile = p;
      _authenticated = true;
      _onboarded = p.goal.isNotEmpty;
      _placementDone = p.placementDone;
    });
  }

  void _onRequiresOnboarding() {
    setState(() {
      _authenticated = true;
      _onboarded = false;
    });
  }

  void _completeOnboarding(LearnerProfile p) async {
    setState(() {
      _profile = p;
      _onboarded = true;
    });
    await _api.updateProfile(p);
  }

  void _completePlacement(LearnerProfile p) async {
    setState(() {
      _profile = p;
      _placementDone = true;
      _showResults = true;
    });
    await _api.updateProfile(p);
  }

  void _startLearning() => setState(() {
        _showResults = false;
      });

  void _logout() async {
    await _api.logout();
    setState(() {
      _authenticated = false;
      _onboarded = false;
      _placementDone = false;
      _profile = LearnerProfile(name: 'Learner');
    });
  }

  void _goToAuth() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AuthPage(
          onLoginSuccess: (p) {
            _onLoginSuccess(p);
            Navigator.of(context).pop();
          },
          onRequiresOnboarding: () {
            _onRequiresOnboarding();
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: surface,
        body: const Center(child: CircularProgressIndicator(color: primary)),
      );
    }

    if (_authenticated) {
      if (!_onboarded) {
        return OnboardingPage(onComplete: _completeOnboarding);
      }
      if (!_placementDone) {
        return PlacementTestPage(
            profile: _profile, onComplete: _completePlacement);
      }
      if (_showResults) {
        return PlacementResultsPage(profile: _profile, onStart: _startLearning);
      }
    }
    return _mainShell();
  }

  Widget _mainShell() {
    final pages = [
      LearningPathPage(
        profile: _profile,
        onStartLesson: () {
          if (!_authenticated) {
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Log in to start lessons.',
                    style: TextStyle(fontSize: 13)),
                backgroundColor: primary,
                behavior: SnackBarBehavior.floating,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                action: SnackBarAction(
                  label: 'Log In',
                  textColor: onPrimary,
                  onPressed: _goToAuth,
                ),
                duration: const Duration(seconds: 2),
              ),
            );
            return;
          }
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LessonPage(
                profile: _profile,
                vocab: _vocab,
                onComplete: (p) async {
                  setState(() => _profile = p);
                  await _api.updateProfile(p);
                  if (mounted) Navigator.of(context).pop();
                },
              ),
            ),
          );
        },
      ),
      WordHubPage(vocab: _vocab),
      ProfilePage(
        profile: _profile,
        isGuest: !_authenticated,
        onRequireAuth: _goToAuth,
      ),
    ];

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        elevation: 0,
        titleSpacing: 20,
        title: Row(children: [
          const Icon(Icons.flutter_dash, color: primary, size: 28),
          const SizedBox(width: 8),
          Text('Amasomo',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700, color: primary)),
        ]),
        actions: [
          if (!_loading && !_authenticated)
            Padding(
              padding: const EdgeInsets.only(right: 16.0, top: 10, bottom: 10),
              child: ElevatedButton(
                onPressed: _goToAuth,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text('Sign Up / Log In',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              ),
            )
          else if (!_loading && _authenticated) ...[
            StatBar(profile: _profile),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: primary,
                child: const Icon(Icons.person, color: onPrimary, size: 18),
              ),
              onSelected: (value) {
                if (value == 'logout') _logout();
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Text('Sign Out'),
                ),
              ],
            ),
            const SizedBox(width: 16),
          ]
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: surface,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Path',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Word Hub',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
