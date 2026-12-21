import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:heroicons/heroicons.dart';
import 'package:image/image.dart' as img;
import 'package:camera/camera.dart';
import 'package:customerapp/utils/app_button.dart';
import 'package:flutter/material.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:path_provider/path_provider.dart';

class ProfilePictureScreen extends StatefulWidget {
  const ProfilePictureScreen({super.key});

  @override
  State<ProfilePictureScreen> createState() => _ProfilePictureScreenState();
}

class _ProfilePictureScreenState extends State<ProfilePictureScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isCapturing = false;
  bool _isFrontCamera = true;

  File? _capturedImage;
  bool _showPreview = false;

  // Track if user confirmed (so we don't delete on dispose)
  bool _userConfirmed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();

    // Only cleanup if user did NOT confirm (i.e., they backed out)
    // If confirmed, the file is handed off to the parent screen
    if (!_userConfirmed) {
      _cleanupTempFiles();
    }

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      await _setupCamera(_isFrontCamera);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  Future<void> _setupCamera(bool useFront) async {
    await _controller?.dispose();

    final lensDirection = useFront
        ? CameraLensDirection.front
        : CameraLensDirection.back;

    final camera = _cameras.firstWhere(
      (c) => c.lensDirection == lensDirection,
      orElse: () => _cameras.first,
    );

    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _controller!.initialize();

    if (!mounted) return;

    setState(() {
      _isCameraInitialized = true;
    });
  }
  //
  // Future<String> _getImagePath() async {
  //   final directory = await getApplicationDocumentsDirectory();
  //   final path = directory.path;
  //   return '$path/profile_picture.jpg';
  // }

  Future<String> _getImagePath() async {
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${directory.path}/profile_picture_$timestamp.jpg';
  }

  Future<void> _cleanupTempFiles() async {
    try {
      final directory = await getTemporaryDirectory();
      final dir = Directory(directory.path);
      final files = await dir
          .list()
          .where(
            (file) =>
                file is File &&
                file.path.endsWith('.jpg') &&
                (file.path.contains('profile_picture') ||
                    file.path.contains('_flipped')),
          )
          .toList();

      for (var file in files) {
        if (file is File) {
          await file.delete();
        }
      }
    } catch (e) {
      debugPrint('Cleanup error: $e');
    }
  }

  Future<void> _deleteOldImage() async {
    try {
      final capturedImage = _capturedImage;
      if (capturedImage == null) return;

      if (await capturedImage.exists()) {
        await capturedImage.delete();
      }

      // Also delete any flipped versions
      final flippedPath = capturedImage.path.replaceFirst(
        '.jpg',
        '_flipped.jpg',
      );
      final flippedFile = File(flippedPath);
      if (await flippedFile.exists()) {
        await flippedFile.delete();
      }
    } catch (e) {
      debugPrint('Delete old image error: $e');
    }
  }

  Future<void> _onCapture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (_isCapturing) return;

    setState(() => _isCapturing = true);

    try {
      // Delete any previous captured image
      await _deleteOldImage();

      final imagePath = await _getImagePath();

      final XFile file = await controller.takePicture();

      final File sourceFile = File(file.path);
      final File targetFile = File(imagePath);

      await targetFile.parent.create(recursive: true);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await sourceFile.copy(imagePath);
      await sourceFile.delete();

      File? processedFile;
      if (_isFrontCamera) {
        processedFile = await _flipImageHorizontally(File(imagePath));
      } else {
        processedFile = File(imagePath);
      }

      setState(() {
        _capturedImage = processedFile;
        _showPreview = true;
        _isCapturing = false;
      });
    } catch (e) {
      debugPrint('Capture error: $e');
      setState(() => _isCapturing = false);
    }
  }

  Future<File> _flipImageHorizontally(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) return imageFile;

      final flipped = img.flipHorizontal(image);
      final jpegBytes = img.encodeJpg(flipped, quality: 90);

      final String outputPath = imageFile.path.replaceFirst(
        '.jpg',
        '_flipped.jpg',
      );
      final File outputFile = File(outputPath);
      await outputFile.writeAsBytes(jpegBytes);
      await imageFile.delete();
      await outputFile.rename(imageFile.path);

      return File(imageFile.path);
    } catch (e) {
      debugPrint('Error flipping image: $e');
      return imageFile;
    }
  }

  Future<void> _onSwitchCamera() async {
    if (_cameras.length < 2) return;
    setState(() {
      _isFrontCamera = !_isFrontCamera;
      _isCameraInitialized = false;
    });
    await _setupCamera(_isFrontCamera);
  }

  void _onRetake() {
    setState(() {
      _deleteOldImage();
      _capturedImage = null;
      _showPreview = false;
    });
  }

  void _onContinue() {
    _userConfirmed = true;
    Navigator.of(context).pop(_capturedImage);
  }

  void _onCancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'profile_picture_title'.tr(),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Preview
          _buildCameraPreview(),

          // Face Overlay (only when camera active, not preview)
          if (!_showPreview && _isCameraInitialized) _buildFaceOverlay(),

          // Capture loading indicator
          if (_isCapturing)
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Bottom Controls
          if (!_showPreview) _buildBottomControls(),

          // Preview Bottom Sheet
          if (_showPreview) _buildPreviewSheet(),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isCameraInitialized || _controller == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }
    return CameraPreview(_controller!);
  }

  Widget _buildFaceOverlay() {
    return Center(
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: OvalCutoutPainter(
                        ovalWidth: 280,
                        ovalHeight: 380,
                      ),
                    ),
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: DashedOvalPainter(
                        ovalWidth: 280,
                        ovalHeight: 380,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Positioned(
            right: 0,
            left: 0,
            bottom: 190,
            child: Center(
              child: Text(
                'center_face_within_oval'.tr(),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Cancel Button
              _buildControlButton(
                icon: Icons.close,
                label: 'cancel'.tr(),
                onTap: _onCancel,
                isFlip: false,
              ),

              // Capture Button
              GestureDetector(
                onTap: _onCapture,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Center(
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: const HeroIcon(
                        HeroIcons.camera,
                        color: AppTheme.primaryDark,
                        style: HeroIconStyle.solid,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),

              // Switch Camera Button
              _buildControlButton(
                icon: Icons.flip_camera_ios,
                label: 'switch_camera'.tr(),
                onTap: _onSwitchCamera,
                isFlip: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isFlip,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            child: (isFlip)
                ? Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Image.asset("assets/icons/switch.png"),
                  )
                : Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewSheet() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 80,
                    height: 3,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade700,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                Text(
                  'your_captured_photo'.tr(),
                  style: TextStyle(
                    color: AppTheme.black,
                    fontSize: 16,
                    fontFamily: "InterNew",
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),

                // Photo and Retake row
                Row(
                  children: [
                    // Circular photo preview
                    Container(
                      width: 88,
                      height: 88,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.greyStart.withOpacity(0.7),
                          width: 1.5,
                        ),
                      ),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: _capturedImage != null
                              ? DecorationImage(
                                  image: FileImage(_capturedImage!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          color: _capturedImage == null
                              ? Colors.grey.shade100
                              : null,
                        ),
                        child: _capturedImage == null
                            ? const Icon(
                                Icons.person,
                                color: AppTheme.greyStart,
                                size: 36,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Retake button
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: 200,
                          child: OutlinedButton.icon(
                            onPressed: _onRetake,
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              color: AppTheme.primaryDark,
                              size: 20,
                            ),
                            label: Text(
                              'retake_photo'.tr(),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.black,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppTheme.primaryDark,
                                width: 1,
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(200),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Continue button
                AppButton(text: 'continue_btn'.tr(), onPressed: _onContinue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Dashed Oval Border Painter ───────────────────────────────────────────────

class DashedOvalPainter extends CustomPainter {
  final double ovalWidth;
  final double ovalHeight;

  DashedOvalPainter({required this.ovalWidth, required this.ovalHeight});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.85)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    // Calculate position to center the oval
    final left = (size.width - ovalWidth) / 2;
    final top =
        (size.height - ovalHeight) / 2 -
        20; // Slightly above center for better positioning

    // Create a perfect oval/ellipse
    final rect = Rect.fromLTWH(left, top, ovalWidth, ovalHeight);
    final ovalPath = Path()..addOval(rect);

    const dashWidth = 10.0;
    const dashSpace = 8.0;

    final metrics = ovalPath.computeMetrics().first;
    final length = metrics.length;

    var distance = 0.0;
    while (distance < length) {
      final extractPath = metrics.extractPath(distance, distance + dashWidth);
      canvas.drawPath(extractPath, paint);
      distance += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class OvalCutoutPainter extends CustomPainter {
  final double ovalWidth;
  final double ovalHeight;

  OvalCutoutPainter({required this.ovalWidth, required this.ovalHeight});

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate position to center the oval
    final left = (size.width - ovalWidth) / 2;
    final top =
        (size.height - ovalHeight) / 2 -
        20; // Slightly above center for better positioning

    // Create a path for the entire canvas
    final Path outerPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Create a path for the oval
    final Path ovalPath = Path()
      ..addOval(Rect.fromLTWH(left, top, ovalWidth, ovalHeight));

    // Combine: outer path minus oval path
    final Path finalPath = Path.combine(
      PathOperation.difference,
      outerPath,
      ovalPath,
    );

    // Paint with dark overlay
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    canvas.drawPath(finalPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
