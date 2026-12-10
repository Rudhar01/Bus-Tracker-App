import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:bustrack/features/auth/domain/auth_repository.dart';
import 'package:bustrack/features/auth/domain/user_profile.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this.auth,
    required this.firestore,
    required this.dio,
  });

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final Dio dio;

  @override
  Stream<UserProfile?> watchCurrentUser() {
    return auth.authStateChanges().asyncMap((user) async {
      if (user == null) {
        return null;
      }
      return _loadOrBootstrapProfile(user);
    });
  }

  Future<UserProfile> _loadOrBootstrapProfile(
    User user, {
    String? preferredName,
  }) async {
    final tokenResult = await user.getIdTokenResult();
    final claimRole = _parseRole(tokenResult.claims?['role']?.toString());

    try {
      final resp = await dio.post<Map<String, dynamic>>(
        '/users/bootstrap',
        data: {
          'name': preferredName ?? user.displayName ?? '',
          'language': 'en',
        },
      );
      if (resp.data != null) {
        // Refresh token once if custom claims were just stamped by backend.
        if (tokenResult.claims?['role'] == null) {
          await user.getIdToken(true);
        }
        return UserProfile.fromJson(resp.data!);
      }
    } catch (_) {
      // Fallback to direct Firestore read/create when backend is offline.
    }

    final docRef = firestore.collection('users').doc(user.uid);
    final snap = await docRef.get();
    if (snap.exists && snap.data() != null) {
      final data = Map<String, dynamic>.from(snap.data()!);
      return UserProfile(
        uid: user.uid,
        name: (data['name'] ?? user.displayName ?? '').toString(),
        phone: data['phone']?.toString() ?? user.phoneNumber,
        email: data['email']?.toString() ?? user.email,
        role:
            claimRole ??
            _parseRole(data['role']?.toString()) ??
            UserRole.passenger,
        language: (data['language'] ?? 'en').toString(),
        tenantId: (data['tenantId'] ?? 'default').toString(),
      );
    }

    final fallbackName =
        preferredName ??
        user.displayName ??
        user.email ??
        user.phoneNumber ??
        'Rider';
    final profile = UserProfile(
      uid: user.uid,
      name: fallbackName,
      phone: user.phoneNumber,
      email: user.email,
      role: claimRole ?? UserRole.passenger,
    );
    await docRef.set({
      'name': profile.name,
      'phone': profile.phone,
      'email': profile.email,
      'role': 'passenger',
      'fcmTokens': <String>[],
      'favorites': {'routes': <String>[], 'stops': <String>[]},
      'language': 'en',
      'tenantId': 'default',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
    return profile;
  }

  UserRole? _parseRole(String? raw) {
    return switch (raw) {
      'admin' => UserRole.admin,
      'driver' => UserRole.driver,
      'passenger' => UserRole.passenger,
      _ => null,
    };
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'Sign in failed.',
      );
    }
    return _loadOrBootstrapProfile(user);
  }

  @override
  Future<UserProfile> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'Sign up failed.',
      );
    }
    await user.updateDisplayName(name.trim());
    return _loadOrBootstrapProfile(user, preferredName: name.trim());
  }

  @override
  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
    required void Function(UserProfile profile) onAutoVerified,
  }) async {
    await auth.verifyPhoneNumber(
      phoneNumber: phoneNumber.trim(),
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        final cred = await auth.signInWithCredential(credential);
        if (cred.user != null) {
          final profile = await _loadOrBootstrapProfile(cred.user!);
          onAutoVerified(profile);
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        onError(e.message ?? 'Phone verification failed.');
      },
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  @override
  Future<UserProfile> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    String? name,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    final cred = await auth.signInWithCredential(credential);
    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'OTP verification failed.',
      );
    }
    return _loadOrBootstrapProfile(user, preferredName: name);
  }

  @override
  Future<UserProfile> updateProfile({
    String? name,
    String? phone,
    String? language,
    UserFavorites? favorites,
  }) async {
    final resp = await dio.put<Map<String, dynamic>>(
      '/users/me',
      data: {
        'name': ?name,
        'phone': ?phone,
        'language': ?language,
        if (favorites != null) 'favorites': favorites.toJson(),
      },
    );
    return UserProfile.fromJson(resp.data!);
  }

  @override
  Future<void> registerFcmToken(String token) async {
    await dio.post<void>('/users/fcm-token', data: {'token': token});
  }

  @override
  Future<void> signOut() async {
    await auth.signOut();
  }
}
