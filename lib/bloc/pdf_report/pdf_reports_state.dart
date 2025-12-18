import 'package:equatable/equatable.dart';

abstract class PdfReportsState extends Equatable {
  const PdfReportsState();
}

class Initial extends PdfReportsState {
  const Initial();
  @override
  List<Object> get props => [];
}

class GeneratingPDF extends PdfReportsState {
  const GeneratingPDF();
  @override
  List<Object> get props => [];
}

class GeneratedPDF extends PdfReportsState {
  const GeneratedPDF();
  @override
  List<Object> get props => [];
}

class ErrorGeneratingPDF extends PdfReportsState {
  final String error;
  const ErrorGeneratingPDF(this.error);
  @override
  List<Object> get props => [error];
}
