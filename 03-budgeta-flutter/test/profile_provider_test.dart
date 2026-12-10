import 'package:budgeta/state/profile_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('login with Google stores profile data and auth method', () async {
    final provider = ProfileProvider();

    await provider.loginWithGoogle(
      name: 'Ayu',
      email: 'ayu@example.com',
    );

    expect(provider.isLoggedIn, isTrue);
    expect(provider.authMethod, 'google');
    expect(provider.name, 'Ayu');
    expect(provider.email, 'ayu@example.com');
  });
}
