/// A small language model running on the device.
///
/// Everything AI in the app goes through this interface, so the game works
/// the same with no model installed and tests can use a fake.
abstract interface class LocalLlm {
  /// Whether the model file is on the device and ready to load.
  Future<bool> isInstalled();

  /// Downloads the model, reporting progress from 0 to 1.
  Stream<double> install();

  /// Deletes the model file to free space.
  Future<void> uninstall();

  /// Returns the model's reply to a single [prompt].
  Future<String> generate(String prompt);
}
