import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:gap/gap.dart';

/// Editor foto profil: geser dan zoom untuk memotong, putar, balik, filter,
/// dan kecerahan. Hasilnya berupa PNG persegi yang dikembalikan lewat
/// `Navigator.pop`, atau `null` kalau pengguna membatalkan.
class PhotoEditorPage extends StatefulWidget {
  const PhotoEditorPage({super.key, required this.bytes});

  final Uint8List bytes;

  static Future<Uint8List?> open(BuildContext context, Uint8List bytes) {
    return Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PhotoEditorPage(bytes: bytes),
      ),
    );
  }

  @override
  State<PhotoEditorPage> createState() => _PhotoEditorPageState();
}

class _PhotoEditorPageState extends State<PhotoEditorPage> {
  /// Ukuran hasil akhir (piksel). Cukup tajam untuk avatar dan tetap ringan disimpan.
  static const _outputSize = 320.0;
  static const _maxScale = 5.0;

  /// Matriks warna 5x4 untuk tiap filter.
  static const _filters = <String, List<double>>{
    'Original': [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0],
    'B&W': [
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0,
      0,
      0,
      1,
      0
    ],
    'Warm': [1.1, 0, 0, 0, 10, 0, 1, 0, 0, 0, 0, 0, 0.9, 0, -10, 0, 0, 0, 1, 0],
    'Cool': [0.9, 0, 0, 0, -10, 0, 1, 0, 0, 0, 0, 0, 1.1, 0, 10, 0, 0, 0, 1, 0],
    'Vivid': [
      1.3,
      -0.1,
      -0.1,
      0,
      0,
      -0.1,
      1.3,
      -0.1,
      0,
      0,
      -0.1,
      -0.1,
      1.3,
      0,
      0,
      0,
      0,
      0,
      1,
      0
    ],
  };

  final GlobalKey _boundaryKey = GlobalKey();
  final TransformationController _controller = TransformationController();

