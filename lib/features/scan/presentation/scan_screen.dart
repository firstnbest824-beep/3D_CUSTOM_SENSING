import 'dart:ui' as dart_ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:scanner_app/core/native/camera_controller.dart';
import 'package:scanner_app/core/native/native_camera_view.dart';
import 'package:scanner_app/core/services/motion_service.dart';
import 'package:scanner_app/features/scan/domain/entities/scan_session.dart';
import 'package:scanner_app/features/scan/presentation/providers/scan_controller.dart';
import 'package:scanner_app/features/scan/presentation/widgets/scan_overlay.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  bool _hasPermission = false;
  NativeCameraController? _nativeController;
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final status = await Permission.camera.request();
    // Also request storage just in case, though app-specific storage doesn't explicit permission on clean installs usually
    // await Permission.storage.request(); 
    setState(() {
      _hasPermission = status.isGranted;
    });
  }

  void _onCapturePressed(bool isMoving) async {
    if (isMoving) {
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Hold still to capture!'), backgroundColor: Colors.red, duration: Duration(milliseconds: 500)),
       );
       return;
    }

    if (_nativeController == null) return;
    try {
      final path = await _nativeController!.takePicture();
      if (path != null) {
        await ref.read(scanControllerProvider.notifier).capturePhoto(path);
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Photo saved'), duration: Duration(milliseconds: 500)),
           );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(scanControllerProvider);
    final motionService = ref.watch(motionServiceProvider);

    if (!_hasPermission) {
      return const Scaffold(
        body: Center(child: Text('Camera permission required')),
      );
    }

    return StreamBuilder<bool>(
      stream: motionService.isMovingStream,
      initialData: false,
      builder: (context, snapshot) {
        final isMoving = snapshot.data ?? false;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              // 1. Camera Layer
              NativeCameraView(
                onCreated: (controller) {
                  _nativeController = controller;
                },
              ),
              
              // 2. AR Overlay (Only when scanning)
              if (session?.status == ScanStatus.scanningBefore || session?.status == ScanStatus.scanningAfter)
                const Positioned.fill(child: ScanOverlay()),

              // 2.5 Motion Warning
              if (isMoving && (session?.status == ScanStatus.scanningBefore || session?.status == ScanStatus.scanningAfter))
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.white),
                        SizedBox(width: 8),
                        Text("HOLD STILL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                ),

              // 3. UI Layer
              SafeArea(
                child: Column(
                  children: [
                    _buildTopBar(session),
                    const Spacer(),
                    _buildBottomControls(session, isMoving),
                  ],
                ),
              ),
              
              // 4. Upload Overlay
              if (session?.status == ScanStatus.completed)
                _buildUploadOverlay(session!),
            ],
          ),
        );
      }
    );
  }

  Widget _buildTopBar(ScanSession? session) {
    String title = "Ready";
    if (session != null) {
       switch(session.status) {
         case ScanStatus.idle: title = "Ready"; break;
         case ScanStatus.scanningBefore: title = "Scanning: BEFORE (${session.beforePhotos.length})"; break;
         case ScanStatus.reviewBefore: title = "Review: BEFORE"; break;
         case ScanStatus.scanningAfter: title = "Scanning: AFTER (${session.afterPhotos.length})"; break;
         case ScanStatus.reviewAfter: title = "Review: AFTER"; break;
         case ScanStatus.completed: title = "Session Complete"; break;
       }
    }

    return ClipRRect(
      child: BackdropFilter(
        filter: dart_ui.ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          padding: const EdgeInsets.all(16),
          color: Colors.black.withOpacity(0.3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
               // Settings or other icons could go here
               if (session != null && (session.status == ScanStatus.scanningBefore || session.status == ScanStatus.scanningAfter))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      _isLocked ? "AE/AF LOCKED" : "AE/AF AUTO", 
                      style: TextStyle(color: _isLocked ? Colors.yellow : Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)
                    ),
                  )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(ScanSession? session, bool isMoving) {
    final notifier = ref.read(scanControllerProvider.notifier);
    
    // Use a glassmorphism container for the bottom bar
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: BackdropFilter(
        filter: dart_ui.ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: Container(
          color: Colors.black.withOpacity(0.4),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: _buildControlsContent(notifier, session, isMoving),
        ),
      ),
    );
  }
  
  Widget _buildControlsContent(ScanController notifier, ScanSession? session, bool isMoving) {
    // IDLE
    if (session == null || session.status == ScanStatus.idle) {
      return Center(
        child: FloatingActionButton.extended(
          onPressed: () => notifier.startNewSession(),
          label: const Text("Start New Session"),
          icon: const Icon(Icons.add_a_photo),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
      );
    }

    // SCANNING (Before/After)
    if (session.status == ScanStatus.scanningBefore || session.status == ScanStatus.scanningAfter) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
           // 1. Lock Controls (Left)
           IconButton(
             icon: Icon(_isLocked ? Icons.lock : Icons.lock_open, color: Colors.white),
             onPressed: () async {
               if (_nativeController == null) return;
               
               setState(() {
                 _isLocked = !_isLocked;
               });
               
               if (_isLocked) {
                 await _nativeController!.lockExposure();
                 await _nativeController!.lockFocus();
               } else {
                 await _nativeController!.unlockExposure();
                 await _nativeController!.unlockFocus();
               }
             },
           ),
           
           // 2. CAPTURE (Center)
           GestureDetector(
             onTap: () => _onCapturePressed(isMoving),
             child: Container(
               width: 72, 
               height: 72,
               decoration: BoxDecoration(
                 shape: BoxShape.circle,
                 border: Border.all(color: Colors.white, width: 4),
                 color: isMoving ? Colors.grey.withOpacity(0.5) : Colors.white.withOpacity(0.2),
               ),
               child: Center(
                 child: Container(
                   width: 50, height: 50,
                   decoration: BoxDecoration(
                     shape: BoxShape.circle,
                     color: isMoving ? Colors.grey : Colors.white,
                   ),
                   child: isMoving ? const Icon(Icons.do_not_touch, color: Colors.black) : null,
                 ),
               ),
             ),
           ),
           
           // 3. DONE / Thumbnail (Right)
           // We could show thumbnail here, and DONE button next to it?
           // For simplicity in this layout, let's keep DONE button but style it better.
           Container(
             decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.green),
             child: IconButton(
               icon: const Icon(Icons.check, color: Colors.white),
               onPressed: () {
                 if (session.status == ScanStatus.scanningBefore) {
                   notifier.finishBeforeScan();
                 } else {
                   notifier.finishAfterScan();
                 }
               },
             ),
           ),
        ],
      );
    }

    // REVIEW (Before)
    if (session.status == ScanStatus.reviewBefore) {
      return Center(
        child: FloatingActionButton.extended(
          onPressed: () => notifier.confirmBeforeScan(),
          label: const Text("Start 'After' Scan"),
          icon: const Icon(Icons.arrow_forward),
          backgroundColor: Colors.orange,
        ),
      );
    }
    
    // REVIEW (After)
    if (session.status == ScanStatus.reviewAfter) {
      return Center(
        child: FloatingActionButton.extended(
          onPressed: () {
             notifier.completeSession(); 
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Session Upload Queued")));
          },
          label: const Text("Finish Session"),
          icon: const Icon(Icons.upload),
          backgroundColor: Colors.blue,
        ),
      );
    }
    
    // COMPLETED (Handled by Overlay, but empty placeholder here)
    if (session.status == ScanStatus.completed) {
       return const SizedBox(height: 50); // Spacer
    }

    return const SizedBox.shrink();
  }
  
  Widget _buildUploadOverlay(ScanSession session) {
    // Only show if we are in the upload process
    if (session.uploadStatus == UploadStatus.completed) {
        // Success State
        return Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.85),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.green, size: 80),
                const SizedBox(height: 20),
                const Text("Upload Complete!", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text("Local data cleaned up.", style: TextStyle(color: Colors.grey, fontSize: 16)),
                const SizedBox(height: 40),
                
                // Start New Session Button
                FilledButton.icon(
                  onPressed: () {
                    ref.read(scanControllerProvider.notifier).startNewSession();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text("Start New Session"),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                    textStyle: const TextStyle(fontSize: 16),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  ),
                )
              ],
            ),
          ),
        );
    } else if (session.uploadStatus == UploadStatus.failed) {
        // Failed State
        return Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.85),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 80),
                const SizedBox(height: 20),
                const Text("Upload Failed", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 40),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(scanControllerProvider.notifier).uploadSession();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry Upload"),
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                )
              ],
            ),
          ),
        );
    } else {
        // Processing State (Compressing/Uploading)
        final isCompressing = session.uploadStatus == UploadStatus.compressing;
        final progress = session.uploadProgress;
        
        return Positioned.fill(
          child: Container(
            color: Colors.black.withOpacity(0.7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 100, height: 100,
                  child: CircularProgressIndicator(
                    value: isCompressing ? null : progress,
                    strokeWidth: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  isCompressing ? "Compressing Data..." : "Uploading... ${(progress * 100).toInt()}%",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                ),
                if (!isCompressing)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      "Please wait, do not close the app.",
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
                    ),
                  ),
              ],
            ),
          ),
        );
    }
  }
}
