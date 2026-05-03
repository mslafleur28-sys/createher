import "package:createher/models/dream_girl_profile.dart";
import "package:createher/models/memory_item.dart";
import "package:createher/state/memory_vault_revision.dart";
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

  /// Append a memory from the server (deduped by [MemoryItem.id]).
  void appendMemoryItem(MemoryItem item) {
    if (item.id.isEmpty) return;
    if (_profile.memoryVault.any((m) => m.id == item.id)) return;
    _profile = _profile.copyWith(
      memoryVault: [..._profile.memoryVault, item],
    );
    ProfileStorage.persist(_profile);
    MemoryVaultRevision.bump();
  }

  void removeMemoryItem(String id) {
    if (id.isEmpty) return;
    _profile = _profile.copyWith(
      memoryVault: _profile.memoryVault.where((m) => m.id != id).toList(),
    );
    ProfileStorage.persist(_profile);
    MemoryVaultRevision.bump();
  }
}
