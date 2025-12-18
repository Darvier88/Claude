import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:token_app/constants/api_constant.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:http/http.dart' as http;
import 'package:token_app/models/order.dart';
import 'package:token_app/models/reports.dart';
import 'package:token_app/models/store.dart';
import 'package:token_app/models/tickets.dart' as ticket_responses;
import 'package:token_app/repository/secure_storage_repository.dart';
import 'package:token_app/helpers/save_file.dart';

class PaymentApiException implements Exception {
  final String message;
  final int? statusCode;
  PaymentApiException(this.message, {this.statusCode});
}

class PaymentApiPermanentException extends PaymentApiException {
  PaymentApiPermanentException(super.message, {super.statusCode});
}

class PaymentApiTransientException extends PaymentApiException {
  PaymentApiTransientException(super.message, {super.statusCode});
}

class ApiRepository {
  final SecureStorageRepository _secureStorageRepository;

  ApiRepository(this._secureStorageRepository);

  Future<Map<String, String>> _getHeader() async {
    final headers = <String, String>{'Content-Type': 'application/json; charset=UTF-8'};

    final String? token = await _secureStorageRepository.getSessionToken();

    if (token != null) {
      headers['Authorization'] = token;
    }

    return headers;
  }

  Future<LoginResponse> isValidSession(String jwt) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.validateSessionEndpoint),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return LoginResponse.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception("No se pudo validad la sesion");
    } else {
      throw Exception(
        "No se pudo validar la sesion\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<LoginResponse> login(String username, String password) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.loginEndpoint),
      body: {"username": username, "password": password},
    );
    if (response.statusCode == 200) {
      return LoginResponse.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception(
        "Error al iniciar sesión\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<AttenderLoginResponse> isValidSessionAttender(String jwt) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.validateSessionAttenderEndpoint),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return AttenderLoginResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else if (response.statusCode == 401) {
      final errorBody = jsonDecode(response.body);
      final errorMessage = errorBody['error'] ?? 'Token inválido';

      if (errorMessage == 'Token invalido - sesión caducada' ||
          errorMessage == 'Cuenta no válida') {
        throw Exception('LOGOUT_REQUIRED: $errorMessage');
      }
      throw Exception(errorMessage);
    } else if (response.statusCode == 404) {
      throw Exception("No se pudo validad la sesion");
    } else {
      throw Exception(
        "No se pudo validar la sesion\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<AttenderLoginResponse> loginAttender(String username, String password) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.loginAttenderEndpoint),
      body: {"email": username, "password": password},
    );
    if (response.statusCode == 200) {
      return AttenderLoginResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else if (response.statusCode == 404) {
      throw Exception("Correo o contraseña incorrecta.");
    } else if (response.statusCode == 401) {
      throw Exception("Correo o contraseña incorrecta.");
    } else if (response.statusCode == 403) {
      throw Exception("Por favor, verifique su correo electrónico.");
    } else if (response.statusCode == 500) {
      throw Exception("Correo o contraseña incorrecta.");
    } else {
      throw Exception(
        "Error al iniciar sesión\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Event> getEventById(String eventId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.eventEndpoint, {"id": eventId}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return Event.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception("El evento que está buscando no existe");
    } else {
      throw Exception(
        "No se pudo obtener el evento\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<bool> validateEventCode(String eventId, String code) async {
    final body = {"event_id": eventId, "code": code};

    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.validateEventCodeEndpoint),
      headers: await _getHeader(),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      return responseBody['valid'] == true;
    } else if (response.statusCode == 400) {
      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      final errorMessage =
          responseBody['message_es'] ?? responseBody['message'] ?? 'Código inválido';
      throw Exception(errorMessage);
    } else {
      throw Exception("Error al validar código\nHTTP ERROR ${response.statusCode}");
    }
  }

  Future<ReportByQuantity> getReportByQuantity(String storeId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.reportByQuantityEndpoint, {"store_id": storeId}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return ReportByQuantity.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception(
        "No se pudo obtener el reporte por cantidad\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<ReportByCost> getReportByCost(String storeId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.reportByCostEndpoint, {"store_id": storeId}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return ReportByCost.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception(
        "No se pudo obtener el reporte por costo\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Store> getStoreById(String storeId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.storeEndpoint, {"id": storeId}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return Store.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception("El punto de venta que está buscando no existe");
    } else {
      throw Exception(
        "No se pudo obtener el punto de venta\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<OrderResponse> postOrder(String tokenId, StoreOrder order) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.orderEndpoint),
      headers: await _getHeader(),
      body: jsonEncode(<String, dynamic>{
        "token_id": tokenId,
        "event_vendor_id": await _secureStorageRepository.getUserId(),
        "items": order.getItems(),
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return OrderResponse.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 400) {
      throw Exception(
        "Error procesando pago\nNo hay fondos suficientes\nHTTP ERROR ${response.statusCode.toString()}",
      );
    } else {
      throw Exception(
        "Error procesando pago\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<String> addNewToken(
    String code,
    double balance,
    String eventId,
    String attenderId,
  ) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.tokenByIdEndpoint),
      headers: await _getHeader(),
      body: jsonEncode({
        "code": code,
        "balance": balance.toString(),
        "event_id": eventId,
        "attender_id": attenderId,
      }),
    );

    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as Map<String, dynamic>)["_id"];
    } else if (response.statusCode == 404) {
      throw Exception("El token $code ya se encuentra registrado en el evento");
    } else {
      throw Exception(
        "Error añadiendo el token\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<String> rechargeBalanceAttenderByTokenId(
    String tokenId,
    double balanceToBeAdded,
  ) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.rechargeBalanceAttenderEndpoint),
      headers: await _getHeader(),
      body: jsonEncode({"id": tokenId, "new_balance": balanceToBeAdded.toString()}),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as Map<String, dynamic>)["_id"];
    } else if (response.statusCode == 404) {
      throw Exception("El token $tokenId no esta registrado en el evento");
    } else {
      throw Exception(
        "Error recargando el token\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<String> rechargeBalanceByTokenId(
    String tokenId,
    double balanceToBeAdded,
    String method, [
    String? userId,
  ]) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.rechargeBalanceEndpoint),
      headers: await _getHeader(),
      body:
          (userId != null)
              ? jsonEncode({
                "id": tokenId,
                "new_balance": balanceToBeAdded.toString(),
                "payment_method": method,
                "userId": userId,
              })
              : jsonEncode({
                "id": tokenId,
                "new_balance": balanceToBeAdded.toString(),
                "payment_method": method,
              }),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as Map<String, dynamic>)["_id"];
    } else if (response.statusCode == 404) {
      throw Exception((jsonDecode(response.body) as Map<String, dynamic>)["str_error"]);
    } else {
      throw Exception(
        "Error recargando el token\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Token> getTokenById(String tokenId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.tokenByIdEndpoint, {"id": tokenId}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return Token.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception(
        "Error obteniendo el token\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Token> getTokenByCode(String tokenCode) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.tokenByCodeEndpoint, {"code": tokenCode}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return Token.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception("El token $tokenCode no esta registrado en el evento");
    } else {
      throw Exception(
        "Error obteniendo el token\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<List<Product>> getProductsByStoreId(String idStore) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.productsByStoreEndpoint, {"id": idStore}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List).map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception(
        "Error al obtener los productos\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<List<LiteTransaction>> getStoreDashboardTransactions(String storeId) async {
    final queryParameters = {"store_id": storeId, "limit": "25"};

    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.dashboardStoreEndpoint, queryParameters),
      headers: await _getHeader(),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> dashboardJson = jsonDecode(response.body);
      final List<dynamic> transactionsJson = dashboardJson['transactions'];
      final List<LiteTransaction> transactions =
          transactionsJson.map((e) => LiteTransaction.fromJson(e)).toList();

      for (var transaction in transactions) {
        if (transaction.tokenCode == null) {
          try {
            final token = await getTokenById(transaction.tokenId);
            transaction.tokenCode = token.code;
          } catch (e) {
            transaction.tokenCode = transaction.tokenId;
          }
        }
      }

      return transactions;
    } else {
      throw Exception(
        "Error getting dashboard data\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<List<LiteTransaction>> getNTransactions(
    String tokenCode, {
    int limit = 5,
  }) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.getNTransactionsEndpoint, {
        "code": tokenCode,
        "limit": limit.toString(),
      }),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List)
          .map((e) => LiteTransaction.fromJson(e))
          .toList();
    } else {
      throw Exception(
        "Error al obtener las transacciones\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<LiteTransaction> cancelLastTransaction(String tokenCode) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.cancelLastTransactionEndpoint, {
        "code": tokenCode,
      }),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return LiteTransaction.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        "Error al cancelar la transacción\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<List<LiteTransaction>> getNOrdersByTokenCode(
    String tokenCode, {
    limit = 20,
  }) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.getNOrdersByCode, {
        "code": tokenCode,
        "limit": limit.toString(),
      }),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List)
          .map((e) => LiteTransaction.fromJson(e))
          .toList();
    } else {
      throw Exception(
        "Error al obtener las ordenes\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<LiteTransaction> cancelLastOrder(String tokenCode) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.cancelLastOrderEndpoint, {"code": tokenCode}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return LiteTransaction.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        "Error al cancelar la orden\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<List<Event>> getAllEvents() async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.getAllEventsEndpoint),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List).map((e) => Event.fromJson(e)).toList();
    } else {
      throw Exception(
        "No se pudieron obtener los eventos\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<List<Ticket>> getTicketsByEvent(String eventId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.getTicketsByEventEndpoint, {"id": eventId}),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List).map((e) => Ticket.fromJson(e)).toList();
    } else {
      throw Exception(
        "No se pudieron obtener los tickets\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Uint8List> getImageFileByEvent(String eventId, String imageType) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.getImageByEventEndpoint, {
        "id": eventId,
        "type": imageType,
      }),
    );
    if (response.statusCode == 200) {
      return response.bodyBytes;
    } else if (response.statusCode == 404) {
      throw Exception("El tipo de imagen solicitado no existe para este evento.");
    } else {
      throw Exception(
        "No se pudo obtener la imagen\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Uint8List> getBannerImageByEvent(String eventId) async {
    return getImageFileByEvent(eventId, 'banner');
  }

  Future<Uint8List> getSquareImageByEvent(String eventId) async {
    return getImageFileByEvent(eventId, 'square');
  }

  String getBannerImageUrl(String eventId) {
    return "https://${ApiUrl.baseUrl}${ApiUrl.getImageByEventEndpoint}?id=$eventId&type=banner";
  }

  String getSquareImageUrl(String eventId) {
    return "https://${ApiUrl.baseUrl}${ApiUrl.getImageByEventEndpoint}?id=$eventId&type=square";
  }

  Future<String> createPurchaseTicket(
    String eventId,
    String attenderId,
    Map<Ticket, int> toBuyTickets, {
    String? observation,
  }) async {
    final body = {"event_id": eventId, "attender_id": attenderId};

    if (observation != null && observation.isNotEmpty) {
      body["observation"] = observation;
    }

    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.purchaseTicketEndpoint),
      headers: await _getHeader(),
      body: jsonEncode(body),
    );
    if (response.statusCode == 201) {
      var purchaseId = (jsonDecode(response.body) as Map<String, dynamic>)["_id"];

      for (var ticket in toBuyTickets.entries) {
        await createPurchaseTicketItem(ticket.key.id, ticket.value, purchaseId);
      }

      return purchaseId;
    } else if (response.statusCode == 400) {
      try {
        final errorBody = jsonDecode(response.body) as Map<String, dynamic>;
        final errorMessage =
            errorBody['message'] ?? errorBody['error'] ?? 'Error al crear el ticket';
        throw Exception(errorMessage);
      } catch (e) {
        throw Exception("Error al crear el ticket\nHTTP ERROR ${response.body}");
      }
    } else {
      throw Exception("No se pudo crear el ticket\nHTTP ERROR ${response.body}");
    }
  }

  Future<String> createPurchaseTicketItem(
    String ticketId,
    int quantity,
    String purchaseId,
  ) async {
    Map data = {
      "ticket_id": ticketId,
      "quantity": quantity,
      "purchase_ticket_id": purchaseId,
    };

    String body = json.encode(data);

    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.purchaseTicketItemEndpoint),
      headers: {"Content-Type": "application/json"},
      body: body,
    );
    if (response.statusCode == 201) {
      return ("TicketItem created");
    } else {
      throw Exception("No se pudo crear el ticket\nHTTP ERROR ${response.body}");
    }
  }

  Future<List<ticket_responses.TokenItem>> fetchTokens(String attenderId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.tokenByAttenderIdEndpoint, {
        "attender_id": attenderId,
      }),
      headers: await _getHeader(),
    );

    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List)
          .map((e) => ticket_responses.TokenItem.fromJson(e))
          .toList();
    } else {
      throw Exception(
        "No se pudieron obtener los tokens\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<List<ticket_responses.PurchaseTicketReponse>> getPurchaseTicketsByAttender(
    String idUser,
  ) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.getPurchaseTicketsByAttenderEndpoint, {
        "id": idUser,
      }),
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List)
          .map((e) => ticket_responses.PurchaseTicketReponse.fromJson(e))
          .toList();
    } else {
      throw Exception(
        "No se pudieron obtener las ordenes\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<void> deletePurchaseTicket(String purchaseId) async {
    final response = await http.delete(
      Uri.https(ApiUrl.baseUrl, ApiUrl.purchaseTicketEndpoint, {"id": purchaseId}),
    );
    if (response.statusCode != 204) {
      throw Exception(
        "No se pudo eliminar el ticket\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<String> getPayLink(String amount, String clientTransactionId) async {
    final headers = PayPhoneConfig.headers;

    final body = jsonEncode({
      "amount": int.parse((double.parse(amount) * 100).toStringAsFixed(0)),
      "amountWithoutTax": int.parse((double.parse(amount) * 100).toStringAsFixed(0)),
      "currency": "USD",
      "clientTransactionId": clientTransactionId,
      "oneTime": true,
      "expireIn": 0,
    });

    final response = await http.post(
      Uri.parse("${PayPhoneConfig.baseUrl}${PayPhoneConfig.linksEndpoint}"),
      body: body,
      headers: headers,
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body));
    } else {
      throw Exception(
        "No se pudo crear el link\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<int> checkPaymentStatus(String paymentId) async {
    final headers = PayPhoneConfig.headers;

    try {
      final response = await http.get(
        Uri.parse("${PayPhoneConfig.baseUrl}${PayPhoneConfig.saleEndpoint}/$paymentId"),
        headers: headers,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final List<dynamic> responseBody = jsonDecode(response.body);
        if (responseBody.isEmpty) {
          throw PaymentApiTransientException(
            "Payment record not yet available.",
            statusCode: 404,
          );
        }
        final Map<String, dynamic> lastTransaction =
            responseBody.last as Map<String, dynamic>;
        return lastTransaction["statusCode"] as int;
      } else if (response.statusCode >= 400 && response.statusCode < 500) {
        throw PaymentApiPermanentException(
          "Error permanente del cliente: ${response.statusCode}",
          statusCode: response.statusCode,
        );
      } else {
        throw PaymentApiTransientException(
          "Error transitorio del servidor: ${response.statusCode}",
          statusCode: response.statusCode,
        );
      }
    } on SocketException {
      throw PaymentApiTransientException("Error de red. Verifique su conexión.");
    } on http.ClientException {
      throw PaymentApiTransientException("Error de conexión con el servidor.");
    }
  }

  Future<String> createPrechargeTransaction(
    String purchaseTicketId,
    String amount,
  ) async {
    Map data = {"purchase_ticket_id": purchaseTicketId, "amount": amount};

    String body = json.encode(data);

    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.prechargeTransactionEndpoint),
      headers: {"Content-Type": "application/json"},
      body: body,
    );

    if (response.statusCode == 201) {
      return (jsonDecode(response.body) as Map<String, dynamic>)["_id"];
    } else {
      throw Exception(
        "No se pudo crear la precargar\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<ticket_responses.CheckTicketResponse> checkUser(
    String idEvent,
    String documentId,
  ) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.checkEventUserEndpoint, {
        "event_id": idEvent,
        "document_id": documentId,
      }),
      headers: {"Content-Type": "application/json"},
    );
    if (response.statusCode == 200) {
      return ticket_responses.CheckTicketResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else if (response.statusCode == 404) {
      throw Exception("El usuario no se encuentra registrado en el evento o no existe");
    } else {
      throw Exception(
        "No se pudo verificar el usuario\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<TokenTransferResponse> transferToken(
    String firstTokenId,
    String secondTokenId,
    double amount,
  ) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.tokenTransferEndpoint),
      headers: await _getHeader(),
      body: jsonEncode({
        "first_token_id": firstTokenId,
        "second_token_id": secondTokenId,
        "amount": amount,
      }),
    );
    if (response.statusCode == 200) {
      return TokenTransferResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else if (response.statusCode == 404) {
      throw Exception("El token no se encuentra registrado en el evento");
    } else {
      throw Exception(
        "No se pudo transferir el token\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<void> requestPasswordReset(String email) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.requestPasswordResetEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );

    if (response.statusCode != 200) {
      if (response.statusCode == 404) {
        throw Exception("El usuario no existe");
      }
      throw Exception("Error al enviar el código de verificación");
    }
  }

  Future<void> resetPassword({
    required String email,
    required int token,
    required String newPassword,
  }) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.resetPasswordEndpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'token': token, 'newPassword': newPassword}),
    );

    if (response.statusCode != 200) {
      if (response.statusCode == 400) {
        throw Exception("Código inválido o datos incorrectos");
      }
      throw Exception("Error al restablecer la contraseña");
    }
  }

  Future<AttenderProfile> getAttenderById(String attenderId) async {
    final response = await http.get(
      Uri.https(ApiUrl.baseUrl, ApiUrl.attenderEndpoint, {"id": attenderId}),
      headers: await _getHeader(),
    );
    if (response.statusCode == 200) {
      return AttenderProfile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw Exception("El asistente no existe");
    } else {
      throw Exception(
        "No se pudo obtener el asistente\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<void> deleteAccount(String password) async {
    final response = await http.delete(
      Uri.https(ApiUrl.baseUrl, ApiUrl.deleteAccountEndpoint),
      headers: await _getHeader(),
      body: jsonEncode({"password": password}),
    );

    if (response.statusCode == 204) {
      return;
    } else if (response.statusCode == 401) {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Contraseña incorrecta');
    } else if (response.statusCode == 404) {
      throw Exception("Usuario no encontrado");
    } else {
      throw Exception(
        "No se pudo eliminar la cuenta\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Map<String, dynamic>> logoutAllSessions(String password) async {
    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.logoutAllSessionsEndpoint),
      headers: await _getHeader(),
      body: jsonEncode({"password": password}),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      return responseBody;
    } else if (response.statusCode == 401) {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Contraseña incorrecta');
    } else {
      throw Exception(
        "No se pudo cerrar todas las sesiones\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await http.put(
      Uri.https(ApiUrl.baseUrl, ApiUrl.changePasswordEndpoint),
      headers: await _getHeader(),
      body: jsonEncode({
        "currentPassword": currentPassword,
        "newPassword": newPassword,
        "confirmPassword": confirmPassword,
      }),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      return responseBody;
    } else if (response.statusCode == 400) {
      final errorBody = jsonDecode(response.body);
      final errorMessage =
          errorBody['message'] ?? errorBody['error'] ?? 'Error de validación';
      throw Exception(errorMessage);
    } else if (response.statusCode == 401) {
      final errorBody = jsonDecode(response.body);
      final errorMessage = errorBody['message'] ?? 'Contraseña actual incorrecta';
      throw Exception(errorMessage);
    } else if (response.statusCode == 404) {
      throw Exception("Usuario no encontrado");
    } else {
      throw Exception(
        "No se pudo cambiar la contraseña\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<AttenderProfile> getCurrentUserProfile() async {
    try {
      final String? userId = await _secureStorageRepository.getUserId();
      if (userId == null) {
        throw Exception("Usuario no autenticado");
      }
      return await getAttenderById(userId);
    } catch (e) {
      throw Exception("Error getting user profile: $e");
    }
  }

  Future<Map<String, dynamic>> linkDocument({required String idDocument}) async {
    final response = await http.put(
      Uri.https(ApiUrl.baseUrl, ApiUrl.linkDocumentEndpoint),
      headers: await _getHeader(),
      body: jsonEncode({"id_document": idDocument}),
    );

    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body) as Map<String, dynamic>;
      return responseBody;
    } else if (response.statusCode == 400) {
      final errorBody = jsonDecode(response.body);
      final errorMessage =
          errorBody['message'] ?? errorBody['error'] ?? 'Error de validación';
      throw Exception(errorMessage);
    } else if (response.statusCode == 401) {
      final errorBody = jsonDecode(response.body);
      final errorMessage = errorBody['message'] ?? 'Usuario no autenticado';
      throw Exception(errorMessage);
    } else if (response.statusCode == 409) {
      final errorBody = jsonDecode(response.body);
      final errorMessage = errorBody['message'] ?? 'Documento ya vinculado a otra cuenta';
      throw Exception(errorMessage);
    } else if (response.statusCode == 404) {
      throw Exception("Usuario no encontrado");
    } else {
      throw Exception(
        "No se pudo vincular el documento\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }

  Future<String> downloadTicketPdf(String purchaseTicketId) async {
    final url = Uri.https(ApiUrl.baseUrl, ApiUrl.downloadTicketEndpoint, {
      'purchase_ticket_id': purchaseTicketId,
    });
    final response = await http.post(url);

    if (response.statusCode == 200) {
      final bytes = response.bodyBytes;
      final fileName = "ticket_${purchaseTicketId.split('-').first}.pdf";

      try {
        await FileSaveHelper.saveAndLaunchFile(bytes, fileName);
        return "PDF guardado correctamente: $fileName";
      } catch (e) {
        throw Exception("Error al guardar el PDF: $e");
      }
    } else {
      throw Exception(
        "No se pudo descargar el ticket\nHTTP ERROR ${response.statusCode} ${response.body}",
      );
    }
  }

  Future<String> sendTicketEmail(String purchaseTicketId) async {
    final url = Uri.https(ApiUrl.baseUrl, ApiUrl.sendTicketEndpoint, {
      'purchase_ticket_id': purchaseTicketId,
    });

    final response = await http.post(url);

    if (response.statusCode == 200) {
      return "Ticket enviado por correo correctamente";
    } else {
      throw Exception(
        "No se pudo enviar el ticket por correo\nHTTP ERROR ${response.statusCode} ${response.body} $purchaseTicketId",
      );
    }
  }

  Future<void> createPayphoneTransaction({
    required String attenderId,
    required String eventId,
    required Map<Ticket, int> tickets,
    required String clientTransactionId,
    String? observation,
  }) async {
    final formattedTickets =
        tickets.entries.map((entry) {
          return {'ticket_id': entry.key.id, 'quantity': entry.value};
        }).toList();

    final body = jsonEncode({
      'attender_id': attenderId,
      'event_id': eventId,
      'tickets': formattedTickets,
      'observation': observation,
      'clientTransaction_id': clientTransactionId,
    });

    final response = await http.post(
      Uri.https(ApiUrl.baseUrl, ApiUrl.payphoneTransactionEndpoint),
      headers: await _getHeader(),
      body: body,
    );

    if (response.statusCode != 201) {
      throw Exception(
        "Failed to create pending payment transaction log: ${response.statusCode} ${response.body}",
      );
    }
  }

  Future<void> updatePayphoneTransaction({
    required String clientTransactionId,
    required int statusCode,
  }) async {
    final body = jsonEncode({'statusCode': statusCode});

    final response = await http.put(
      Uri.https(
        ApiUrl.baseUrl,
        '${ApiUrl.payphoneTransactionUpdateByClientTransactionIdEndpoint}/$clientTransactionId',
      ),
      headers: await _getHeader(),
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to update pending payment transaction log: ${response.statusCode} ${response.body}",
      );
    }
  }

  Future<int> getPayphoneTransactionsByAttender(String attenderId) async {
    final response = await http.get(
      Uri.https(
        ApiUrl.baseUrl,
        '${ApiUrl.payphoneTransactionPendingByAttenderEndpoint}/$attenderId',
      ),
      headers: await _getHeader(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> transactions = jsonDecode(response.body);
      return transactions.length;
    } else {
      throw Exception(
        "No se pudieron obtener las transacciones pendientes\nHTTP ERROR ${response.statusCode.toString()}",
      );
    }
  }
}
