import "dart:async"; 
import "package:flutter/material.dart"; 
import "package:flutter/services.dart"; 
import "package:shared_preferences/shared_preferences.dart"; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await const MethodChannel("com.antidoomscroll.app/usage").invokeMethod('checkPermission');
  } catch (e) {
    print(e);
  }
  runApp(const AntiDoomScrollApp());
}

class AntiDoomScrollApp extends StatelessWidget { 
  const AntiDoomScrollApp({super.key}); 
  @override 
  Widget build(BuildContext context) { 
    return MaterialApp(
      title: "Anti Scroll.AI", 
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        brightness: Brightness.light, 
        scaffoldBackgroundColor: const Color(0xFFFAF8F2), 
        primaryColor: const Color(0xFF007AFF), 
        useMaterial3: true
      ), 
      home: const TrackerHomeScreen()
    ); 
  } 
} 

class TrackerHomeScreen extends StatefulWidget { 
  const TrackerHomeScreen({super.key}); 
  @override 
  State<TrackerHomeScreen> createState() => _TrackerHomeScreenState(); 
}

class AppPreferences {
  static const _instagramKey = 'instagram_enabled';
  static const _facebookKey = 'facebook_enabled';
  static const _youtubeKey = 'youtube_enabled';
  static const _timerKey = 'timer_seconds';

  final bool instagramEnabled;
  final bool facebookEnabled;
  final bool youtubeEnabled;
  final int timerSeconds;

  const AppPreferences({
    required this.instagramEnabled,
    required this.facebookEnabled,
    required this.youtubeEnabled,
    required this.timerSeconds,
  });

  static Future<AppPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppPreferences(
      instagramEnabled: prefs.getBool(_instagramKey) ?? true,
      facebookEnabled: prefs.getBool(_facebookKey) ?? true,
      youtubeEnabled: prefs.getBool(_youtubeKey) ?? true,
      timerSeconds: prefs.getInt(_timerKey) ?? 60,
    );
  }

  static Future<void> saveState({
    required bool instagramEnabled,
    required bool facebookEnabled,
    required bool youtubeEnabled,
    required int timerSeconds,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_instagramKey, instagramEnabled);
    await prefs.setBool(_facebookKey, facebookEnabled);
    await prefs.setBool(_youtubeKey, youtubeEnabled);
    await prefs.setInt(_timerKey, timerSeconds);
  }

  Future<void> save({
    required bool instagramEnabled,
    required bool facebookEnabled,
    required bool youtubeEnabled,
    required int timerSeconds,
  }) async {
    await AppPreferences.saveState(
      instagramEnabled: instagramEnabled,
      facebookEnabled: facebookEnabled,
      youtubeEnabled: youtubeEnabled,
      timerSeconds: timerSeconds,
    );
  }
}

class _TrackerHomeScreenState extends State<TrackerHomeScreen> { 
  static const pform = MethodChannel("com.antidoomscroll.app/usage");
  bool _hasPerm = false; 
  bool _tkInsta = true; 
  bool _tkFB = true; 
  bool _tkYT = true; 
  double _customSeconds = 60.0;
  final int _focusMinutes = 0;
  final int _streakDays = 1;
  final int _dailyGoal = 90;


  @override 
  void initState() { 
    super.initState(); 
    _initApp(); 

    // Native Billi Mosi Trigger Signal Listener
    pform.setMethodCallHandler((call) async {
      if (call.method == "triggerBilliMosi") {
        _showBilliAlert();
      }
    });
  } 

  Future<void> _initApp() async {
    await _chk();
    final prefs = await AppPreferences.load();
    if (!mounted) return;

    setState(() {
      _tkInsta = prefs.instagramEnabled;
      _tkFB = prefs.facebookEnabled;
      _tkYT = prefs.youtubeEnabled;
      _customSeconds = prefs.timerSeconds.toDouble();
    });

    await _send();
  }

  Future<void> _chk() async { 
    try { 
      final bool res = await pform.invokeMethod("checkPermission"); 
      setState(() => _hasPerm = res); 
    } catch (_) { 
      _hasPerm = false; 
    } 
  } 

