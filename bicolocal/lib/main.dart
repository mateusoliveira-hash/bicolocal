import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/lista_bicos_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(BicoLocalApp(firestore: FirebaseFirestore.instance));
}

class BicoLocalApp extends StatelessWidget {
  final FirebaseFirestore firestore;

  const BicoLocalApp({super.key, required this.firestore});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BicoLocal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.teal)),
      darkTheme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      home: ListaBicosPage(firestore: firestore),
    );
  }
}
