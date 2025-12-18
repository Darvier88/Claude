import 'package:token_app/constants/roles.dart';

class ErrorResponse {
  final String error;

  const ErrorResponse({required this.error});

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'log_error': String error} => ErrorResponse(error: error),
      _ => throw const FormatException("Fail to parse error response"),
    };
  }

  @override
  String toString() {
    return 'ErrorResponse{error: $error}';
  }
}

class LoginResponse {
  final String userId;
  final String jwt;
  final String userRole;
  final String? storeId;
  final String? eventId;
  const LoginResponse({
    required this.userId,
    required this.jwt,
    required this.userRole,
    this.eventId,
    this.storeId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    String userRole;

    // if (json.containsKey("event_id")) {
    //   userRole = "admin";
    // } else if (json.containsKey("store_id")) {
    //   userRole = "sales";
    // } else {
    //   throw const FormatException(
    //       "No contiene id del evento o del punto de venta");
    // }

    if (json.containsKey("role")) {
      userRole = json["role"];
    } else {
      throw const FormatException("No contiene id del evento o del punto de venta");
    }

    if (json.containsKey("id") && json.containsKey("jwtoken")) {
      if ((userRole == Role.adminRole) || (userRole == Role.superAdminRole)) {
        return LoginResponse(
          userId: json["id"],
          jwt: json["jwtoken"],
          userRole: userRole,
          eventId: json["event_id"],
        );
      } else if (userRole == Role.vendorRole) {
        return LoginResponse(
          userId: json["id"],
          jwt: json["jwtoken"],
          userRole: userRole,
          storeId: json["store_id"],
        );
      }
    }
    throw const FormatException("Fail to parse LoginResponse");
  }

  @override
  String toString() {
    return 'LoginResponse{userId: $userId, jwt: $jwt, userRole: $userRole, storeId: $storeId, eventId: $eventId}';
  }
}

class AttenderLoginResponse {
  final String userId;
  final String jwt;
  final Attender attender;

  const AttenderLoginResponse({
    required this.userId,
    required this.jwt,
    required this.attender,
  });

  factory AttenderLoginResponse.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'id': String userId, 'jwtoken': String jwt} => AttenderLoginResponse(
        userId: userId,
        jwt: jwt,
        attender: Attender.fromJson(json['user']),
      ),
      _ => throw const FormatException("Fail to parse AttenderLoginResponse"),
    };
  }

  @override
  String toString() {
    return 'AttenderLoginResponse{userId: $userId, jwt: $jwt}';
  }
}

class AdminStore {
  final String id;
  final String eventId;
  final String name;

  const AdminStore({required this.id, required this.name, required this.eventId});

  factory AdminStore.fromJson(Map<String, dynamic> json) {
    return switch (json) {
      {'_id': String id, 'name': String name, 'event_id': String eventId} => AdminStore(
        id: id,
        name: name,
        eventId: eventId,
      ),
      _ => throw const FormatException("Error al obtener el punto de venta"),
    };
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'event_id': eventId};
  }

  @override
  String toString() {
    return 'AdminStore{id: $id, name: $name,  eventId: $eventId}';
  }
}

class Event {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String category;
  final DateTime startDate;
  final DateTime endDate;
  final int amountTokenRegistered;
  final int amountTokenForRegister;
  final List<AdminStore> stores;
  final bool observationObligatory;
  final String? code;
  final String? location;
  late EventImage? image;

  Event({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.amountTokenRegistered,
    required this.amountTokenForRegister,
    required this.stores,
    this.observationObligatory = false,
    this.code,
    this.location,
  });

  void setImage(EventImage newImage) {
    image = newImage;
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('name') &&
            json.containsKey('description') &&
            json.containsKey('latitude') &&
            json.containsKey('longitude') &&
            json.containsKey('start_date') &&
            json.containsKey('end_date') &&
            json.containsKey('amount_token_registered') &&
            json.containsKey('amount_token_for_register'))
        ? Event(
          id: json['_id'],
          name: json['name'],
          description: json['description'],
          latitude: double.parse(json['latitude'].toString()),
          longitude: double.parse(json['longitude'].toString()),
          category: json['category'] ?? 'family',
          startDate: DateTime.parse(json["start_date"].toString()),
          endDate: DateTime.parse(json["end_date"].toString()),
          amountTokenRegistered: int.parse(json["amount_token_registered"].toString()),
          amountTokenForRegister: int.parse(json["amount_token_for_register"].toString()),
          stores: [],
          observationObligatory: json['observation_obligatory'] ?? false,
          code: json['code'],
          location: json['location'],
        )
        : throw const FormatException("Fail to parse Event");
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      '_id': id,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'amount_token_registered': amountTokenRegistered,
      'amount_token_for_register': amountTokenForRegister,
      'stores': stores.map((store) => store.toJson()).toList(),
      'observation_obligatory': observationObligatory,
      'location': location,
    };

    if (code != null) {
      data['code'] = code!;
    }

    if (image != null) {
      data['image'] = image!.toJson();
    }

    return data;
  }

  @override
  String toString() {
    return 'Event{id: $id, name: $name, latitude: $latitude, longitude: $longitude, startDate: $startDate, endDate: $endDate, amountTokenRegistered: $amountTokenRegistered, amountTokenForRegister: $amountTokenForRegister, location: $location}';
  }
}

