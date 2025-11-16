import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommerce_app/screens/home_screen.dart';
import 'package:ecommerce_app/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// AuthWrapper listens to Firebase Auth state and shows the appropriate
/// screen. It includes a small timeout fallback so the app doesn't stay
/// indefinitely on a waiting spinner if the auth stream is delayed.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _timedOut = false;
  late final Stream<User?> _authStream;

  @override
  void initState() {
    super.initState();
  // Use distinct on uid to avoid repeated identical auth events
  _authStream = FirebaseAuth.instance
    .authStateChanges()
    .distinct((previous, next) => previous?.uid == next?.uid);

    // If the auth stream doesn't resolve quickly, allow the UI to fall
    // back to the LoginScreen so the user isn't blocked on a spinner.
    Future.delayed(const Duration(seconds: 4)).then((_) {
      if (mounted) {
        setState(() {
          _timedOut = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        // Use debugPrint for diagnostics (avoids lint warnings)
        debugPrint('AuthWrapper: connection=${snapshot.connectionState}, hasData=${snapshot.hasData}, user=${FirebaseAuth.instance.currentUser?.uid}');

        if (snapshot.connectionState == ConnectionState.waiting && !_timedOut) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          // Ensure the user document exists in Firestore. We do this
          // once after sign-in to avoid requiring a manual console edit
          // for newly created users. If you'd rather manage admin roles
          // in the console, you can remove the adminEmails list below.
          final user = snapshot.data!;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _ensureUserDoc(user);
          });

          return const HomeScreen();
        }

        // If we've timed out waiting for the auth state, show Login so the
        // user can proceed. The stream will continue and update the UI
        // automatically if/when the auth state changes.
        return const LoginScreen();
      },
    );
  }

  // Ensure a Firestore user document exists for the signed-in user.
  // If the document is missing, create it with a default role of 'user'.
  // For convenience we can mark specific emails as admin using the
  // `adminEmails` list below.
  Future<void> _ensureUserDoc(User user) async {
    try {
      final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      final snapshot = await docRef.get();
      if (!snapshot.exists) {
        // Configure any admin emails here. Add your admin email to this
        // list if you want the app to auto-assign admin role without
        // manually editing Firestore.
        const adminEmails = <String>['rissamogote@gmail.com'];
        final role = (user.email != null && adminEmails.contains(user.email)) ? 'admin' : 'user';

        await docRef.set({
          'email': user.email ?? '',
          'role': role,
          'createdAt': FieldValue.serverTimestamp(),
        });
        if (kDebugMode) debugPrint('Created users/${user.uid} with role=$role');
      } else {
        // If the document exists but the email is one of our configured
        // admin emails, ensure the role is set to 'admin'. This handles
        // the case where a user document was previously created as
        // 'user' before the adminEmails list included this email.
        final data = snapshot.data();
        const adminEmails = <String>['rissamogote@gmail.com'];
        final shouldBeAdmin = user.email != null && adminEmails.contains(user.email);
        final currentRole = data?['role'] as String?;
        if (shouldBeAdmin && currentRole != 'admin') {
          await docRef.update({'role': 'admin'});
          if (kDebugMode) debugPrint('Promoted ${user.uid} to admin');
        } else {
          if (kDebugMode) debugPrint('User doc exists for ${user.uid}');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error ensuring user doc: $e');
    }
  }
}
