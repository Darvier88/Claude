import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:nfc_manager/nfc_manager.dart';

class TokenRepository {
  const TokenRepository();

  Future<bool> nfcIsEnabled() async {
    // Deshabilitar NFC específicamente para dispositivos iOS
    if (Platform.isIOS) {
      return false;
    }

    bool isAvailable = await NfcManager.instance.isAvailable();
    return isAvailable;
  }

  Future<String?> readToken() async {
    Completer<String?> completer = Completer<String?>();
    bool isAvailable = await nfcIsEnabled();
    if (isAvailable) {
      String? readedToken;
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          debugPrint("NFC Tag Discovered: $tag");
          final intIdList = tag.data["nfca"]["identifier"] as List<int>;
          readedToken =
              intIdList
                  .map((int value) {
                    // Convert each integer to a hexadecimal string and pad with zeros if needed
                    String hex = value.toRadixString(16).padLeft(2, '0');
                    return hex;
                  })
                  .join()
                  .toUpperCase();
          await NfcManager.instance.stopSession();
          completer.complete(readedToken);
        },
      );

      String? resultToken = await completer.future;
      await NfcManager.instance.stopSession();
      return resultToken;
    } else {
      throw Exception("El NFC no está disponible");
    }
  }
}