class Token {
  String id;
  String code;
  String status;
  String eventId;
  double balance;
  String attenderId;
  int timestamp;

  Token({
    required this.id,
    required this.code,
    required this.status,
    required this.eventId,
    required this.balance,
    required this.timestamp,
    required this.attenderId,
  });

  factory Token.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('code') &&
            json.containsKey('status') &&
            json.containsKey('event_id') &&
            json.containsKey('balance') &&
            json.containsKey('attender_id') &&
            json.containsKey('__createdtime__'))
        ? Token(
          id: json['_id'],
          code: json['code'],
          status: json['status'],
          eventId: json['event_id'],
          balance: double.parse(json['balance'].toString()),
          attenderId: json['attender_id'].toString(),
          timestamp: int.parse(json['__createdtime__'].toString()),
        )
        : throw const FormatException("Fail to parse token");
  }
}

class Product {
  String id;
  String description;
  double price;
  String pathToImage;
  String storeId;

  Product({
    required this.id,
    required this.description,
    required this.price,
    required this.pathToImage,
    required this.storeId,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('description') &&
            json.containsKey('price') &&
            json.containsKey('img') &&
            json.containsKey('store_id'))
        ? Product(
          id: json['_id'],
          description: json['description'],
          price: double.parse(json['price'].toString()),
          pathToImage: json['img'],
          storeId: json['store_id'].toString(),
        )
        : throw const FormatException("Fail to parse product");
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'description': description,
      'price': price,
      'img': pathToImage,
      'store_id': storeId,
    };
  }
}

class TicketItem {
  final String ticket;
  final int quantity;

  const TicketItem({required this.ticket, required this.quantity});

  factory TicketItem.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('ticket') && json.containsKey('quantity'))
        ? TicketItem(
          ticket: json['ticket'],
          quantity: int.parse(json['quantity'].toString()),
        )
        : throw const FormatException("Fail to parse TicketItem");
  }

  Map<String, dynamic> toJson() {
    return {'ticket': ticket, 'quantity': quantity};
  }

  @override
  String toString() {
    return 'TicketItem{ticket: $ticket, quantity: $quantity}';
  }
}

class AttenderCheckResponse {
  final Attender attender;
  final int total;
  final List<Token> tokens;
  final List<TicketItem> tickets;

  const AttenderCheckResponse({
    required this.attender,
    required this.total,
    required this.tokens,
    required this.tickets,
  });

  factory AttenderCheckResponse.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('attender') && json.containsKey('total'))
        ? AttenderCheckResponse(
          attender: Attender.fromJson(json['attender']),
          total: json['total'],
          tokens: (json['tokens'] as List).map((item) => Token.fromJson(item)).toList(),
          tickets:
              (json['tickets'] as List).map((item) => TicketItem.fromJson(item)).toList(),
        )
        : throw const FormatException("Fail to parse AttenderCheckResponse");
  }

  @override
  String toString() {
    return 'AttenderCheckResponse{attender: $attender, total: $total}';
  }
}

class TokenTransferResponse {
  final Token token1;
  final Token token2;

  const TokenTransferResponse({required this.token1, required this.token2});

  factory TokenTransferResponse.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('first_token') && json.containsKey('second_token'))
        ? TokenTransferResponse(
          token1: Token.fromJson(json['first_token']),
          token2: Token.fromJson(json['second_token']),
        )
        : throw const FormatException("Fail to parse TokenTransferResponse");
  }
}

class AttenderProfile {
  final String id;
  final String fullName;
  final String? idDocument; // Ahora es opcional
  final String email;
  final String? phoneNumber; // Ahora es opcional

  const AttenderProfile({
    required this.id,
    required this.fullName,
    this.idDocument,
    required this.email,
    this.phoneNumber,
  });

  factory AttenderProfile.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('full_name') &&
            json.containsKey('email'))
        ? AttenderProfile(
          id: json['_id'],
          fullName: json['full_name'],
          idDocument: json['id_document'], // Puede ser null
          email: json['email'],
          phoneNumber: json['phone'], // Puede ser null
        )
        : throw const FormatException("Fail to parse AttenderProfile");
  }

  @override
  String toString() {
    return 'AttenderProfile{id: $id, fullName: $fullName, idDocument: $idDocument, email: $email, phoneNumber: $phoneNumber}';
  }
}

