import 'package:scanner_app/core/services/compression_service.dart';
import 'package:scanner_app/core/services/upload_service.dart';

// Providers
final sessionRepositoryProvider = Provider<SessionRepository>((ref) => SessionRepositoryImpl());
final locationServiceProvider = Provider<LocationService>((ref) => LocationService());
final compressionServiceProvider = Provider<CompressionService>((ref) => CompressionService());
final uploadServiceProvider = Provider<UploadService>((ref) => UploadService());

final scanControllerProvider = StateNotifierProvider<ScanController, ScanSession?>((ref) {
  final repository = ref.watch(sessionRepositoryProvider);
  final motionService = ref.watch(motionServiceProvider);
  final locationService = ref.watch(locationServiceProvider);
  final compressionService = ref.watch(compressionServiceProvider);
  final uploadService = ref.watch(uploadServiceProvider);
  
  return ScanController(
      repository, 
      motionService, 
      locationService,
      compressionService,
      uploadService
  );
});

class ScanController extends StateNotifier<ScanSession?> {
  final SessionRepository _repository;
  final MotionService _motionService;
  final LocationService _locationService;
  final CompressionService _compressionService;
  final UploadService _uploadService;

  ScanController(
      this._repository, 
      this._motionService, 
      this._locationService,
      this._compressionService,
      this._uploadService
  ) : super(null);

  Future<void> startNewSession() async {
    // Get Location (Best effort, don't block too long if null?)
    // User requested "Location Tagging", so we should try to get it.
    final position = await _locationService.getCurrentLocation();
    
    // Create session
    var session = await _repository.createSession();
    
    // Update with location if found
    if (position != null) {
      session = session.copyWith(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    }
    
    // Save initial session state
    await _repository.updateSession(session);
    
    state = session;
    _updateStatus(ScanStatus.scanningBefore);
    _motionService.startListening();
  }

  Future<void> capturePhoto(String path) async {
    if (state == null) return;
    
    // Prevent capture if moving
    if (_motionService.isMoving) {
        throw Exception("Device is moving too much! Hold still.");
    }
    
    final isBefore = state!.status == ScanStatus.scanningBefore;
    final updatedSession = await _repository.savePhoto(state!.id, path, isBefore);
    state = updatedSession;
  }

  Future<void> finishBeforeScan() async {
    if (state == null) return;
    _updateStatus(ScanStatus.reviewBefore);
    _motionService.stopListening();
  }

  Future<void> confirmBeforeScan() async {
    if (state == null) return;
    // Transition to After scan
    _updateStatus(ScanStatus.scanningAfter);
    _motionService.startListening();
  }

  Future<void> finishAfterScan() async {
     if (state == null) return;
    _updateStatus(ScanStatus.reviewAfter);
    _motionService.stopListening();
  }

  Future<void> completeSession() async {
     if (state == null) return;
    _updateStatus(ScanStatus.completed);
    _motionService.stopListening(); 
    
    // Start Upload Process automatically? Or manual?
    // Let's make it callable.
    await uploadSession();
  }
  
  Future<void> uploadSession() async {
      if (state == null) return;
      
      try {
          // 1. Compressing
          state = state!.copyWith(uploadStatus: UploadStatus.compressing, uploadProgress: 0.0);
          await _repository.updateSession(state!);
          
          final zipPath = await _compressionService.createSessionPackage(state!);
          
          // 2. Uploading
          state = state!.copyWith(uploadStatus: UploadStatus.uploading);
          await _repository.updateSession(state!);
          
          await _uploadService.uploadSession(zipPath, onProgress: (progress) {
               state = state!.copyWith(uploadProgress: progress);
               // Don't persist every progress tick to Hive, might be too heavy?
               // But for UI we need it in state.
          });
          
          // 3. Completed
           state = state!.copyWith(uploadStatus: UploadStatus.completed, uploadProgress: 1.0);
           
           // Cleanup: Delete local files and session from DB as requested
           await _repository.deleteSession(state!.id);
           // We keep 'state' in memory so the UI can show "Upload Complete", 
           // but the data is gone from disk.
           
      } catch (e) {
          state = state!.copyWith(uploadStatus: UploadStatus.failed);
          await _repository.updateSession(state!);
          rethrow;
      }
  }

  Future<void> _updateStatus(ScanStatus status) async {
    if (state == null) return;
    // We update session fully or just status? 
    // Repo has updateStatus, but updateSession is safer for full consistency if we use that now.
    // Using updateStatus for now as per old logic, but updateSession handles everything.
    // Let's use updateSession for consistency.
    final updated = state!.copyWith(status: status);
    await _repository.updateSession(updated);
    state = updated;
  }
  
  @override
  void dispose() {
    _motionService.stopListening();
    super.dispose();
  }
}
