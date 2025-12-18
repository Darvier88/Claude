import 'package:equatable/equatable.dart';

abstract class ReportsEvent extends Equatable {
  const ReportsEvent();
}

class LoadReports extends ReportsEvent {
  const LoadReports();

  @override
  List<Object> get props => [];
}
