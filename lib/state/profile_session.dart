import "package:createher/models/dream_girl_profile.dart";

/// Simple app-wide holder for the skeleton flow (replace with persistence later).
class ProfileSession {
  ProfileSession._();

  static final ProfileSession instance = ProfileSession._();

  DreamGirlProfile profile = DreamGirlProfile.empty();

  void reset() {
    profile = DreamGirlProfile.empty();
  }
}
