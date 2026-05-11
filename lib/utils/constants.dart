import 'package:flutter/material.dart';

// --- KONFIGURASI ---
const String baseUrl = "http://192.168.1.17:3000"; 

// --- TEMA GLOBAL (MATERIAL 3) ---
final ThemeData themeData = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF673AB7),
    primary: const Color(0xFF673AB7),
    secondary: const Color(0xFF03A9F4),
    brightness: Brightness.light,
  ),
  fontFamily: 'Roboto',
  scaffoldBackgroundColor: const Color(0xFFF8F9FA),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.grey.shade100,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFF673AB7), width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
  ),
);

// --- WIDGET GRADIENT BUTTON KUSTOM ---
class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const GradientButton({Key? key, required this.text, required this.onPressed, this.isLoading = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: onPressed == null 
          ? LinearGradient(colors: [Colors.grey.shade400, Colors.grey.shade500])
          : const LinearGradient(
              colors: [Color(0xFF673AB7), Color(0xFF03A9F4)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
        boxShadow: onPressed == null ? [] : [
          BoxShadow(
            color: const Color(0xFF03A9F4).withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: isLoading 
          ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)) 
          : Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2)),
      ),
    );
  }
}