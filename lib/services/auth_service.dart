import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_profile.dart';
import '../utils/app_logger.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _authOverride = auth,
      _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  static bool _firebaseInitialized = false;

  static void markFirebaseInitialized(bool initialized) {
    _firebaseInitialized = initialized;
  }

  static bool get isFirebaseAvailable =>
      _firebaseInitialized && Firebase.apps.isNotEmpty;

  static User? get currentUserOrNull {
    if (!isFirebaseAvailable) {
      return null;
    }
    return FirebaseAuth.instance.currentUser;
  }

  FirebaseAuth get _auth {
    final override = _authOverride;
    if (override != null) {
      return override;
    }
    if (!isFirebaseAvailable) {
      throw StateError(
        'Firebase authentication is not configured in this environment. '
        'Use Explore as Guest or pass FIREBASE_* --dart-define values.',
      );
    }
    return FirebaseAuth.instance;
  }

  FirebaseFirestore get _firestore {
    final override = _firestoreOverride;
    if (override != null) {
      return override;
    }
    if (!isFirebaseAvailable) {
      throw StateError(
        'Firebase Firestore is not configured in this environment.',
      );
    }
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  Stream<User?> authStateChanges() {
    if (_authOverride == null && !isFirebaseAvailable) {
      return Stream<User?>.value(null);
    }
    return _auth.authStateChanges();
  }

  Stream<UserProfile?> watchUserProfile(String uid) {
    return _usersCollection.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }

      return UserProfile.fromDocument(snapshot);
    });
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final snapshot = await _usersCollection.doc(uid).get();
    if (!snapshot.exists) {
      return null;
    }

    return UserProfile.fromDocument(snapshot);
  }

  Future<UserProfile> ensureUserProfile({
    required String uid,
    required String email,
  }) async {
    final snapshot = await _usersCollection.doc(uid).get();
    if (!snapshot.exists) {
      final profile = UserProfile.initial(uid: uid, email: email);
      await _usersCollection.doc(uid).set({
        ...profile.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return profile;
    }

    final profile = UserProfile.fromDocument(snapshot);
    if (email.isEmpty || profile.email == email) {
      return profile;
    }

    await _usersCollection.doc(uid).set({
      'email': email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return profile.copyWith(email: email);
  }

  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required int age,
    required double weight,
    required double height,
    required String goal,
  }) async {
    try {
      final email = _auth.currentUser?.email ?? '';

      await ensureUserProfile(uid: uid, email: email);
      await _usersCollection.doc(uid).set({
        'uid': uid,
        if (email.isNotEmpty) 'email': email,
        'name': name,
        'age': age,
        'weight': weight,
        'height': height,
        'goal': goal,
        'profileCompleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<void> updateProfilePhoto({
    required String uid,
    required String photoUrl,
  }) async {
    try {
      final trimmed = photoUrl.trim();
      final data = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
      if (trimmed.isEmpty) {
        data['photoUrl'] = FieldValue.delete();
      } else {
        data['photoUrl'] = trimmed;
      }

      await _usersCollection.doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update profile photo: $e');
    }
  }

  Future<void> updateStepsGoal({
    required String uid,
    required int stepsGoal,
  }) async {
    try {
      await _usersCollection.doc(uid).set({
        'stepsGoal': stepsGoal,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update step goal: $e');
    }
  }

  Future<void> updateBio({required String uid, required String bio}) async {
    try {
      final trimmed = bio.trim();
      final data = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
      if (trimmed.isEmpty) {
        data['bio'] = FieldValue.delete();
      } else {
        data['bio'] = trimmed;
      }

      await _usersCollection.doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update bio: $e');
    }
  }

  Future<void> updateProfileDetails({
    required String uid,
    String? profession,
    String? goal,
    int? age,
    double? height,
    double? weight,
    bool clearProfession = false,
    bool clearGoal = false,
    bool clearAge = false,
    bool clearHeight = false,
    bool clearWeight = false,
  }) async {
    try {
      final data = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};

      if (profession != null) {
        final trimmed = profession.trim();
        data['profession'] = trimmed.isEmpty ? FieldValue.delete() : trimmed;
      } else if (clearProfession) {
        data['profession'] = FieldValue.delete();
      }

      if (goal != null) {
        final trimmed = goal.trim();
        data['goal'] = trimmed.isEmpty ? FieldValue.delete() : trimmed;
      } else if (clearGoal) {
        data['goal'] = FieldValue.delete();
      }

      if (age != null) {
        data['age'] = age;
      } else if (clearAge) {
        data['age'] = FieldValue.delete();
      }

      if (height != null) {
        data['height'] = height;
      } else if (clearHeight) {
        data['height'] = FieldValue.delete();
      }

      if (weight != null) {
        data['weight'] = weight;
      } else if (clearWeight) {
        data['weight'] = FieldValue.delete();
      }

      await _usersCollection.doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<User?> signUp(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user != null) {
        await ensureUserProfile(uid: user.uid, email: user.email ?? email);
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? e.code);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<User?> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? e.code);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? e.code);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      UserCredential result;
      if (kIsWeb) {
        result = await _auth.signInWithPopup(GoogleAuthProvider());
      } else {
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) {
          throw Exception('Google sign-in was cancelled.');
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        result = await _auth.signInWithCredential(credential);
      }
      final user = result.user;
      if (user != null) {
        await ensureUserProfile(uid: user.uid, email: user.email ?? '');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? e.code);
    } catch (e) {
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> signOut() async {
    if (_authOverride == null && !isFirebaseAvailable) {
      AppLogger.info(
        'AuthService',
        'Skipping signOut because Firebase is not initialized',
      );
      return;
    }
    await _auth.signOut();
  }
}
