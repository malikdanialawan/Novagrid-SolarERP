import 'package:flutter/material.dart';

class PdfExportButton extends StatelessWidget {
  final VoidCallback onPressed;

  const PdfExportButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
      label: const Text("Generate PDF Invoice"),
      style: ElevatedButton.styleFrom(
        backgroundColor:
            Colors.redAccent, // Makes it stand out from the Amber theme
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