class Attender {
  final String id;
  final String fullName;
  final String? idDocument;
  final String email;

  const Attender({
    required this.id,
    required this.fullName,
    this.idDocument,
    required this.email,
  });

  factory Attender.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('full_name') &&
            json.containsKey('email'))
        ? Attender(
          id: json['_id'],
          fullName: json['full_name'],
          idDocument: json['id_document'], // Puede ser null
          email: json['email'],
        )
        : throw const FormatException("Fail to parse Attender");
  }

  @override
  String toString() {
    return 'Attender{id: $id, fullName: $fullName, idDocument: $idDocument, email: $email}';
  }
}

class OrderTicketResponse {
  final String id;
  final String idUser;
  final String idEvent;
  final String eventName;
  final double totalAmount;
  final double totalPrecharge;
  final int timestamp;
  final List<OrderTicketItem> orderTickets;
  final String? observation;

  const OrderTicketResponse({
    required this.id,
    required this.idUser,
    required this.idEvent,
    required this.eventName,
    required this.totalAmount,
    required this.totalPrecharge,
    required this.timestamp,
    required this.orderTickets,
    this.observation,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'attender_id': idUser,
      'event_id': idEvent,
      'event': eventName,
      'total_amount': totalAmount,
      'precharge_amount': totalPrecharge,
      'order_tickets': orderTickets.map((item) => item.toJson()).toList(),
      'observation': observation,
    };
  }

  factory OrderTicketResponse.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('purchase_ticket') &&
        json.containsKey('event') &&
        json.containsKey('purchase_ticket_items')) {
      final purchaseTicket = json['purchase_ticket'];

      return OrderTicketResponse(
        id: purchaseTicket['_id'],
        idUser: purchaseTicket['attender_id'],
        idEvent: purchaseTicket['event_id'],
        eventName: json['event'],
        totalAmount: double.parse(purchaseTicket['total_amount'].toString()),
        totalPrecharge: double.parse(purchaseTicket['precharge_amount'].toString()),
        orderTickets:
            (json['purchase_ticket_items'] as List)
                .map((item) => OrderTicketItem.fromJson(item))
                .toList(),
        timestamp: int.parse(purchaseTicket['__createdtime__'].toString()),
        observation: purchaseTicket['observation'],
      );
    } else {
      throw const FormatException("Fail to parse OrderTicketResponse");
    }
  }

  @override
  String toString() {
    return 'OrderTicketResponse{id: $id, finalPrice: $totalAmount, idUser: $idUser, idEvent: $idEvent, eventName: $eventName, orderTickets: $orderTickets}';
  }
}

class OrderTicketItem {
  final String ticket;
  final int quantity;

  const OrderTicketItem({required this.ticket, required this.quantity});

  factory OrderTicketItem.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('ticket') && json.containsKey('quantity')) {
      return OrderTicketItem(ticket: json['ticket'], quantity: json['quantity']);
    } else {
      throw const FormatException("Fail to parse OrderTicketItem");
    }
  }

  Map<String, dynamic> toJson() {
    return {'ticket': ticket, 'quantity': quantity};
  }

  @override
  String toString() {
    return 'OrderTicketItem{ticket: $ticket, quantity: $quantity}';
  }
}

class Ticket {
  final String id;
  final String name;
  final double price;
  final bool isNumbered;
  final String eventId;
  final int maxQuantity;
  final int soldQuantity;
  final int maxToBuy;
  final int minimumToBuy;
  final bool hidden;

  const Ticket({
    required this.id,
    required this.name,
    required this.price,
    required this.isNumbered,
    required this.eventId,
    required this.maxQuantity,
    required this.soldQuantity,
    required this.maxToBuy,
    required this.minimumToBuy,
    required this.hidden,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('name') &&
            json.containsKey('price') &&
            json.containsKey('is_numbered') &&
            json.containsKey('event_id') &&
            json.containsKey('max_quantity') &&
            json.containsKey('sold_quantity') &&
            json.containsKey('max_to_buy') &&
            json.containsKey('minimum_to_buy') &&
            json.containsKey('hidden'))
        ? Ticket(
          id: json['_id'],
          name: json['name'],
          price: double.parse(json['price'].toString()),
          isNumbered: json['is_numbered'],
          eventId: json['event_id'],
          maxQuantity: int.parse(json['max_quantity'].toString()),
          soldQuantity: int.parse(json['sold_quantity'].toString()),
          maxToBuy: int.parse(json['max_to_buy'].toString()),
          minimumToBuy: int.parse(json['minimum_to_buy'].toString()),
          hidden: json['hidden'],
        )
        : throw const FormatException("Fail to parse Ticket");
  }

