import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

abstract class PdfReportsEvent extends Equatable {
  const PdfReportsEvent();
}

class GeneratePDFReport extends PdfReportsEvent {
  final GlobalKey<SfCartesianChartState> salesCartesianChartKey;
  final GlobalKey<SfCartesianChartState> productsCartesianChartKey;
  final String storeName;
  final double totalCost;
  final int totalProducts;
  const GeneratePDFReport(
      this.salesCartesianChartKey,
      this.productsCartesianChartKey,
      this.storeName,
      this.totalCost,
      this.totalProducts);

  @override
  List<Object> get props => [];
}

class SetInitState extends PdfReportsEvent {
  const SetInitState();
  @override
  List<Object> get props => [];
}
