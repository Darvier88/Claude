

class Store {
  String id;
  String name;
  // String userId;
  String eventId;
  // DateTime createdAt;
  // List<Product> products;

  Store({
    required this.id,
    required this.name,
    required this.eventId,
    // required this.userId,
    // required this.products,
    // required this.createdAt
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('_id') &&
            json.containsKey('name') &&
            // json.containsKey('user_id') &&
            // json.containsKey('products') &&
            // json.containsKey('created_at') &&
            json.containsKey('event_id'))
        ? Store(
            id: json['_id'],
            name: json['name'],
            eventId: json['event_id'],
            // userId: json['event_id'],
            // createdAt: DateTime.parse(json['created_at']),
            // products: (json['products'] as List<String>)
            //     .map((e) => Product.fromJson(jsonDecode(e)))
            //     .toList()
          )
        : throw const FormatException("Fail to parse token");
  }
}
