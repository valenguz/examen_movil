import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: "AIzaSyBEh2nOAnA6asfufkdWgFCTY-CPkAkPcGo",
      authDomain: "control-de-gastos-del-negocio.firebaseapp.com",
      projectId: "control-de-gastos-del-negocio",
      storageBucket: "control-de-gastos-del-negocio.firebasestorage.app",
      messagingSenderId: "286115409862",
      appId: "1:286115409862:web:84b3ea422c5bafe7c20cc7",
      measurementId: "G-R87D65B6CZ",
    );
  }
}