  @override
  String toString() {
    return 'Ticket{id: $id, name: $name, price: $price, isNumbered: $isNumbered, eventId: $eventId, maxCapacity: $maxQuantity, soldQuantity: $soldQuantity, maxToBuy: $maxToBuy, minimumToBuy: $minimumToBuy, hidden: $hidden}';
  }
}

class EventImage {
  final String id;
  final String? pathBanner;
  final String? pathSquare;
  final String eventId;

  const EventImage({
    required this.id,
    this.pathBanner,
    this.pathSquare,
    required this.eventId,
  });

  factory EventImage.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') && json.containsKey('event_id'))
        ? EventImage(
          id: json['_id'],
          pathBanner: json['path_banner'],
          pathSquare: json['path_square'],
          eventId: json['event_id'],
        )
        : throw const FormatException("Fail to parse EventImage");
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'path_banner': pathBanner,
      'path_square': pathSquare,
      'event_id': eventId,
    };
  }

  @override
  String toString() {
    return 'EventImage{id: $id, pathBanner: $pathBanner, pathSquare: $pathSquare, eventId: $eventId}';
  }
}

class OrderResponse {
  String id;
  double finalPrice;
  double balance;

  OrderResponse({required this.id, required this.finalPrice, required this.balance});

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('final_price') &&
            json["token"].containsKey('balance'))
        ? OrderResponse(
          id: json['_id'],
          finalPrice: double.parse(json['final_price'].toString()),
          balance: double.parse(json["token"]['balance'].toString()),
        )
        : throw const FormatException("Fail to parse OrderResponse");
  }
}

class LiteItems {
  String productDescription;
  String productId;
  int numberOfProduct;
  double totalPrice;

  LiteItems({
    required this.productId,
    required this.productDescription,
    required this.numberOfProduct,
    required this.totalPrice,
  });

  factory LiteItems.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('product_id') &&
            json.containsKey('description') &&
            json.containsKey('number_of_product') &&
            json.containsKey('total_price'))
        ? LiteItems(
          productId: json['product_id'],
          productDescription: json["description"],
          numberOfProduct: int.parse(json["number_of_product"].toString()),
          totalPrice: double.parse(json["total_price"].toString()),
        )
        : throw const FormatException("Fail to parse LiteItems");
  }
}

class LiteOrder {
  String id;
  DateTime time;
  String tokenCode;
  double finalPrice;
  List<LiteItems> items;

  LiteOrder({
    required this.id,
    required this.time,
    required this.tokenCode,
    required this.finalPrice,
    required this.items,
  });

  factory LiteOrder.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('timestamp') &&
            json.containsKey('token') &&
            json.containsKey('items') &&
            json.containsKey('final_price'))
        ? LiteOrder(
          id: json['_id'].toString(),
          time: DateTime.fromMillisecondsSinceEpoch(
            int.parse(json["timestamp"].toString()),
          ),
          tokenCode: json['token'].toString(),
          finalPrice: double.parse(json["final_price"].toString()),
          items:
              (json["items"] as List)
                  .map((e) => LiteItems.fromJson(e as Map<String, dynamic>))
                  .toList(),
        )
        : throw const FormatException("Fail to parse LiteOrder");
  }
}

class LiteTransaction {
  String id;
  String status;
  String type;
  String description;
  String idUser;
  String username;
  String tokenId;
  String? tokenCode;
  double tokenLastBalance;
  double tokenNewBalance;
  bool annulled;
  DateTime createdTime;

  LiteTransaction({
    required this.id,
    required this.status,
    required this.type,
    required this.description,
    required this.idUser,
    required this.username,
    required this.tokenId,
    this.tokenCode,
    required this.tokenLastBalance,
    required this.tokenNewBalance,
    required this.annulled,
    required this.createdTime,
  });

  factory LiteTransaction.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('status') &&
            json.containsKey('type') &&
            json.containsKey('description') &&
            json.containsKey('id_user') &&
            json.containsKey('username') &&
            json.containsKey('token_id') &&
            json.containsKey('token_last_balance') &&
            json.containsKey('token_new_balance') &&
            json.containsKey('annulled') &&
            json.containsKey('__createdtime__'))
        ? LiteTransaction(
          id: json["_id"],
          status: json['status'],
          type: json['type'],
          description: json['description'],
          idUser: json['id_user'],
          username: json['username'],
          tokenId: json['token_id'],
          tokenCode: json.containsKey('token_code') ? json['token_code'] : null,
          tokenLastBalance: double.parse(json["token_last_balance"].toString()),
          tokenNewBalance: double.parse(json["token_new_balance"].toString()),
          annulled: bool.parse(json['annulled'].toString()),
          createdTime: DateTime.fromMillisecondsSinceEpoch(
            int.parse(json["__createdtime__"].toString()),
          ),
        )
        : throw const FormatException("Fail to parse LiteTransactions");
  }
}
