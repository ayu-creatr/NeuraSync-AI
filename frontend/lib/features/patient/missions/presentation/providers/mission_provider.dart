import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/mission_model.dart';
import '../../data/mission_repository.dart';

class MissionState {
  final bool isLoading;
  final List<MissionModel> missions;
  final MissionSessionModel? activeSession;
  final String? errorMessage;

  const MissionState({
    required this.isLoading,
    required this.missions,
    this.activeSession,
    this.errorMessage,
  });

  factory MissionState.initial() => const MissionState(
        isLoading: false,
        missions: [],
      );

  MissionState copyWith({
    bool? isLoading,
    List<MissionModel>? missions,
    MissionSessionModel? activeSession,
    String? errorMessage,
  }) {
    return MissionState(
      isLoading: isLoading ?? this.isLoading,
      missions: missions ?? this.missions,
      activeSession: activeSession ?? this.activeSession,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final missionRepositoryProvider = Provider<MissionRepository>((ref) {
  return FakeMissionRepository();
});

final missionNotifierProvider = StateNotifierProvider<MissionNotifier, MissionState>((ref) {
  final repo = ref.watch(missionRepositoryProvider);
  return MissionNotifier(repo);
});

class MissionNotifier extends StateNotifier<MissionState> {
  final MissionRepository _repo;

  MissionNotifier(this._repo) : super(MissionState.initial()) {
    fetchMissions();
  }

  Future<void> fetchMissions() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final results = await _repo.getTodayMissions();
      state = state.copyWith(isLoading: false, missions: results);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<MissionSessionModel?> startSession(String missionId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final session = await _repo.startSession(missionId);
      state = state.copyWith(isLoading: false, activeSession: session);
      await fetchMissions(); // reload updated list
      return session;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> completeSession(String sessionId, double score) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repo.completeSession(sessionId, score);
      state = state.copyWith(isLoading: false, activeSession: null);
      await fetchMissions(); // reload completed state
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void cancelActiveSession() {
    state = state.copyWith(activeSession: null);
  }
}
