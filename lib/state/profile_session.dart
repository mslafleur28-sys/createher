import "package:createher/models/dream_girl_profile.dart";
import "package:createher/state/profile_storage.dart";

/// App-wide profile holder with disk persistence (Ready Player Me URL + sliders + personality).
class ProfileSession {
  ProfileSession._();

  static final ProfileSession instance = ProfileSession._();

  DreamGirlProfile _profile = DreamGirlProfile.empty();

  DreamGirlProfile get profile => _profile;

  set profile(DreamGirlProfile value) {
    _profile = value;
    ProfileStorage.persist(value);
  }

  /// Load saved profile before first frame (optional).
  static Future<void> hydrateFromDisk() async {
    final loaded = await ProfileStorage.load();
    if (loaded != null) {
      instance._profile = loaded;
    }
  }

  void reset() {
    _profile = DreamGirlProfile.empty();
    ProfileStorage.clear();
  }
}
