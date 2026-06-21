import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ SOLO inicializar si no hay una app existente
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
    print('✅ Firebase inicializado correctamente');
  } else {
    print('ℹ️ Firebase ya estaba inicializado');
  }
  
  runApp(
    const ProviderScope(
      child: ChatApp(),
    ),
  );
}