  ui.Image? _source;
  double _side = 300;
  int _turns = 0;
  bool _flipped = false;
  int _filter = 0;
  double _brightness = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
    _decode();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.of(context).size;
    final side = math.min(math.min(size.width - 32, size.height * 0.4), 420.0);
    if (side != _side) {
      _side = side;
      if (_source != null) _resetView();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _decode() async {
    try {
      final image = await decodeImageFromList(widget.bytes);
      if (!mounted) return;
      setState(() => _source = image);
      _resetView();
    } catch (_) {
      if (!mounted) return;
      _message('This file could not be opened as a photo.');
      Navigator.of(context).pop();
    }
  }

  // ---------------------------------------------------------------------------
  // Ukuran dan posisi
  // ---------------------------------------------------------------------------

  /// Ukuran foto setelah diputar.
  Size get _rotated {
    final w = _source!.width.toDouble();
    final h = _source!.height.toDouble();
    return _turns.isOdd ? Size(h, w) : Size(w, h);
  }

  /// Ukuran foto di layar: sisi terpendek sama dengan sisi kotak potong.
  Size get _content {
    final r = _rotated;
    final k = _side / math.min(r.width, r.height);
    return Size(r.width * k, r.height * k);
  }

  /// Tampilkan bagian tengah foto pada zoom awal.
  void _resetView() {
    if (_source == null) return;
    final c = _content;
    _controller.value = Matrix4.translationValues(
        -(c.width - _side) / 2, -(c.height - _side) / 2, 0);
  }

  /// Zoom mengikuti titik tengah kotak potong, tanpa keluar dari batas foto.
  void _setScale(double target) {
    if (_source == null) return;
    final m = _controller.value;
    final current = m.getMaxScaleOnAxis();
    final c = _content;
    final center = _side / 2;
    final cx = (center - m.storage[12]) / current;
    final cy = (center - m.storage[13]) / current;
    final tx =
        (center - cx * target).clamp(_side - c.width * target, 0.0).toDouble();
    final ty =
        (center - cy * target).clamp(_side - c.height * target, 0.0).toDouble();
    _controller.value =
        Matrix4(target, 0, 0, 0, 0, target, 0, 0, 0, 0, 1, 0, tx, ty, 0, 1);
  }

  // ---------------------------------------------------------------------------
  // Aksi
  // ---------------------------------------------------------------------------

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _rotate(int delta) {
    setState(() => _turns = (_turns + delta) % 4);
    _resetView();
  }

  void _resetAll() {
    setState(() {
      _turns = 0;
      _flipped = false;
      _filter = 0;
      _brightness = 0;
    });
    _resetView();
  }

  List<double> _matrix() {
    final m = List<double>.from(_filters.values.elementAt(_filter));
    final offset = _brightness * 255;
    m[4] += offset;
    m[9] += offset;
    m[14] += offset;
    return m;
  }

  Future<void> _done() async {
    if (_saving || _source == null) return;
    setState(() => _saving = true);
    try {
      final boundary = _boundaryKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image =
          await boundary.toImage(pixelRatio: _outputSize / boundary.size.width);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (!mounted) return;
      Navigator.of(context).pop(data!.buffer.asUint8List());
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message('Could not process the photo. Please try another one.');
    }
  }

  // ---------------------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            const Gap(8),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Gap(8),
                    _canvas(),
                    const Gap(10),
                    Text(
                      'Drag to move, pinch or use the slider to zoom',
                      style: AppTextStyles.bodySmallSemiBold
                          .copyWith(color: Colors.white70),
                    ),
                    const Gap(16),
                    if (_source != null) _tools(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
          Expanded(
            child: Text(
              'Edit photo',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyXLargeBold.copyWith(color: Colors.white),
            ),
          ),
          SizedBox(
            width: 72,
            child: _saving
                ? const Center(
                    child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5)),
                  )
                : TextButton(
                    onPressed: _source == null ? null : _done,
                    child: Text('Done',
                        style: AppTextStyles.bodyLargeBold
                            .copyWith(color: AppColors.current.primary500)),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _canvas() {
    if (_source == null) {
      return SizedBox(
        width: _side,
        height: _side,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return SizedBox(
      width: _side,
      height: _side,
      child: Stack(
        children: [
          RepaintBoundary(
            key: _boundaryKey,
            child: ClipRect(
              child: SizedBox(
                width: _side,
                height: _side,
                child: InteractiveViewer(
                  transformationController: _controller,
                  constrained: false,
                  minScale: 1,
                  maxScale: _maxScale,
                  boundaryMargin: EdgeInsets.zero,
                  child: _photo(),
                ),
              ),
            ),
          ),
          // Lingkaran panduan: bagian di luarnya akan terlihat gelap pada avatar bulat.
          IgnorePointer(
              child: CustomPaint(
                  size: Size.square(_side), painter: _CircleGuidePainter())),
        ],
      ),
    );
  }

  Widget _photo() {
    final c = _content;
    final box = _turns.isOdd ? Size(c.height, c.width) : c;
    return SizedBox(
      width: c.width,
      height: c.height,
      child: ColorFiltered(
        colorFilter: ColorFilter.matrix(_matrix()),
        child: Transform.flip(
          flipX: _flipped,
          child: RotatedBox(
            quarterTurns: _turns,
            child: SizedBox(
              width: box.width,
              height: box.height,
              child: Image.memory(widget.bytes,
                  fit: BoxFit.fill, gaplessPlayback: true),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tools() {
    final scale =
        _controller.value.getMaxScaleOnAxis().clamp(1.0, _maxScale).toDouble();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _toolButton(
                  Icons.rotate_left_rounded, 'Rotate left', () => _rotate(3)),
              _toolButton(
                  Icons.rotate_right_rounded, 'Rotate right', () => _rotate(1)),
              _toolButton(Icons.flip_rounded, 'Flip',
                  () => setState(() => _flipped = !_flipped)),
              _toolButton(Icons.restart_alt_rounded, 'Reset', _resetAll),
            ],
          ),
          const Gap(12),
          _sliderRow(
            icon: Icons.zoom_in_rounded,
            value: scale,
            min: 1,
            max: _maxScale,
            onChanged: _setScale,
          ),
          _sliderRow(
            icon: Icons.brightness_6_outlined,
            value: _brightness,
            min: -0.3,
            max: 0.3,
            onChanged: (v) => setState(() => _brightness = v),
          ),
          const Gap(8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const Gap(10),
              itemBuilder: (_, i) => _filterChip(i),
            ),
          ),
          const Gap(24),
        ],
      ),
    );
  }

  Widget _toolButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const Gap(4),
            Text(label,
                style: AppTextStyles.bodySmallSemiBold
                    .copyWith(color: Colors.white70)),
          ],
        ),
      ),
    );
  }

  Widget _sliderRow({
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70),
        Expanded(
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            activeColor: AppColors.current.primary500,
            inactiveColor: Colors.white24,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _filterChip(int index) {
    final selected = _filter == index;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _filter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.current.primary500 : Colors.white12,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          _filters.keys.elementAt(index),
          style: AppTextStyles.bodyMediumBold.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}

/// Menggelapkan area di luar lingkaran dan menggambar garis lingkarannya.
class _CircleGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()
      ..addRect(rect)
      ..addOval(rect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: .55));
    canvas.drawOval(
      rect.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
