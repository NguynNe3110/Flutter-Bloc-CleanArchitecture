import 'package:data/data.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('restores login state from secure storage and clears both tokens on logout', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = _MockSecureStorage();
    when(
      () => storage.read(key: SharedPreferenceKeys.accessToken),
    ).thenAnswer((_) async => 'access-token');
    when(() => storage.delete(key: SharedPreferenceKeys.accessToken)).thenAnswer((_) async {});
    when(() => storage.delete(key: SharedPreferenceKeys.refreshToken)).thenAnswer((_) async {});
    final appPrefs = AppPreferences(prefs, storage);

    await appPrefs.init();
    expect(appPrefs.isLoggedIn, isTrue);
    await appPrefs.clearCurrentUserData();
    expect(appPrefs.isLoggedIn, isFalse);
    verify(() => storage.delete(key: SharedPreferenceKeys.accessToken)).called(1);
    verify(() => storage.delete(key: SharedPreferenceKeys.refreshToken)).called(1);
  });

  test('updates login state only after the access token has been saved', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = _MockSecureStorage();
    when(
      () => storage.write(key: SharedPreferenceKeys.accessToken, value: 'token'),
    ).thenAnswer((_) async {});
    final appPrefs = AppPreferences(prefs, storage);
    expect(appPrefs.isLoggedIn, isFalse);
    await appPrefs.saveAccessToken('token');
    expect(appPrefs.isLoggedIn, isTrue);
  });
}
