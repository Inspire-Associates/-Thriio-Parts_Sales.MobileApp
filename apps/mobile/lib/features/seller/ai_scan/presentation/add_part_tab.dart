/// What the "Add part" page asks its two tabs. The page has the only back
/// button, so it decides about leaving for both.
abstract interface class AddPartTab {
  /// Something is running: stay on this tab until it is done.
  bool get busy;

  /// Leaving would lose something.
  bool get unsaved;

  /// One step back inside the tab. False when there is none.
  bool stepBack();
}
