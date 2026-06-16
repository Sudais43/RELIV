import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';
import '../../ai/services/health_assistant_service.dart';
import '../../medication/screens/add_medication_screen.dart';
import '../../logs/tabs/prescriptions_tab.dart';

class CameraScreen extends StatefulWidget {
  final bool saveToRecords;

  const CameraScreen({super.key, this.saveToRecords = false});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isProcessing = false;

  // 1. Open Camera and Capture Image
  Future<void> _scanPrescription() async {
    try {
      setState(() => _isProcessing = true);

      // Request camera permission (handled by image_picker automatically)
      // But we'll catch the error if denied
      
      // Pick image from camera
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image == null) {
        // User cancelled or permission denied
        setState(() => _isProcessing = false);
        return;
      }

      final bytes = await image.readAsBytes();
      final imageDataUri = 'data:${image.mimeType ?? 'image/jpeg'};base64,${base64Encode(bytes)}';

      final response = await HealthAssistantService.instance.reviewPrescriptionImage(
        imageDataUri: imageDataUri,
        imageMimeType: image.mimeType ?? 'image/jpeg',
      );

      if (widget.saveToRecords) {
        await savePrescriptionFromOcr(response);
      }

      setState(() => _isProcessing = false);

      if (mounted) {
        _showResultModal(response);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        _showErrorSnackBar("Error scanning prescription: ${e.toString()}");
      }
    }
  }

  // 2. Show Result Modal with Extracted Text
  void _showResultModal(HealthAssistantResponse response) {
    final suggestedName = response.suggestionData?.title.isNotEmpty == true
        ? response.suggestionData!.title
        : response.chatResponse;
    final TextEditingController textController = TextEditingController(text: suggestedName);
    final palette = AppTheme.colors(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle Bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: palette.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.primary.withValues(alpha: 0.1),
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: palette.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Health Assistant Response",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: palette.textPrimary,
                          ),
                        ),
                        Text(
                          "Review the suggestion and edit the medication name if needed",
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      response.chatResponse.isNotEmpty
                          ? response.chatResponse
                          : 'No text guidance was returned.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: palette.textSecondary,
                      ),
                    ),
                    if (response.suggestionData != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        response.suggestionData!.description,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: palette.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Extracted Text Field (Editable)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassCard(
                  child: TextField(
                    controller: textController,
                    maxLines: null,
                    expands: true,
                    decoration: InputDecoration(
                      hintText: "Extracted text appears here...",
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                      hintStyle: TextStyle(color: palette.textTertiary),
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Add to Meds Button
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final medicationName = textController.text.trim();
                    if (medicationName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text("Please enter medication name"),
                          backgroundColor: palette.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddMedicationScreen(
                          initialMedicationName: medicationName,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline, size: 24),
                  label: const Text(
                    "Add to Medications",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: palette.onPrimary,
                    elevation: 2,
                    shadowColor: palette.primary.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 3. Show Error SnackBar
  void _showErrorSnackBar(String message) {
    final palette = AppTheme.colors(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: palette.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: const Text("Scan Prescription"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(

        ),
        child: Stack(
        children: [
          // Main Content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon Illustration
                  FadeIn(
                    duration: const Duration(milliseconds: 600),
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.primary.withValues(alpha: 0.1),
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: 80,
                        color: palette.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Title
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    delay: const Duration(milliseconds: 100),
                    child: Text(
                      "Scan Your Prescription",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Subtitle
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      "Take a photo of your prescription\nand we'll extract the medication name",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: palette.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  // Scan Button
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    delay: const Duration(milliseconds: 300),
                    child: SizedBox(
                      width: double.infinity,
                      height: 64,
                      child: ElevatedButton.icon(
                        onPressed: _isProcessing ? null : _scanPrescription,
                        icon: Icon(
                          _isProcessing ? Icons.hourglass_empty : Icons.camera_alt,
                          size: 28,
                        ),
                        label: Text(
                          _isProcessing ? "Processing..." : "Open Camera",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: palette.onPrimary,
                          elevation: 4,
                          shadowColor: palette.primary.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tips
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    delay: const Duration(milliseconds: 400),
                    child: GlassCard(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline,
                              color: palette.warning,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Tip: Ensure good lighting and text is clearly visible",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Loading Overlay
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                      strokeWidth: 4,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Extracting text...",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        ),
      ),
    );
  }
}
