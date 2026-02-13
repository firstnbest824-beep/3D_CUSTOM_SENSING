import 'dart:ui' as dart_ui;
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../depth/depth_provider.dart';
import '../../../geometry/clean_model_estimator.dart';
import '../../../geometry/dirty_grid_builder.dart';
import '../../../geometry/dirty_rim_projector.dart';
import '../../../geometry/dirty_volume_estimator.dart';
import '../../../geometry/math_vec3.dart';
import '../../../scan/scan_data.dart';
import '../../../scan/scan_phase.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  static const bool _useArCoreCameraPreview = true;
  bool _isCapturing = false;
  bool _isLocked = false;
  bool _isComplete = false;
  double? _estimatedVolumeCm3;
  final ScanData _scanData = ScanData();

  late final AnimationController _pulseController;
  late final DepthProvider _depthProvider;
  late final CleanModelEstimator _cleanModelEstimator;
  late final DirtyRimProjector _dirtyRimProjector;
  late final DirtyGridBuilder _dirtyGridBuilder;
  late final DirtyVolumeEstimator _dirtyVolumeEstimator;
  bool _cameraLayerLogged = false;

  bool get _isBeforeCaptured => _scanData.dirtyPointsWorld.isNotEmpty;
  double? get _estimatedVolume => _estimatedVolumeCm3;
  double get debugDirtyVolumeCm3 => _scanData.dirtyVolumeCm3 ?? 0.0;
  double get debugCoverage => _scanData.dirtyGrid?.coverage ?? 0.0;

  @visibleForTesting
  void debugOverrideCoverageAndVolume({
    required double coverage,
    required double dirtyVolumeCm3,
  }) {
    _scanData.dirtyGrid = HeightGrid(
      delta: 0.01,
      nx: 10,
      ny: 10,
      minD: List<double>.filled(100, double.infinity),
      filledCells: 0,
      coverage: coverage,
      minMinD: null,
      meanMinD: null,
      maxMinD: null,
    );
    _scanData.dirtyVolumeCm3 = dirtyVolumeCm3;
    if (mounted) {
      setState(() {});
    }
  }

  Map<String, double> _sampleZStats(List<Vec3> points) {
    if (points.isEmpty) {
      return <String, double>{'min': 0, 'max': 0, 'mean': 0};
    }
    final int n = points.length < 100 ? points.length : 100;
    double minZ = points.first.z;
    double maxZ = points.first.z;
    double sum = 0;
    for (int i = 0; i < n; i++) {
      final double z = points[i].z;
      if (z < minZ) {
        minZ = z;
      }
      if (z > maxZ) {
        maxZ = z;
      }
      sum += z;
    }
    return <String, double>{'min': minZ, 'max': maxZ, 'mean': sum / n};
  }

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _depthProvider = MockDepthProvider();
    _cleanModelEstimator = const CleanModelEstimator();
    _dirtyRimProjector = const DirtyRimProjector();
    _dirtyGridBuilder = const DirtyGridBuilder();
    _dirtyVolumeEstimator = const DirtyVolumeEstimator();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    if (_isCapturing || _isComplete) {
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      await Future.wait(<Future<void>>[
        _runPipelineByStep(),
        Future<void>.delayed(const Duration(milliseconds: 700)),
      ]);
    } catch (e) {
      debugPrint('Capture pipeline failed: $e');
    } finally {
      if (!mounted) {
        return;
      }
      setState(() {
        _isCapturing = false;
      });
    }
  }

  Future<void> _runPipelineByStep() async {
    if (!_isBeforeCaptured) {
      await _captureDirty();
      return;
    }

    await _captureCleanAndCompute();
  }

  Future<void> _captureDirty() async {
    final points = await _depthProvider.capturePointsWorld(
      phase: ScanPhase.beforeDirty,
      maxPoints: 9000,
    );
    _scanData.dirtyPointsWorld = List<Vec3>.from(points);
    _scanData.dirtyPrep = null;
    _scanData.dirtyGrid = null;
    _scanData.dirtyVolumeCm3 = null;
    _estimatedVolumeCm3 = null;
    _isComplete = false;

    if (kDebugMode) {
      final stats = _sampleZStats(_scanData.dirtyPointsWorld);
      final debugProvider = _depthProvider is MockDepthProvider
          ? _depthProvider
          : null;
      debugPrint(
        '[A] phase=${ScanPhase.beforeDirty} dirtyCount=${_scanData.dirtyPointsWorld.length} '
        'z(min=${stats['min']!.toStringAsFixed(5)}, '
        'max=${stats['max']!.toStringAsFixed(5)}, '
        'mean=${stats['mean']!.toStringAsFixed(5)}) '
        'seed=${debugProvider?.lastSeed} captureIndex=${debugProvider?.captureIndex}',
      );
    }

    if (_scanData.cleanModel != null) {
      _buildDirtyPrepAndGrid(trigger: 'A');
    } else if (kDebugMode) {
      debugPrint('[A-PREP] skipped: cleanModel is null (Part2 expected path)');
    }

    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _captureCleanAndCompute() async {
    final points = await _depthProvider.capturePointsWorld(
      phase: ScanPhase.afterClean,
      maxPoints: 9000,
    );
    _scanData.cleanPointsWorld = List<Vec3>.from(points);

    if (kDebugMode) {
      final stats = _sampleZStats(_scanData.cleanPointsWorld);
      final debugProvider = _depthProvider is MockDepthProvider
          ? _depthProvider
          : null;
      debugPrint(
        '[B] cleanCount=${_scanData.cleanPointsWorld.length} '
        'phase=${ScanPhase.afterClean} '
        'z(min=${stats['min']!.toStringAsFixed(5)}, '
        'max=${stats['max']!.toStringAsFixed(5)}, '
        'mean=${stats['mean']!.toStringAsFixed(5)}) '
        'seed=${debugProvider?.lastSeed} captureIndex=${debugProvider?.captureIndex}',
      );
    }

    try {
      final model = await _cleanModelEstimator.estimate(_scanData.cleanPointsWorld);
      _scanData.cleanModel = model;
      _estimatedVolumeCm3 = 0;
      _isComplete = true;

      if (kDebugMode) {
        final area = model.sizeX * model.sizeY;
        final fullM3 = area * model.dFull;
        debugPrint(
          '[C] sizeX=${model.sizeX.toStringAsFixed(4)} sizeY=${model.sizeY.toStringAsFixed(4)} '
          'dFull=${model.dFull.toStringAsFixed(4)} area=${area.toStringAsFixed(6)} '
          'fullVolumeM3=${fullM3.toStringAsFixed(6)}',
        );
        debugPrint(
          '[C] rimPlane(n=${model.rimPlane.n}, d=${model.rimPlane.d.toStringAsFixed(6)}) '
          'bottomPlane(d=${model.bottomPlane.d.toStringAsFixed(6)})',
        );
        final dot = model.rimPlane.n.dot(model.bottomPlane.n);
        debugPrint('[C] rimBottomDot=${dot.toStringAsFixed(6)} (parallelity check)');
      }
      if (_scanData.dirtyPointsWorld.isNotEmpty) {
        _buildDirtyPrepAndGrid(trigger: 'C-POST');
      } else if (kDebugMode) {
        debugPrint('[C-POST] skipped: no dirtyPointsWorld to post-process');
      }
    } catch (e) {
      debugPrint(
        '[C] CLEAN model estimation failed: $e',
      );
      _scanData.cleanModel = null;
      _estimatedVolumeCm3 = 0;
      _isComplete = true;
    }

    if (!mounted) {
      return;
    }
    setState(() {});
  }

  void _reset() {
    if (kDebugMode) {
      debugPrint(
        '[R] before reset dirty=${_scanData.dirtyPointsWorld.length} '
        'clean=${_scanData.cleanPointsWorld.length} hasCleanModel=${_scanData.cleanModel != null} '
        'hasDirtyPrep=${_scanData.dirtyPrep != null} hasDirtyGrid=${_scanData.dirtyGrid != null} '
        'hasDirtyVol=${_scanData.dirtyVolumeCm3 != null}',
      );
    }
    _scanData.reset();
    if (_depthProvider is ResettableDepthProvider) {
      (_depthProvider as ResettableDepthProvider).reset();
    }

    setState(() {
      _isCapturing = false;
      _isComplete = false;
      _estimatedVolumeCm3 = null;
    });
    if (kDebugMode) {
      debugPrint(
        '[R] after reset dirty=${_scanData.dirtyPointsWorld.length} '
        'clean=${_scanData.cleanPointsWorld.length} hasCleanModel=${_scanData.cleanModel != null} '
        'hasDirtyPrep=${_scanData.dirtyPrep != null} hasDirtyGrid=${_scanData.dirtyGrid != null} '
        'hasDirtyVol=${_scanData.dirtyVolumeCm3 != null}',
      );
    }
  }

  void _buildDirtyPrepAndGrid({required String trigger}) {
    final model = _scanData.cleanModel;
    if (model == null) {
      if (kDebugMode) {
        debugPrint('[$trigger-PREP] skipped: cleanModel is null');
      }
      return;
    }
    final prep = _dirtyRimProjector.project(
      dirtyPointsWorld: _scanData.dirtyPointsWorld,
      rimPlane: model.rimPlane,
      sizeX: model.sizeX,
      sizeY: model.sizeY,
      dFull: model.dFull,
    );
    _scanData.dirtyPrep = prep;
    final grid = _dirtyGridBuilder.build(
      projected: prep.projected,
      sizeX: model.sizeX,
      sizeY: model.sizeY,
    );
    _scanData.dirtyGrid = grid;
    final volumeCm3 = _dirtyVolumeEstimator.estimateVolumeCm3(
      grid: grid,
      dFull: model.dFull,
    );
    _scanData.dirtyVolumeCm3 = volumeCm3;
    if (kDebugMode) {
      debugPrint(
        '[$trigger-PREP] created usable=${prep.usablePoints}/${prep.totalInputPoints} '
        'ratio=${prep.usableRatio.toStringAsFixed(4)}',
      );
      debugPrint(
        '[$trigger-GRID] created nx=${grid.nx} ny=${grid.ny} filled=${grid.filledCells} '
        'coverage=${grid.coverage.toStringAsFixed(4)}',
      );
      debugPrint('[$trigger-VOL] stored dirtyVolumeCm3=${volumeCm3.toStringAsFixed(1)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildCameraLayer(),
          _buildTopBar(),
          if (!_isCapturing && _estimatedVolume == null) _buildStepGuide(),
          if (_isCapturing) _buildLoadingOverlay(),
          if (_estimatedVolume != null) _buildResultOverlay(),
          if (_estimatedVolume == null && !_isCapturing)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomControls(),
            ),
        ],
      ),
    );
  }

  Widget _buildCameraLayer() {
    if (!kIsWeb && Platform.isAndroid) {
      final String viewType = _useArCoreCameraPreview
          ? 'arcore-camera-view'
          : 'native-camera-view';
      if (kDebugMode && !_cameraLayerLogged) {
        _cameraLayerLogged = true;
        debugPrint('[CAMERA] Using Android PlatformView $viewType');
      }
      return Positioned.fill(
        child: AndroidView(
          viewType: viewType,
          layoutDirection: TextDirection.ltr,
        ),
      );
    }

    return _buildMockCamera();
  }

  Widget _buildMockCamera() {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E293B),
              Color(0xFF0F172A),
            ],
          ),
        ),
        child: Center(
          child: Text(
            'CAMERA PREVIEW (UI MOCK)',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    final stepText = !_isBeforeCaptured
        ? 'Step 1 of 2'
        : _estimatedVolume == null
            ? 'Step 2 of 2'
            : 'Complete';

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ClipRRect(
        child: BackdropFilter(
          filter: dart_ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 8,
              20,
              16,
            ),
            color: Colors.black.withValues(alpha: 0.3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RAIN GUTTER SCAN',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stepText,
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isLocked = !_isLocked;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: _isLocked
                          ? Colors.orange.withValues(alpha: 0.8)
                          : Colors.white10,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _isLocked ? Colors.orange : Colors.white24,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isLocked ? Icons.lock : Icons.lock_open,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          _isLocked ? 'LOCKED' : 'AUTO',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepGuide() {
    final isBefore = !_isBeforeCaptured;
    final text = isBefore ? 'Capture BEFORE cleaning' : 'Capture AFTER cleaning';
    final color = isBefore ? Colors.blue : Colors.green;

    return Positioned(
      top: MediaQuery.of(context).padding.top + 80,
      left: 20,
      right: 20,
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Opacity(
            opacity: 0.6 + _pulseController.value * 0.4,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isBefore ? Icons.camera_alt : Icons.cleaning_services,
                color: color,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    final isBefore = !_isBeforeCaptured;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      child: BackdropFilter(
        filter: dart_ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: const EdgeInsets.fromLTRB(30, 25, 30, 50),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            border: Border(
              top: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                key: const Key('capture_button'),
                onTap: _capture,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: (isBefore ? Colors.blue : Colors.green)
                            .withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isBefore ? Colors.blue : Colors.green,
                      ),
                      child: Icon(
                        isBefore ? Icons.camera_alt : Icons.check_circle,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isBefore ? 'TAP TO CAPTURE BEFORE' : 'TAP TO CAPTURE AFTER',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(color: Colors.blue, strokeWidth: 3),
              ),
              SizedBox(height: 24),
              Text(
                'Processing UI Flow...',
                style: TextStyle(
                  color: Colors.white,
                  letterSpacing: 1.5,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultOverlay() {
    final grid = _scanData.dirtyGrid;
    final raw = _scanData.dirtyVolumeCm3 ?? 0.0;
    final volumeToShow = (grid == null || grid.coverage < 0.10) ? 0.0 : raw;
    if (kDebugMode && (grid == null || grid.coverage < 0.10)) {
      debugPrint(
        '[VOL-GATE] coverage too low (coverage=${grid?.coverage}), forcing 0',
      );
    }
    return Positioned.fill(
      child: BackdropFilter(
        filter: dart_ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          color: Colors.black.withValues(alpha: 0.85),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green.withValues(alpha: 0.15),
                    border: Border.all(color: Colors.green, width: 3),
                  ),
                  child: const Icon(Icons.check, color: Colors.green, size: 50),
                ),
                const SizedBox(height: 30),
                const Text(
                  'SCAN COMPLETE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withValues(alpha: 0.08),
                        Colors.white.withValues(alpha: 0.02),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'REMOVED VOLUME',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        volumeToShow.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'cm3',
                        style: TextStyle(color: Colors.white54, fontSize: 18),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                ElevatedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('NEW SCAN'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
