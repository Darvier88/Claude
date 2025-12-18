class ReportQttyPoint {
  final String productName;
  final String productId;
  final int value;

  ReportQttyPoint({
    required this.productName,
    required this.productId,
    required this.value,
  });

  factory ReportQttyPoint.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('description') &&
            json.containsKey('quantity') &&
            json.containsKey('product_id'))
        ? ReportQttyPoint(
          productId: json['product_id'],
          productName: json['description'],
          value: int.parse(json['quantity'].toString()),
        )
        : throw const FormatException("Fail to parse report point");
  }
}

class ReportCostPoint {
  final String productName;
  final String productId;
  final double value;

  ReportCostPoint({
    required this.productName,
    required this.productId,
    required this.value,
  });

  factory ReportCostPoint.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('description') &&
            json.containsKey('value') &&
            json.containsKey('product_id'))
        ? ReportCostPoint(
          productId: json['product_id'],
          productName: json['description'],
          value: double.parse(json['value'].toString()),
        )
        : throw const FormatException("Fail to parse report point");
  }
}

class ReportByQuantity {
  final List<ReportQttyPoint> reportPoints;
  final int totalQuantity;

  ReportByQuantity({required this.reportPoints, required this.totalQuantity});

  factory ReportByQuantity.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('report') && json.containsKey('total'))
        ? ReportByQuantity(
          totalQuantity: int.parse(json['total'].toString()),
          reportPoints:
              (json["report"] as List)
                  .map((e) => ReportQttyPoint.fromJson(e as Map<String, dynamic>))
                  .toList(),
        )
        : throw const FormatException("Fail to parse report by qtty");
  }
}

class ReportByCost {
  final List<ReportCostPoint> reportPoints;
  final double totalQuantity;

  ReportByCost({required this.reportPoints, required this.totalQuantity});

  factory ReportByCost.fromJson(Map<String, dynamic> json) {
    return (json.containsKey('report') && json.containsKey('total'))
        ? ReportByCost(
          totalQuantity: double.parse(json['total'].toString()),
          reportPoints:
              (json["report"] as List)
                  .map((e) => ReportCostPoint.fromJson(e as Map<String, dynamic>))
                  .toList(),
        )
        : throw const FormatException("Fail to parse report by cost");
  }
}
