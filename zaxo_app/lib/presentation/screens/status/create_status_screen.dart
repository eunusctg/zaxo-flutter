import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import 'package:zaxo/core/constants/app_colors.dart';
import 'package:zaxo/core/constants/app_dimensions.dart';
import 'package:zaxo/core/constants/app_animations.dart';
import 'package:zaxo/core/theme/app_theme.dart';
import 'package:zaxo/core/extensions/context_extensions.dart';
import 'package:zaxo/data/models/status_model.dart';
import 'package:zaxo/presentation/blocs/status/status_bloc.dart';
import 'package:zaxo/presentation/blocs/status/status_event.dart';

/// Create status screen with camera, gallery, text, and drawing tools.
class CreateStatusScreen extends StatefulWidget {
  const CreateStatusScreen({super.key});

  @override
  State<CreateStatusScreen> createState() => _CreateStatusScreenState();
}

class _CreateStatusScreenState extends State<CreateStatusScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Text status state
  final TextEditingController _textController = TextEditingController();
  int _selectedBgColor = 0;
  int _selectedFont = 0;
  double _fontSize = 24;

  // Drawing state
  final List<_DrawingPoint> _drawingPoints = [];
  Color _drawingColor = Colors.white;
  double _drawingSize = 4;

  // Camera state
  bool _isRecording = false;

  static const _bgColors = [
    Color(0xFF7C3AED), // Primary purple
    Color(0xFF06D6A0), // Secondary mint
    Color(0xFFF72585), // Tertiary pink
    Color(0xFF1A1A2E), // Dark navy
    Color(0xFF2563EB), // Blue
    Color(0xFFF59E0B), // Amber
    Color(0xFFEF4444), // Red
    Color(0xFF10B981), // Green
    Color(0xFF8B5CF6), // Violet
    Color(0xFF0F172A), // Dark slate
  ];

  static const _fonts = [
    'Outfit',
    'Inter',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Main content area
          Column(
            children: [
              // Top bar
              _buildTopBar(),

              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCameraTab(),
                    _buildTextTab(),
                    _buildDrawingTab(),
                  ],
                ),
              ),
            ],
          ),

          // Gallery picker strip at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildGalleryStrip(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMd,
          vertical: AppDimensions.paddingSm,
        ),
        child: Row(
          children: [
            // Close button
            GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black38,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),

            const Spacer(),

            // Tab selector
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(AppDimensions.radiusXxl),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TabButton(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    isSelected: _tabController.index == 0,
                    onTap: () => _tabController.animateTo(0),
                  ),
                  _TabButton(
                    icon: Icons.text_fields,
                    label: 'Text',
                    isSelected: _tabController.index == 1,
                    onTap: () => _tabController.animateTo(1),
                  ),
                  _TabButton(
                    icon: Icons.brush,
                    label: 'Draw',
                    isSelected: _tabController.index == 2,
                    onTap: () => _tabController.animateTo(2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Camera Tab ───────────────────────────────────────────

  Widget _buildCameraTab() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera viewfinder placeholder
        Container(
          color: AppColors.background,
          child: const Center(
            child: Icon(
              Icons.camera_alt_outlined,
              color: AppColors.textSecondary,
              size: 64,
            ),
          ),
        ),

        // Camera controls
        Positioned(
          bottom: 80,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Gallery button
              GestureDetector(
                onTap: () {
                  // TODO: Open gallery
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(
                      color: Colors.white24,
                    ),
                  ),
                  child: const Icon(
                    Icons.photo_library,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),

              // Capture button with ring animation
              GestureDetector(
                onTap: _capturePhoto,
                onLongPressStart: (_) => _startRecording(),
                onLongPressEnd: (_) => _stopRecording(),
                child: _CaptureButton(isRecording: _isRecording),
              ),

              // Flip camera
              GestureDetector(
                onTap: () {
                  // TODO: Flip camera
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(
                      color: Colors.white24,
                    ),
                  ),
                  child: const Icon(
                    Icons.flip_camera_ios,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _capturePhoto() {
    // TODO: Capture photo
    _postStatus();
  }

  void _startRecording() {
    setState(() => _isRecording = true);
  }

  void _stopRecording() {
    setState(() => _isRecording = false);
    // TODO: Stop recording and post
  }

  // ── Text Tab ─────────────────────────────────────────────

  Widget _buildTextTab() {
    return Column(
      children: [
        // Text editing area
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingLg,
              vertical: AppDimensions.paddingMd,
            ),
            decoration: BoxDecoration(
              gradient: _getTextGradient(),
              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingXl),
                child: TextField(
                  controller: _textController,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: _fontSize,
                    fontWeight: FontWeight.w500,
                    fontFamily: _fonts[_selectedFont],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: 'Type a status...',
                    hintStyle: TextStyle(
                      color: Colors.white54,
                      fontSize: _fontSize,
                      fontFamily: _fonts[_selectedFont],
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Background color picker
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.paddingXs,
          ),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingLg,
            ),
            itemCount: _bgColors.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: AppDimensions.paddingSm),
            itemBuilder: (context, index) {
              final isSelected = index == _selectedBgColor;
              return GestureDetector(
                onTap: () => setState(() => _selectedBgColor = index),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _bgColors[index],
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: Colors.white, width: 3)
                        : null,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: _bgColors[index].withValues(alpha: 0.5),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                ),
              );
            },
          ),
        ),

        // Font and size controls
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingLg,
          ),
          child: Row(
            children: [
              // Font picker
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedFont = (_selectedFont + 1) % _fonts.length;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMd,
                    vertical: AppDimensions.paddingXs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusXxl,
                    ),
                  ),
                  child: Text(
                    _fonts[_selectedFont],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: AppDimensions.paddingMd),

              // Font size slider
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: AppColors.primary,
                    trackHeight: 2,
                  ),
                  child: Slider(
                    value: _fontSize,
                    min: 16,
                    max: 40,
                    onChanged: (val) => setState(() => _fontSize = val),
                  ),
                ),
              ),

              // Post button
              GestureDetector(
                onTap: _postStatus,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMd,
                    vertical: AppDimensions.paddingXs,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusXxl,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.send, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Post',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 80), // Space for gallery strip
      ],
    );
  }

  LinearGradient _getTextGradient() {
    final color = _bgColors[_selectedBgColor];
    return LinearGradient(
      colors: [
        color,
        color.withValues(alpha: 0.7),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  // ── Drawing Tab ──────────────────────────────────────────

  Widget _buildDrawingTab() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Canvas
        GestureDetector(
          onPanStart: (details) {
            setState(() {
              _drawingPoints.add(
                _DrawingPoint(
                  offset: details.localPosition,
                  color: _drawingColor,
                  size: _drawingSize,
                ),
              );
            });
          },
          onPanUpdate: (details) {
            setState(() {
              _drawingPoints.add(
                _DrawingPoint(
                  offset: details.localPosition,
                  color: _drawingColor,
                  size: _drawingSize,
                ),
              );
            });
          },
          onPanEnd: (_) {
            _drawingPoints.add(null); // Break point
          },
          child: CustomPaint(
            painter: _DrawingPainter(points: _drawingPoints),
            size: Size.infinite,
          ),
        ),

        // Drawing tools
        Positioned(
          bottom: 80,
          left: 0,
          right: 0,
          child: _DrawingToolbar(
            selectedColor: _drawingColor,
            selectedSize: _drawingSize,
            onColorChanged: (c) => setState(() => _drawingColor = c),
            onSizeChanged: (s) => setState(() => _drawingSize = s),
            onClear: () => setState(() => _drawingPoints.clear()),
            onPost: _postStatus,
          ),
        ),
      ],
    );
  }

  // ── Gallery Strip ────────────────────────────────────────

  Widget _buildGalleryStrip() {
    return Container(
      height: 64,
      color: Colors.black54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMd,
          vertical: AppDimensions.paddingXs,
        ),
        itemCount: 10, // Placeholder count
        separatorBuilder: (_, __) =>
            const SizedBox(width: AppDimensions.paddingSm),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              // TODO: Select from gallery
            },
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: const Icon(
                Icons.image,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Post Status ──────────────────────────────────────────

  void _postStatus() {
    if (_tabController.index == 1) {
      // Text status
      final text = _textController.text.trim();
      if (text.isEmpty) return;

      context.read<StatusBloc>().add(
            StatusCreated(
              type: StatusType.text,
              content: text,
              bgColor: '#${_bgColors[_selectedBgColor].value.toRadixString(16).substring(2)}',
            ),
          );
    } else {
      // Camera/drawing status
      context.read<StatusBloc>().add(
            const StatusCreated(
              type: StatusType.image,
              content: '',
            ),
          );
    }

    context.pop();
  }
}

