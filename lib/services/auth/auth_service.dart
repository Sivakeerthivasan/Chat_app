import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final currentUser = FirebaseAuth.instance.currentUser;

  //get current Users:
  User? getcurrentUser() {
    return _auth.currentUser;
  }
  //currentuserid

  //signin
  Future<User?> signIn(String email, String password) async {
    print('Attempting to sign in with email: $email');
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': email.split('@')[0],
        'email': email,
      });
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during sign in: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }

  //signup
  Future<User?> signUp(String email, String password) async {
    print('Attempting to sign up with email: $email');
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      _firestore.collection('users').doc(userCredential.user!.uid).set({
        'name': email.split('@')[0],
        'email': email,
      });
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException during sign up: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      print('Error signing up: $e');
      return null;
    }
  }

  //Signout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
