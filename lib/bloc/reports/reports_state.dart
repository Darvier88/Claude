import 'package:equatable/equatable.dart';
import 'package:token_app/models/reports.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();
}

class LoadingReports extends ReportsState {
  const LoadingReports();
  @override
  List<Object> get props => [];
}

class ReportsLoaded extends ReportsState {
  final ReportByQuantity reportByQuantity;
  final ReportByCost reportByCost;

  const ReportsLoaded(
      {required this.reportByQuantity, required this.reportByCost});
  @override
  List<Object> get props => [reportByQuantity];
}

class ErrorLoading extends ReportsState {
  final String error;
  const ErrorLoading(this.error);
  @override
  List<Object> get props => [error];
}
