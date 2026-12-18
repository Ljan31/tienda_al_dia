abstract interface class PinHasher {
  Future<String> hash(String pin);

  Future<bool> verify({required String pin, required String storedHash});
}
