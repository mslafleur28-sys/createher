import "package:flutter/foundation.dart";

/// Bumped when the on-disk memory vault changes so UI can rebuild.
abstract final class MemoryVaultRevision {
  static final ValueNotifier<int> listenable = ValueNotifier<int>(0);

  static void bump() {
    listenable.value++;
  }
}
