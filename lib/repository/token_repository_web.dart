class TokenRepository {
  const TokenRepository();

  Future<bool> nfcIsEnabled() async {
    // NFC not available on web
    return false;
  }

  Future<String?> readToken() async {
    throw Exception("El NFC no está disponible en web");
  }
}
