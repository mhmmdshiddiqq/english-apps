import 'package:aplikasi_bahasa_inggris/models/profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthenticationsServices {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final prefs = SharedPreferences.getInstance();

  User? get currentUser => _firebaseAuth.currentUser;
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      await _saveUserSession(userCredential.user!, 'email_password');

      return userCredential;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future googleSignInMethod() async {
    try {
      final GoogleSignInAccount? googleSignInAccount =
          await _googleSignIn.signIn();

      if (googleSignInAccount == null) {
        return null;
      }

      final GoogleSignInAuthentication googleSignInAuthentication =
          await googleSignInAccount.authentication;

      if (googleSignInAuthentication.idToken == null) {
        throw Exception('Google Auth Id Token is null');
      }

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleSignInAuthentication.accessToken,
        idToken: googleSignInAuthentication.idToken,
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        final userDoc =
            await _firebaseFirestore.collection('users').doc(user.uid).get();

        if (!userDoc.exists) {
          await _firebaseFirestore.collection('users').doc(user.uid).set({
            'email': user.email,
            'name': user.displayName,
            'imageUrl': user.photoURL,
            'phoneNumber': user.phoneNumber,
            'joineedAt': DateTime.now(),
          });
        }

        await _saveUserSession(user, 'google');
      }

      return user;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phoneNumber,
    required String imageUrl,
    required DateTime joineedAt,
  }) async {
    try {
      UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      await _firebaseFirestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
            'email': email,
            'name': name,
            'phoneNumber': phoneNumber,
            'imageUrl': imageUrl,
            'joineedAt': joineedAt,
          });

      await _saveUserSession(userCredential.user!, 'email_password');

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> _saveUserSession(User user, String loginMethod) async {
    final prefs = await this.prefs;

    await prefs.setString('user_id', user.uid);
    await prefs.setString('email', user.email ?? '');
    await prefs.setString('display_name', user.displayName ?? '');
    await prefs.setString('photo_url', user.photoURL ?? '');
    await prefs.setString('phone_number', user.phoneNumber ?? '');
    await prefs.setString('login_method', loginMethod);
    await prefs.setBool('is_logged_in', true);
    await prefs.setInt(
      'login_timestamp',
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<bool> isLoggedIn() async {
    try {
      final prefs = await this.prefs;
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      final email = prefs.getString('email') ?? '';
      final currentUser = _firebaseAuth.currentUser;

      if (isLoggedIn && email.isNotEmpty && currentUser != null) {
        final loginTimestamp = prefs.getInt('login_timestamp') ?? 0;
        final sessionDuration =
            DateTime.now().millisecondsSinceEpoch - loginTimestamp;
        final maxSessionDuration = 30 * 24 * 60 * 60 * 1000;

        if (sessionDuration < maxSessionDuration) {
          return true;
        } else {
          await clearSession();
          return false;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  Future<String?> getLoginMethod() async {
    final prefs = await this.prefs;
    return prefs.getString('login_method');
  }

  Future<Map<String, String>> getUserSessionData() async {
    final prefs = await this.prefs;

    return {
      'user_id': prefs.getString('user_id') ?? '',
      'email': prefs.getString('email') ?? '',
      'display_name': prefs.getString('display_name') ?? '',
      'photo_url': prefs.getString('photo_url') ?? '',
      'phone_number': prefs.getString('phone_number') ?? '',
      'login_method': prefs.getString('login_method') ?? '',
    };
  }

  Future<void> clearSession() async {
    final prefs = await this.prefs;

    await prefs.remove('user_id');
    await prefs.remove('email');
    await prefs.remove('display_name');
    await prefs.remove('photo_url');
    await prefs.remove('phone_number');
    await prefs.remove('login_method');
    await prefs.remove('is_logged_in');
    await prefs.remove('login_timestamp');
  }

  Future getUserProfile() async {
    User? user = _firebaseAuth.currentUser;

    try {
      if (user != null) {
        DocumentSnapshot doc =
            await _firebaseFirestore.collection('users').doc(user.uid).get();

        if (doc.exists) {
          return Profile.fromMap(doc.data() as Map<String, dynamic>);
        }
      }
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future signOut() async {
    try {
      final loginMethod = await getLoginMethod();

      await _firebaseAuth.signOut();

      if (loginMethod == 'google') {
        await _googleSignIn.signOut();
      }

      await clearSession();
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<bool> autoSignIn() async {
    try {
      final isValid = await isLoggedIn();

      if (isValid) {
        final loginMethod = await getLoginMethod();

        if (loginMethod == 'google' && _firebaseAuth.currentUser == null) {
          final GoogleSignInAccount? googleUser =
              await _googleSignIn.signInSilently();

          if (googleUser != null) {
            final GoogleSignInAuthentication googleAuth =
                await googleUser.authentication;
            final credential = GoogleAuthProvider.credential(
              accessToken: googleAuth.accessToken,
              idToken: googleAuth.idToken,
            );

            await _firebaseAuth.signInWithCredential(credential);
          }
        }

        return true;
      }

      return false;
    } catch (e) {
      await clearSession();
      return false;
    }
  }
}
