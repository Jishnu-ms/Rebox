// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:flutter/foundation.dart' show kIsWeb;

// class AuthService {
//   static final FirebaseAuth _auth = FirebaseAuth.instance;

//   static Future<User?> signInWithGoogle() async {
//     if (kIsWeb) {
//       // Web Google Sign-In
//       GoogleAuthProvider googleProvider = GoogleAuthProvider();

//       UserCredential userCredential =
//           await _auth.signInWithPopup(googleProvider);

//       return userCredential.user;
//     } else {
//       // Mobile Google Sign-In (Android/iOS)
//       final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

//       if (googleUser == null) return null; // canceled login

//       final GoogleSignInAuthentication googleAuth =
//           await googleUser.authentication;

//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );

//       UserCredential userCredential =
//           await _auth.signInWithCredential(credential);

//       return userCredential.user;
//     }
//   }

//   static Future<void> signOut() async {
//     if (!kIsWeb) await GoogleSignIn().signOut();
//     await _auth.signOut();
//   }
// }
