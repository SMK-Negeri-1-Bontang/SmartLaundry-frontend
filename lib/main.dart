import 'package:flutter/material.dart';

// Import file yang sudah kita pecah sebelumnya
import 'utils/constants.dart';
import 'screens/auth_screens.dart';

void main() async {
  // Memastikan binding Flutter sudah siap sebelum menjalankan aplikasi
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartLaundry',
      debugShowCheckedModeBanner: false,
      
      // Mengambil tema global dari file utils/constants.dart
      theme: themeData, 
      
      // Mengarahkan tampilan pertama ke halaman pengecekan login di auth_screens.dart
      home: const CheckAuthScreen(), 
    );
  }
}