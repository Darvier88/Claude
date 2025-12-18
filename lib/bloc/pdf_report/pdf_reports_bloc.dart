import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:token_app/bloc/pdf_report/pdf_reports_event.dart';
import 'package:token_app/bloc/pdf_report/pdf_reports_state.dart';
import 'package:token_app/helpers/save_file_mobile.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;

class PDFReportBloc extends Bloc<PdfReportsEvent, PdfReportsState> {
  Future<void> _renderPdf(
    GlobalKey<SfCartesianChartState> salesCartesianChartKey,
    GlobalKey<SfCartesianChartState> productsCartesianChartKey,
    String storeName,
    double totalCost,
    int totalProducts,
  ) async {
    DateTime now = DateTime.now();

    String formattedDate = DateFormat(
      "EEEE d 'de' MMMM 'de' y 'a las' h:mm a",
      'es_ES',
    ).format(now);
    final ui.Image? salesData = await salesCartesianChartKey.currentState!.toImage(
      pixelRatio: 3.0,
    );
    final ByteData? salesBytes = await salesData!.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final Uint8List salesImageBytes = salesBytes!.buffer.asUint8List(
      salesBytes.offsetInBytes,
      salesBytes.lengthInBytes,
    );
    final PdfBitmap salesBitmap = PdfBitmap(salesImageBytes);

    final ui.Image? productsData = await productsCartesianChartKey.currentState!.toImage(
      pixelRatio: 3.0,
    );
    final ByteData? productsBytes = await productsData!.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final Uint8List productsImageBytes = productsBytes!.buffer.asUint8List(
      productsBytes.offsetInBytes,
      productsBytes.lengthInBytes,
    );
    final PdfBitmap productsBitmap = PdfBitmap(productsImageBytes);

    final PdfDocument document = PdfDocument();
    document.pageSettings.size = const Size(2100, 2970);
    final PdfPage page = document.pages.add();
    Size pageSize = page.size;
    double margin = 296 / 2;
    double variableHeight = margin;
    page.graphics.drawString(
      'Reporte de ventas de $storeName',
      PdfStandardFont(PdfFontFamily.helvetica, 100, style: PdfFontStyle.bold),
      brush: PdfSolidBrush(PdfColor(0, 0, 0)),
      bounds: Rect.fromLTWH(0, variableHeight, pageSize.width, 200),
      format: PdfStringFormat(alignment: PdfTextAlignment.center),
    );
    variableHeight += 200;

    page.graphics.drawString(
      "Descargado el $formattedDate".replaceAll(".", "").replaceAll('\u202F', '').trim(),
      PdfStandardFont(PdfFontFamily.helvetica, 50, style: PdfFontStyle.italic),
      brush: PdfSolidBrush(PdfColor(0, 0, 0)),
      bounds: Rect.fromLTWH(margin, variableHeight, pageSize.width, 200),
    );
    variableHeight += 150;
    page.graphics.drawString(
      'Ventas totales: \$$totalCost',
      PdfStandardFont(PdfFontFamily.helvetica, 80, style: PdfFontStyle.bold),
      brush: PdfSolidBrush(PdfColor(0, 0, 0)),
      bounds: Rect.fromLTWH(margin, variableHeight, pageSize.width, 200),
    );
    variableHeight += 100;
    page.graphics.drawImage(
      salesBitmap,
      Rect.fromLTWH(
        ((pageSize.width / 2) - (salesBitmap.width.toDouble() / 2)),
        variableHeight,
        salesBitmap.width.toDouble(),
        salesBitmap.height.toDouble(),
      ),
    );
    variableHeight += 150;
    variableHeight += salesBitmap.height.toDouble();
    page.graphics.drawString(
      'Cantidad de productos vendidos: $totalProducts',
      PdfStandardFont(PdfFontFamily.helvetica, 80, style: PdfFontStyle.bold),
      brush: PdfSolidBrush(PdfColor(0, 0, 0)),
      bounds: Rect.fromLTWH(margin, variableHeight, pageSize.width, 200),
    );
    variableHeight += 100;
    page.graphics.drawImage(
      productsBitmap,
      Rect.fromLTWH(
        ((pageSize.width / 2) - (productsBitmap.width.toDouble() / 2)),
        variableHeight,
        productsBitmap.width.toDouble(),
        productsBitmap.height.toDouble(),
      ),
    );

    await FileSaveHelper.saveAndLaunchFile(await document.save(), 'cartesian_chart.pdf');
  }

  PDFReportBloc() : super(const Initial()) {
    on<GeneratePDFReport>((event, emit) async {
      try {
        emit(const GeneratingPDF());
        await _renderPdf(
          event.salesCartesianChartKey,
          event.productsCartesianChartKey,
          event.storeName,
          event.totalCost,
          event.totalProducts,
        );
        emit(const GeneratedPDF());
      } catch (e) {
        emit(ErrorGeneratingPDF(e.toString().replaceAll("Exception: ", "")));
      }
    });

    on<SetInitState>((event, emit) async {
      emit(const Initial());
    });
  }
}
