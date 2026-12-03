// lib/screens/ar_makeup_screen.dart
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';

class FreyaShadeOption {
  final String name;
  final Color color;

  const FreyaShadeOption({required this.name, required this.color});
}

class FreyaTryProduct {
  final String title;
  final String category; // 'Labial' o 'Rubor'
  final String imageAsset;
  final List<FreyaShadeOption> shades;

  const FreyaTryProduct({
    required this.title,
    required this.category,
    required this.imageAsset,
    required this.shades,
  });
}

class ArMakeupScreen extends StatefulWidget {
  final Color? initialColor;
  final String? initialCategory;
  final VoidCallback? onGoToShop;
  final VoidCallback? onBackToHome;

  const ArMakeupScreen({
    super.key,
    this.initialColor,
    this.initialCategory,
    this.onGoToShop,
    this.onBackToHome,
  });

  @override
  State<ArMakeupScreen> createState() => _ArMakeupScreenState();
}

class _ArMakeupScreenState extends State<ArMakeupScreen> {
  static const crimson = Color(0xFF9E1B24);
  static const crimsonDark = Color(0xFF7B1219);
  static const ink = Color(0xFF1A1817);
  static const cream = Color(0xFFFFF4F1);
  static const blushTint = Color(0xFFFCE6E8);
  static const bgWarm = Color(0xFFFBF8F5);
  static const borderSoft = Color(0xFFEDE4DC);

  final ImagePicker _picker = ImagePicker();
  late final FaceDetector _faceDetector;

  ui.Image? _image;
  Face? _face;
  bool _isLoading = false;
  bool _compareMode = false;

  int _productIndex = 0;
  int _shadeIndex = 0;
  final double _lipIntensity = 0.45;
  final double _blushIntensity = 0.52;

  late final List<FreyaTryProduct> _products = [
    const FreyaTryProduct(
      title: 'Velvet Queen Gloss Stick',
      category: 'Labial',
      imageAsset: 'assets/images/labial.png',
      shades: [
        FreyaShadeOption(name: 'Carmesí Freya', color: Color(0xFF9E1B24)),
        FreyaShadeOption(name: 'Coral Póker', color: Color(0xFFD86A66)),
        FreyaShadeOption(name: 'Berry Reina', color: Color(0xFFC2185B)),
        FreyaShadeOption(name: 'Nude Imperial', color: Color(0xFFC97A6B)),
        FreyaShadeOption(name: 'Vino Ajedrez', color: Color(0xFF6A0F18)),
        FreyaShadeOption(name: 'Ciruela Oscuro', color: Color(0xFF4A0E16)),
      ],
    ),
    const FreyaTryProduct(
      title: 'Rouge Royale Cheek Tint',
      category: 'Rubor',
      imageAsset: 'assets/images/rubor.png',
      shades: [
        FreyaShadeOption(name: 'Coral Suave', color: Color(0xFFE57373)),
        FreyaShadeOption(name: 'Rosa Reina', color: Color(0xFFF06292)),
        FreyaShadeOption(name: 'Durazno Cálido', color: Color(0xFFD9826C)),
        FreyaShadeOption(name: 'Mauve Sutil', color: Color(0xFFC48B9F)),
      ],
    ),
  ];

  FreyaTryProduct get _currentProduct => _products[_productIndex];

  FreyaShadeOption get _currentShade {
    final list = _currentProduct.shades;
    final idx = _shadeIndex.clamp(0, list.length - 1);
    return list[idx];
  }

