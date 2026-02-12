import 'package:riverpod/riverpod.dart';
import 'package:session_service.dart';

final sessionProvider = FutureProvider<SessionResponse>((ref) async {
  final image = ref.read(imageProvider);
  final sessionService = SessionService(Dio());

  return await sessionService.createSession(image);
});

final isLoadingProvider = StateProvider<bool>((ref) => false);