  Future<void> _reqPerm() async {
    try {
      await pform.invokeMethod('openPermissionSettings');
      Future.delayed(const Duration(seconds: 2), _chk);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permission handler is not available on this device.')),
      );
    }
  }

  Future<void> _send() async { 
    try { 
      await pform.invokeMethod("updateTargetApps", {
        "instagram": _tkInsta, 
        "facebook": _tkFB, 
        "youtube": _tkYT, 
        "timer_seconds": _customSeconds.toInt()
      }); 
    } catch (_) {} 
  }

  Future<void> _persistState() async {
    await AppPreferences.saveState(
      instagramEnabled: _tkInsta,
      facebookEnabled: _tkFB,
      youtubeEnabled: _tkYT,
      timerSeconds: _customSeconds.toInt(),
    );
  }

  void _showBilliAlert() {
    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text("🐾 Billi Mosi Alert!", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Bhatak gaye fir se shorts pe? Chal ab bhot ho gaya doom-scrolling, chal phone rakh abhi! 😼"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Sari Mosi, Abhi Band Karta Hu", style: TextStyle(color: Color(0xFF007AFF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String t, String s, Widget ic, bool v, ValueChanged<bool> cb, Color c) { 
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200), 
      margin: const EdgeInsets.symmetric(vertical: 6), 
      decoration: BoxDecoration(
        color: v ? Colors.white : const Color(0xFFF3F1EB), 
        borderRadius: BorderRadius.circular(20), 
        border: Border.all(color: v ? c.withValues(alpha: 0.4) : Colors.black12, width: 1.5)
      ), 
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14), 
        leading: ic, 
        title: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)), 
        subtitle: Text(s, style: const TextStyle(fontSize: 11, color: Colors.grey)), 
        trailing: Switch(value: v, activeThumbColor: c, onChanged: cb)
      )
    ); 
  } 

  @override 
  Widget build(BuildContext context) { 
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFAF8F2), Color(0xFFF3EDFF), Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(), 
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 15.0), 
            child: Column(
              children: [
                const SizedBox(height: 20), 
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _hasPerm ? 112 : 100,
                  height: _hasPerm ? 112 : 100,
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(30), 
                    boxShadow: [BoxShadow(color: const Color(0xFF007AFF).withValues(alpha: 0.15), blurRadius: 15)], 
                    border: Border.all(color: const Color(0xFFFFD700), width: 3.5)
                  ), 
                  child: const Center(child: Icon(Icons.all_inclusive_rounded, size: 65, color: Color(0xFF007AFF)))
                ), 
                const SizedBox(height: 12), 
                const Text("Anti Scroll.AI", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1C1C1E))), 
                const Text("NEXT-GEN 2026 AI INTERCEPTOR", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2.2, color: Color(0xFF007AFF))), 
                const SizedBox(height: 4), 
                const Text("Stay focused, not trapped by the feed.", style: TextStyle(fontSize: 12, color: Colors.black54)), 
                const SizedBox(height: 16), 
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF007AFF).withValues(alpha: 0.18)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.privacy_tip_outlined, color: Color(0xFF007AFF), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Privacy note: these permissions are optional and only used to detect distracting apps on your device. No activity is uploaded to any server.',
                          style: const TextStyle(fontSize: 11.5, color: Colors.black54, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20), 
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Container(
                    key: ValueKey(_hasPerm),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: _hasPerm ? const Color(0xFF34C759) : const Color(0xFFFF3B30), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Icon(_hasPerm ? Icons.gpp_good_rounded : Icons.gpp_maybe_rounded, size: 34, color: _hasPerm ? const Color(0xFF34C759) : const Color(0xFFFF3B30)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_hasPerm ? 'AI Shield Active' : 'Action Required', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text(_hasPerm ? 'Dopamine monitoring loop is live.' : 'Grant permissions to protect your mind.', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('AI INTERCEPT TIMER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                          Text('${_customSeconds.toInt()} Seconds', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF007AFF))),
                        ],
                      ),
                      Slider(
                        value: _customSeconds,
                        min: 10.0,
                        max: 300.0,
                        activeColor: const Color(0xFF007AFF),
                        inactiveColor: Colors.black12,
                        onChanged: (val) {
                          setState(() => _customSeconds = val);
                          _send();
                          _persistState();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFF),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFF007AFF).withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _statTile('Focus Minutes', '$_focusMinutes', Icons.timer_outlined),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _statTile('Streak', '$_streakDays day', Icons.local_fire_department_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Daily goal: $_dailyGoal min',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Goal reset for today.')),
                              );
                            },
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildRow('Instagram Reels', 'Intercepts addictive short videos', const Icon(Icons.camera_alt_rounded, color: Color(0xFFE1306C), size: 24), _tkInsta, (val) { setState(() => _tkInsta = val); _send(); _persistState(); }, const Color(0xFFE1306C)),
                _buildRow('Facebook Video', 'Blocks doomscrolling on newsfeed', const Icon(Icons.facebook_rounded, color: Color(0xFF1877F2), size: 24), _tkFB, (val) { setState(() => _tkFB = val); _send(); _persistState(); }, const Color(0xFF1877F2)),
                _buildRow('YouTube Shorts', 'Breaks infinity loop on shorts', const Icon(Icons.play_circle_filled_rounded, color: Color(0xFFFF0000), size: 24), _tkYT, (val) { setState(() => _tkYT = val); _send(); _persistState(); }, const Color(0xFFFF0000)),
                const SizedBox(height: 25),
                if (!_hasPerm) ...[
                  widgetButton('1. Optional: Enable App Usage Tracking', _reqPerm, const Color(0xFF007AFF), Colors.white),
                  const SizedBox(height: 12),
                ],
                widgetButton('2. Optional: Allow Overlay', () async => await pform.invokeMethod('openOverlaySettings'), Colors.white, const Color(0xFF007AFF)),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  } 

  Widget widgetButton(String text, VoidCallback onPressed, Color bg, Color fg) {
    return ElevatedButton(
      onPressed: onPressed, 
      style: ElevatedButton.styleFrom(
        backgroundColor: bg, 
        foregroundColor: fg, 
        minimumSize: const Size(double.infinity, 54), 
        overlayColor: bg == Colors.white ? const Color(0xFF007AFF).withValues(alpha: 0.08) : const Color(0xFFFFFFFF).withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: bg == Colors.white ? const BorderSide(color: Color(0xFF007AFF), width: 1.5) : BorderSide.none), 
        elevation: bg == Colors.white ? 0 : 2,
        shadowColor: const Color(0xFF007AFF).withValues(alpha: 0.18),
      ), 
      child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))
    );
  }

  Widget _statTile(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF007AFF), size: 20),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1C1C1E))),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
