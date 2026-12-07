import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

class ImagePreviewConfirmScreen extends StatefulWidget {
  final String imagePath;
  final String leadName;

  const ImagePreviewConfirmScreen({
    super.key,
    required this.imagePath,
    required this.leadName,
  });

  @override
  State<ImagePreviewConfirmScreen> createState() => _ImagePreviewConfirmScreenState();
}

class _ImagePreviewConfirmScreenState extends State<ImagePreviewConfirmScreen> {
  final TextEditingController _captionController = TextEditingController();

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send to ${widget.leadName}',
              style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
            ),
            Text(
              'WhatsApp Media',
              style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Expanded Image View
          Expanded(
            child: Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 3.0,
                child: Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Caption Bar & Send Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            color: Colors.black87,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(25),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: TextField(
                        controller: _captionController,
                        style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          filled: false,
                          hintText: 'Add a caption...',
                          hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white54, fontSize: 13),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.whatsappDark,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: () {
                        Navigator.of(context).pop({
                          'confirmed': true,
                          'caption': _captionController.text.trim(),
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
