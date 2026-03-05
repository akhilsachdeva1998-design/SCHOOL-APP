import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/user_model.dart';
import '../utils/app_constants.dart';

class AppAuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _firebaseUser;
  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _firebaseUser != null;
  bool get isAdmin => _userModel?.role == AppConstants.roleAdmin;
  bool get isTeacher => _userModel?.role == AppConstants.roleTeacher;

  AppAuthProvider() {
    _auth.authStateChanges().listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? user) async {
    _firebaseUser = user;
    if (user != null) {
      await _loadUserModel(user.uid);
      await _updateFcmToken(user.uid);
    } else {
      _userModel = null;
    }
    notifyListeners();
  }

  Future<void> _loadUserModel(String uid) async {
    try {
      final doc = await _db.collection(AppConstants.colUsers).doc(uid).get();
      if (doc.exists) _userModel = UserModel.fromMap(doc.data()!);
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> _updateFcmToken(String uid) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _db.collection(AppConstants.colUsers).doc(uid).update({'fcmToken': token});
      }
    } catch (_) {}
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _isLoading = false; notifyListeners(); return true;
    } on FirebaseAuthException catch (e) {
      _error = _getAuthError(e.code);
      _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<bool> register({
    required String name, required String email,
    required String password, required String phone,
    required String role, required String classSection,
    required String rollNo,
  }) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = UserModel(
        uid: cred.user!.uid, name: name, email: email,
        phone: phone, role: role, classSection: classSection,
        rollNo: rollNo, createdAt: DateTime.now(),
      );
      await _db.collection(AppConstants.colUsers).doc(user.uid).set(user.toMap());
      await cred.user!.updateDisplayName(name);
      _isLoading = false; notifyListeners(); return true;
    } on FirebaseAuthException catch (e) {
      _error = _getAuthError(e.code);
      _isLoading = false; notifyListeners(); return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _userModel = null;
    notifyListeners();
  }

  Future<bool> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } catch (_) { return false; }
  }

  String _getAuthError(String code) {
    switch (code) {
      case 'user-not-found':     return 'No account found with this email.';
      case 'wrong-password':     return 'Incorrect password.';
      case 'email-already-in-use': return 'Email already registered.';
      case 'weak-password':      return 'Password too weak. Use 6+ characters.';
      case 'invalid-email':      return 'Invalid email address.';
      default: return 'Authentication failed. Please try again.';
    }
  }
}