// ── Capture Button ─────────────────────────────────────────

class _CaptureButton extends StatefulWidget {
  const _CaptureButton({required this.isRecording});

  final bool isRecording;

  @override
  State<_CaptureButton> createState() => _CaptureButtonState();
}

class _CaptureButtonState extends State<_CaptureButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Animated ring
          if (widget.isRecording)
            AnimatedBuilder(
              animation: _ringController,
              builder: (context, _) {
                final scale = 1.0 + _ringController.value * 0.2;
                final opacity = 1.0 - _ringController.value;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: opacity * 0.6),
                        width: 3,
                      ),
                    ),
                  ),
                );
              },
            ),

          // Button
          AnimatedContainer(
            duration: AppAnimations.durationNormal,
            width: widget.isRecording ? 56 : 72,
            height: widget.isRecording ? 56 : 72,
            decoration: BoxDecoration(
              color: widget.isRecording ? AppColors.error : Colors.white,
              shape: widget.isRecording
                  ? BoxShape.rectangle
                  : BoxShape.circle,
              borderRadius: widget.isRecording
                  ? BorderRadius.circular(AppDimensions.radiusMd)
                  : null,
              border: Border.all(
                color: Colors.white24,
                width: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tab Button ─────────────────────────────────────────────

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppAnimations.durationFast,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingMd,
          vertical: AppDimensions.paddingXs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXxl),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white54,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Drawing Tools ──────────────────────────────────────────

class _DrawingToolbar extends StatelessWidget {
  const _DrawingToolbar({
    required this.selectedColor,
    required this.selectedSize,
    required this.onColorChanged,
    required this.onSizeChanged,
    required this.onClear,
    required this.onPost,
  });

  final Color selectedColor;
  final double selectedSize;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<double> onSizeChanged;
  final VoidCallback onClear;
  final VoidCallback onPost;

  static const _colors = [
    Colors.white,
    Colors.red,
    Colors.orange,
    Colors.yellow,
    Colors.green,
    Colors.blue,
    AppColors.primary,
    AppColors.tertiary,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLg,
        vertical: AppDimensions.paddingSm,
      ),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusXl),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Color picker row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _colors.map((color) {
              final isSelected = color == selectedColor;
              return GestureDetector(
                onTap: () => onColorChanged(color),
                child: Container(
                  width: 28,
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: Colors.white, width: 2)
                        : null,
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: AppDimensions.paddingSm),

          // Size slider + action buttons
          Row(
            children: [
              // Size slider
              SizedBox(
                width: 120,
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: selectedColor,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: selectedColor,
                    trackHeight: 2,
                  ),
                  child: Slider(
                    value: selectedSize,
                    min: 1,
                    max: 12,
                    onChanged: onSizeChanged,
                  ),
                ),
              ),

              const Spacer(),

              // Clear
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white54),
                onPressed: onClear,
              ),

              // Post
              GestureDetector(
                onTap: onPost,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingMd,
                    vertical: AppDimensions.paddingXs,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusXxl,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.send, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'Post',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Drawing Point & Painter ────────────────────────────────

class _DrawingPoint {
  final Offset? offset;
  final Color color;
  final double size;

  _DrawingPoint({
    this.offset,
    required this.color,
    required this.size,
  });
}

class _DrawingPainter extends CustomPainter {
  final List<_DrawingPoint?> points;

  _DrawingPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];

      if (current == null || next == null) continue;

      final paint = Paint()
        ..color = current.color
        ..strokeWidth = current.size
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      canvas.drawLine(current.offset!, next.offset!, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) {
    return oldDelegate.points.length != points.length;
  }
}
