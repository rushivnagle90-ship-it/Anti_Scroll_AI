import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:anti_scroll_fresh_master/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AppPreferences loads and saves timer and toggle values', () async {
    SharedPreferences.setMockInitialValues({
      'instagram_enabled': false,
      'facebook_enabled': false,
      'youtube_enabled': true,
      'timer_seconds': 90,
    });

    final prefs = await AppPreferences.load();

    expect(prefs.instagramEnabled, isFalse);
    expect(prefs.facebookEnabled, isFalse);
    expect(prefs.youtubeEnabled, isTrue);
    expect(prefs.timerSeconds, 90);

    await prefs.save(
      instagramEnabled: true,
      facebookEnabled: true,
      youtubeEnabled: false,
      timerSeconds: 120,
    );

    final reloaded = await AppPreferences.load();
    expect(reloaded.instagramEnabled, isTrue);
    expect(reloaded.facebookEnabled, isTrue);
    expect(reloaded.youtubeEnabled, isFalse);
    expect(reloaded.timerSeconds, 120);
  });
}