  @override
  void initState() {
    super.initState();
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: true,
        performanceMode: FaceDetectorMode.accurate,
      ),
    );
    _syncFromProps(widget.initialColor, widget.initialCategory);
  }

  @override
  void didUpdateWidget(covariant ArMakeupScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialColor != oldWidget.initialColor ||
        widget.initialCategory != oldWidget.initialCategory) {
      _syncFromProps(widget.initialColor, widget.initialCategory);
    }
  }

  void _syncFromProps(Color? color, String? category) {
    if (color == null) return;
    final cat = (category ?? '').toLowerCase();
    final isBlush = cat.contains('rubor') || cat.contains('blush');
    final targetProdIdx = isBlush ? 1 : 0;

    final shades = _products[targetProdIdx].shades;
    final foundIdx =
        shades.indexWhere((s) => s.color.toARGB32() == color.toARGB32());

    setState(() {
      _productIndex = targetProdIdx;
      _shadeIndex = foundIdx >= 0 ? foundIdx : 0;
    });
  }

  @override
  void dispose() {
    _faceDetector.close();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1400,
      imageQuality: 90,
    );
    if (picked == null) return;

    setState(() {
      _isLoading = true;
      _face = null;
      _compareMode = false;
    });

    try {
      final bytes = await File(picked.path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();

      final inputImage = InputImage.fromFilePath(picked.path);
      final faces = await _faceDetector.processImage(inputImage);

      if (!mounted) return;
      setState(() {
        _image = frame.image;
        _face = faces.isNotEmpty ? faces.first : null;
        _isLoading = false;
      });

      if (faces.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: crimson,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            content: const Text(
              'No detectamos un rostro claro. Intenta con otra foto.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: crimson,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          content: Text('Error al cargar la foto: $e'),
        ),
      );
    }
  }

  void _cycleProduct() {
    setState(() {
      _productIndex = (_productIndex + 1) % _products.length;
      _shadeIndex = 0;
    });
  }

  Color _effectiveLipColor() {
    if (_compareMode) return Colors.transparent;
    if (_currentProduct.category.toLowerCase().contains('rubor')) {
      return _products[0].shades.first.color;
    }
    return _currentShade.color;
  }

  double _effectiveLipOpacity() {
    if (_compareMode) return 0.0;
    return _currentProduct.category.toLowerCase().contains('rubor')
        ? 0.0
        : _lipIntensity;
  }

  Color _effectiveBlushColor() {
    if (_compareMode) return Colors.transparent;
    if (_currentProduct.category.toLowerCase().contains('rubor')) {
      return _currentShade.color;
    }
    return _products[1].shades.first.color;
  }

  double _effectiveBlushOpacity() {
    if (_compareMode) return 0.0;
    return _currentProduct.category.toLowerCase().contains('rubor')
        ? _blushIntensity
        : 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Scaffold(
        backgroundColor: bgWarm,
        body: Column(
          children: [
            _topBar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(child: _photoStage()),
              ),
            ),
            _shadesStrip(),
            const SizedBox(height: 12),
            _productDock(),
            const SizedBox(height: 88),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(side: BorderSide(color: borderSoft)),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onBackToHome ??
                      () => _pickPhoto(ImageSource.gallery),
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: crimson,
                    ),
                  ),
                ),
              ),
            ),
            const Text(
              'Freya',
              style: TextStyle(
                fontFamily: 'Grand Hotel',
                fontSize: 34,
                color: crimson,
                height: 1.0,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: _image != null
                  ? OutlinedButton(
                      onPressed: () =>
                          setState(() => _compareMode = !_compareMode),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _compareMode ? Colors.white : crimson,
                        backgroundColor: _compareMode ? crimson : Colors.white,
                        side: BorderSide(
                          color:
                              _compareMode ? crimson : const Color(0xFFE5B8BC),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Compare',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : Material(
                      color: cream,
                      shape: const CircleBorder(
                        side: BorderSide(color: Color(0xFFE5B8BC)),
                      ),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _pickPhoto(ImageSource.camera),
                        child: const SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(
                            Icons.camera_alt_outlined,
                            size: 20,
                            color: crimson,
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

  Widget _photoStage() {
    if (_isLoading) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: crimson),
          SizedBox(height: 12),
          Text(
            'Detectando rasgos...',
            style: TextStyle(color: Color(0xFF5D534E)),
          ),
        ],
      );
    }

    if (_image == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cream, blushTint, Color(0xFFF8EFEA)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFEBD4CE)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x149E1B24),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.85),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5B8BC)),
              ),
              child: const Icon(
                Icons.face_retouching_natural_rounded,
                size: 36,
                color: crimson,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sube tu foto',
              style: TextStyle(
                fontFamily: 'Grand Hotel',
                fontSize: 36,
                color: ink,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Elige una foto de tu galería o toma una selfie para probar '
              'tonos de labial y rubor al instante.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: Color(0xFF5D534E),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: crimson,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded, size: 18),
                  label: const Text(
                    'Galería',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: crimson,
                    side: const BorderSide(color: Color(0xFFE5B8BC), width: 1.3),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  onPressed: () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text(
                    'Cámara',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onLongPressStart: (_) => setState(() => _compareMode = true),
      onLongPressEnd: (_) => setState(() => _compareMode = false),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: borderSoft, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x184A0E16),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: AspectRatio(
            aspectRatio: _image!.width / _image!.height,
            child: CustomPaint(
              painter: _FreyaTryOnPainter(
                image: _image!,
                face: _face,
                lipColor: _effectiveLipColor(),
                lipOpacity: _effectiveLipOpacity(),
                blushColor: _effectiveBlushColor(),
                blushOpacity: _effectiveBlushOpacity(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _shadesStrip() {
    final shades = _currentProduct.shades;
    final activeIdx = _shadeIndex.clamp(0, shades.length - 1);

    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: shades.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final isSelected = i == activeIdx;
          final shade = shades[i];
          return GestureDetector(
            onTap: () => setState(() => _shadeIndex = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: isSelected ? 52 : 44,
              height: isSelected ? 52 : 44,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? crimson : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: shade.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _productDock() {
    final p = _currentProduct;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderSoft),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: cream,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Image.asset(
                    p.imageAsset,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.spa, color: crimson),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: blushTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          p.category,
                          style: const TextStyle(
                            color: crimson,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${p.title} · ${_currentShade.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _cycleProduct,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: cream,
                    foregroundColor: crimson,
                    side: const BorderSide(color: Color(0xFFE5B8BC)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Cambiar',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: widget.onGoToShop,
              style: FilledButton.styleFrom(
                backgroundColor: crimson,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Ver producto',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FreyaTryOnPainter extends CustomPainter {
  final ui.Image image;
  final Face? face;
  final Color lipColor;
  final double lipOpacity;
  final Color blushColor;
  final double blushOpacity;

  _FreyaTryOnPainter({
    required this.image,
    required this.face,
    required this.lipColor,
    required this.lipOpacity,
    required this.blushColor,
    required this.blushOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    paintImage(
      canvas: canvas,
      rect: Offset.zero & size,
      image: image,
      fit: BoxFit.fill,
    );

    if (face == null) return;

    final scaleX = size.width / image.width;
    final scaleY = size.height / image.height;
    Offset mapPoint(Point<int> p) => Offset(p.x * scaleX, p.y * scaleY);

    final faceWidth = face!.boundingBox.width * scaleX;

    if (blushOpacity > 0) {
      final leftCheek = face!.contours[FaceContourType.leftCheek]?.points;
      final rightCheek = face!.contours[FaceContourType.rightCheek]?.points;

      Offset? avgPoint(List<Point<int>>? pts) {
        if (pts == null || pts.isEmpty) return null;
        double sumX = 0;
        double sumY = 0;
        for (final p in pts) {
          sumX += p.x * scaleX;
          sumY += p.y * scaleY;
        }
        return Offset(sumX / pts.length, sumY / pts.length);
      }

      final blushPaint = Paint()
        ..color = blushColor.withValues(alpha: blushOpacity.clamp(0.0, 0.75))
        ..blendMode = BlendMode.srcOver
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, faceWidth * 0.11);

      final leftCenter = avgPoint(leftCheek);
      if (leftCenter != null) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(leftCenter.dx, leftCenter.dy - faceWidth * 0.03),
            width: faceWidth * 0.28,
            height: faceWidth * 0.18,
          ),
          blushPaint,
        );
      }

      final rightCenter = avgPoint(rightCheek);
      if (rightCenter != null) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(rightCenter.dx, rightCenter.dy - faceWidth * 0.03),
            width: faceWidth * 0.28,
            height: faceWidth * 0.18,
          ),
          blushPaint,
        );
      }
    }

    if (lipOpacity > 0) {
      final lipPaint = Paint()
        ..color = lipColor.withValues(alpha: lipOpacity)
        ..blendMode = BlendMode.multiply
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

      _drawLipSegment(
        canvas,
        face!.contours[FaceContourType.upperLipTop]?.points,
        face!.contours[FaceContourType.upperLipBottom]?.points,
        mapPoint,
        lipPaint,
      );

      _drawLipSegment(
        canvas,
        face!.contours[FaceContourType.lowerLipTop]?.points,
        face!.contours[FaceContourType.lowerLipBottom]?.points,
        mapPoint,
        lipPaint,
      );
    }
  }

  void _drawLipSegment(
    Canvas canvas,
    List<Point<int>>? top,
    List<Point<int>>? bottom,
    Offset Function(Point<int>) mapPoint,
    Paint paint,
  ) {
    if (top == null || bottom == null || top.isEmpty || bottom.isEmpty) return;

    final path = Path();
    final start = mapPoint(top.first);
    path.moveTo(start.dx, start.dy);

    for (final pt in top.skip(1)) {
      final mapped = mapPoint(pt);
      path.lineTo(mapped.dx, mapped.dy);
    }
    for (final pt in bottom.reversed) {
      final mapped = mapPoint(pt);
      path.lineTo(mapped.dx, mapped.dy);
    }
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FreyaTryOnPainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.face != face ||
        oldDelegate.lipColor != lipColor ||
        oldDelegate.lipOpacity != lipOpacity ||
        oldDelegate.blushColor != blushColor ||
        oldDelegate.blushOpacity != blushOpacity;
  }
}