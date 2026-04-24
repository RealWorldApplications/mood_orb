import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'vibe_physics.dart';
import 'gemini_service.dart';

Future<void> main() async {
  // Load environment variables before running the app
  await dotenv.load(fileName: ".env");
  runApp(const MoodOrbApp());
}

class MoodOrbApp extends StatelessWidget {
  const MoodOrbApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mood Orb',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const MoodOrbHome(),
    );
  }
}

class MoodOrbHome extends StatefulWidget {
  const MoodOrbHome({super.key});

  @override
  State<MoodOrbHome> createState() => _MoodOrbHomeState();
}

class _MoodOrbHomeState extends State<MoodOrbHome> {
  // Current vibe state
  Color _currentVibeColor = const Color(0xFF00E5FF);
  double _currentFloatSpeed = 1.0;
  double _currentWobbleIntensity = 0.2;
  bool _isLoading = false;

  final TextEditingController _controller = TextEditingController();
  
  // NOTE: Key is now pulled from the .env file
  late final GeminiService _geminiService;

  @override
  void initState() {
    super.initState();
    _geminiService = GeminiService(
      apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
    );
  }

  Future<void> _updateVibe(String prompt) async {
    if (prompt.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing GEMINI_API_KEY in .env file.')),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final result = await _geminiService.inferMood(prompt);
      
      setState(() {
        final hexString = result['hexColor']?.toString().replaceAll('#', '') ?? '00E5FF';
        _currentVibeColor = Color(int.parse('FF$hexString', radix: 16));
        
        _currentFloatSpeed = (result['floatSpeed'] as num?)?.toDouble() ?? 1.0;
        _currentWobbleIntensity = (result['wobbleIntensity'] as num?)?.toDouble() ?? 0.2;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to interpret vibe. Using fallback.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(
              top: 20,
              left: 0,
              right: 0,
              child: Center(child: Text('MOOD ORB', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4.0, color: Colors.white70))),
            ),
            Center(
              child: AntigravityPhysics(
                velocity: _currentFloatSpeed,
                wobbleIntensity: _currentWobbleIntensity,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [_currentVibeColor.withValues(alpha: 0.9), _currentVibeColor.withValues(alpha: 0.4), Colors.transparent],
                      stops: const [0.2, 0.6, 1.0],
                    ) ,
                    boxShadow: [BoxShadow(color: _currentVibeColor.withValues(alpha: 0.5), blurRadius: 50, spreadRadius: 10)],
                  ),
                  child: _isLoading ? const Center(child: CircularProgressIndicator(color: Colors.white24)) : null,
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Container(
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white.withValues(alpha: 0.1))),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: TextField(
                  controller: _controller,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(hintText: "How are you feeling?", hintStyle: TextStyle(color: Colors.white38), border: InputBorder.none, suffixIcon: Icon(Icons.send, color: Colors.white70)),
                  onSubmitted: (value) {
                    _updateVibe(value);
                    _controller.clear();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
