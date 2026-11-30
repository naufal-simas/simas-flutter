# google_sign_in v7.2.0 Usage Guide

How to use google_sign_in v7.2.0 in this project:

```dart
import 'package:google_sign_in/google_sign_in.dart';

// 1. Use the singleton instance (not a new constructor)
final GoogleSignIn googleSignIn = GoogleSignIn.instance;

// 2. initialize must be called once before any other method
await googleSignIn.initialize(
  serverClientId: AppConfig.googleServerClientId,
);

// 3. For sign-in, use authenticate() (not signIn())
final GoogleSignInAccount account = await googleSignIn.authenticate();

// 4. To get the token, use .authentication (a getter, not a method)
final String? idToken = account.authentication.idToken;
// NOTE: There is no accessToken in this version - only idToken
```

**Important notes:**
- `GoogleSignIn.instance` - Singleton, don't create a new instance with `GoogleSignIn()`
- `initialize()` - MUST be called once before `authenticate()`
- `authenticate()` - Method that triggers the sign-in flow (not `signIn()`)
- `account.authentication` - A getter, not a method (no `()`)
- `GoogleSignInAuthentication` only has `idToken`, there is NO `accessToken`
