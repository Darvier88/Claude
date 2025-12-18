import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:token_app/bloc/create_order/bloc.dart';
import 'package:token_app/bloc/logout/bloc.dart';
import 'package:token_app/bloc/pdf_report/bloc.dart';
import 'package:token_app/bloc/reports/bloc.dart';
import 'package:token_app/models/api_responses.dart';
import 'package:token_app/models/order.dart';
import 'package:token_app/models/reports.dart';
import 'package:token_app/providers/store_provider.dart';
import 'package:token_app/screens/balance_check_screen.dart';
import 'package:token_app/screens/last_orders_screen.dart';
import 'package:token_app/styles/app_color.dart';
import 'package:token_app/styles/text/teststyle.dart';
import 'package:token_app/widgets/basic_screens/basic_loading_screen.dart';
import 'package:token_app/widgets/basic_screens/basic_scafold.dart';
import 'package:token_app/widgets/button_widget.dart';
import 'package:token_app/widgets/create_order/order_resume.dart';
import 'package:token_app/widgets/basic_screens/basic_error_screen.dart';
import 'package:token_app/widgets/selling_point/product_card.dart';
import 'dart:math';

class CreateOrderTab extends StatefulWidget {
  const CreateOrderTab({super.key});

  @override
  State<CreateOrderTab> createState() => _CreateOrderTabState();
}

class _CreateOrderTabState extends State<CreateOrderTab> {
  List<ProductCardWidget> _getProductWidgets(StoreOrder order) {
    List<ProductCardWidget> widgets = [];
    for (Product product in order.getProducts()) {
      widgets.add(
        ProductCardWidget(product: product, count: order.getProductCount(product.id)),
      );
    }
    return widgets;
  }

  @override
  void initState() {
    BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreateOrderBloc, CreateOrderState>(
      builder: (context, state) {
        if (state is OrderUpdated) {
          return RefreshIndicator(
            onRefresh: () {
              BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
              return Future<void>.delayed(Duration.zero);
            },
            child: BasicScafold(
              title:
                  (Provider.of<StoreProvider>(context, listen: false).store != null)
                      ? Provider.of<StoreProvider>(context, listen: false).store!.name
                      : "Punto de venta desconocido",
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(builder: (context) => const LastOrdersScreen()),
                    );
                  },
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    // color: Colors.blue,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => const BalanceCheckScreen(isAdmin: false),
                      ),
                    );
                  },
                  icon: const Icon(Icons.nfc, color: Colors.white),
                ),
                IconButton(
                  onPressed: () {
                    BlocProvider.of<LogoutBloc>(context).add(const LogoutButtonPressed());
                  },
                  icon: const Icon(
                    Icons.logout,
                    // color: Colors.blue,
                  ),
                ),
              ],
              bottom: [
                if (state.order.getTotalProductCount() > 0)
                  OrderResume(order: state.order),
              ],
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Lista de productos disponibles",
                    textAlign: TextAlign.left,
                    style: StyleConstants.midBoldTS,
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 0.75,
                    children: _getProductWidgets(state.order),
                  ),
                ),
              ],
            ),
          );
        } else if (state is LoadingOrder) {
          return const BasicLoadingScreen(message: "Cargando productos");
        } else if (state is Error) {
          return BasicErrorScreen(
            error: state.error,
            title: "Punto de venta",
            errorButtonText: "Reintentar",
            onError: () {
              BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
            },
          );
        } else {
          return BasicErrorScreen(
            error: "Error: Estado desconocido en CreateOrderState",
            title: "Punto de venta",
            errorButtonText: "Reintentar",
            onError: () {
              BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
            },
          );
        }
      },
    );
  }
}

class OrdersReportTab extends StatefulWidget {
  const OrdersReportTab({super.key});

  @override
  State<OrdersReportTab> createState() => _OrdersReportTabState();
}

class _OrdersReportTabState extends State<OrdersReportTab> {
  late GlobalKey<SfCartesianChartState> _salesCartesianChartKey;
  late GlobalKey<SfCartesianChartState> _productsCartesianChartKey;
  @override
  void initState() {
    BlocProvider.of<ReportsBloc>(context).add(const LoadReports());
    BlocProvider.of<PDFReportBloc>(context).add(const SetInitState());
    _salesCartesianChartKey = GlobalKey();
    _productsCartesianChartKey = GlobalKey();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsBloc, ReportsState>(
      builder: (context, state) {
        if (state is ReportsLoaded) {
          return RefreshIndicator(
            onRefresh: () {
              BlocProvider.of<ReportsBloc>(context).add(const LoadReports());
              BlocProvider.of<PDFReportBloc>(context).add(const SetInitState());
              return Future<void>.delayed(Duration.zero);
            },
            child: BasicScafold(
              title:
                  (Provider.of<StoreProvider>(context, listen: false).store != null)
                      ? Provider.of<StoreProvider>(context, listen: false).store!.name
                      : "Punto de venta desconocido",
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => const BalanceCheckScreen(isAdmin: false),
                      ),
                    );
                  },
                  icon: const Icon(Icons.nfc, color: Colors.white),
                ),
                IconButton(
                  onPressed: () {
                    BlocProvider.of<LogoutBloc>(context).add(const LogoutButtonPressed());
                  },
                  icon: const Icon(
                    Icons.logout,
                    // color: Colors.blue,
                  ),
                ),
              ],
              bottom: [
                BlocBuilder<PDFReportBloc, PdfReportsState>(
                  builder: (context2, state2) {
                    if (state2 is Initial || state2 is GeneratedPDF) {
                      return ButtonWidget(
                        text: "Descargar",
                        onPressed:
                            state.reportByCost.totalQuantity > 0
                                ? () {
                                  BlocProvider.of<PDFReportBloc>(context2).add(
                                    GeneratePDFReport(
                                      _salesCartesianChartKey,
                                      _productsCartesianChartKey,
                                      (Provider.of<StoreProvider>(
                                                context,
                                                listen: false,
                                              ).store !=
                                              null)
                                          ? Provider.of<StoreProvider>(
                                            context,
                                            listen: false,
                                          ).store!.name
                                          : "Punto de venta desconocido",
                                      state.reportByCost.totalQuantity,
                                      state.reportByQuantity.totalQuantity,
                                    ),
                                  );
                                }
                                : null,
                      );
                    } else if (state2 is GeneratingPDF) {
                      return const ButtonWidget(text: "Descargando", onPressed: null);
                    } else {
                      return ButtonWidget(
                        text: "Error vuelva a descargar",
                        onPressed: () {
                          BlocProvider.of<PDFReportBloc>(context2).add(
                            GeneratePDFReport(
                              _salesCartesianChartKey,
                              _productsCartesianChartKey,
                              (Provider.of<StoreProvider>(context, listen: false).store !=
                                      null)
                                  ? Provider.of<StoreProvider>(
                                    context,
                                    listen: false,
                                  ).store!.name
                                  : "Punto de venta desconocido",
                              state.reportByCost.totalQuantity,
                              state.reportByQuantity.totalQuantity,
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ],
              children: [
                if (state.reportByCost.totalQuantity > 0)
                  Expanded(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Reporte de ventas",
                            textAlign: TextAlign.left,
                            style: StyleConstants.midBoldTS,
                          ),
                        ),
                        Text(
                          "\$${state.reportByCost.totalQuantity}",
                          textAlign: TextAlign.center,
                          style: StyleConstants.superNumberTS.copyWith(
                            color: Theme.of(context).appBarTheme.backgroundColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          scrollDirection: Axis.horizontal,
                          child: SfCartesianChart(
                            key: _salesCartesianChartKey,
                            isTransposed: true,
                            legend: const Legend(
                              isVisible: true,
                              position: LegendPosition.top,
                              overflowMode: LegendItemOverflowMode.scroll,
                            ),
                            primaryXAxis: const CategoryAxis(
                              labelRotation: 90,
                              interval: 1,
                              majorGridLines: MajorGridLines(width: 0),
                              axisLine: AxisLine(width: 0),
                            ),
                            primaryYAxis: NumericAxis(
                              majorGridLines: const MajorGridLines(width: 0),
                              axisLine: const AxisLine(width: 0),
                              interval: 2,
                              maximum:
                                  (state.reportByCost.reportPoints
                                          .map((e) => e.value)
                                          .toList()
                                          .reduce(max)
                                          .ceil()
                                          .toDouble() *
                                      1.50),
                            ),
                            tooltipBehavior: TooltipBehavior(enable: true),
                            series: <CartesianSeries>[
                              BarSeries<ReportCostPoint, String>(
                                name: 'Ingreso por producto',
                                color: AppColor.secondaryColor(),
                                dataLabelSettings: DataLabelSettings(
                                  isVisible: true,
                                  labelAlignment: ChartDataLabelAlignment.outer,
                                  builder: (
                                    data,
                                    point,
                                    series,
                                    pointIndex,
                                    seriesIndex,
                                  ) {
                                    return Text(
                                      "\$${point.y}",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    );
                                  },
                                ),
                                dataSource: state.reportByCost.reportPoints,
                                xValueMapper:
                                    (ReportCostPoint data, _) => data.productName,
                                yValueMapper: (ReportCostPoint data, _) => data.value,
                              ),
                            ],
                          ),
                        ),
                        SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          scrollDirection: Axis.horizontal,
                          child: SfCartesianChart(
                            key: _productsCartesianChartKey,
                            isTransposed: true,
                            legend: const Legend(
                              isVisible: true,
                              position: LegendPosition.top,
                              overflowMode: LegendItemOverflowMode.scroll,
                            ),
                            primaryXAxis: const CategoryAxis(
                              labelRotation: 90,
                              interval: 1,
                              majorGridLines: MajorGridLines(width: 0),
                              axisLine: AxisLine(width: 0),
                            ),
                            primaryYAxis: NumericAxis(
                              majorGridLines: const MajorGridLines(width: 0),
                              axisLine: const AxisLine(width: 0),
                              maximum:
                                  (state.reportByQuantity.reportPoints
                                          .map((e) => e.value)
                                          .toList()
                                          .reduce(max)
                                          .ceil() *
                                      1.5),
                            ),
                            tooltipBehavior: TooltipBehavior(enable: true),
                            series: <CartesianSeries>[
                              BarSeries<ReportQttyPoint, String>(
                                name: 'Cantidad de productos',
                                color: AppColor.secondaryColor(),
                                dataLabelSettings: DataLabelSettings(
                                  isVisible: true,
                                  labelAlignment: ChartDataLabelAlignment.outer,
                                  builder: (
                                    data,
                                    point,
                                    series,
                                    pointIndex,
                                    seriesIndex,
                                  ) {
                                    return Text(
                                      "${point.y}",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    );
                                  },
                                ),
                                dataSource: state.reportByQuantity.reportPoints,
                                xValueMapper:
                                    (ReportQttyPoint data, _) => data.productName,
                                yValueMapper: (ReportQttyPoint data, _) => data.value,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Expanded(
                    child: Center(
                      child: Text(
                        "No hay ventas para mostrar",
                        style: StyleConstants.midBoldTS,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          );
        } else if (state is LoadingReports) {
          return const BasicLoadingScreen(message: "Cargando reportes");
        } else if (state is ErrorLoading) {
          return BasicErrorScreen(
            error: state.error,
            title: "Punto de venta",
            errorButtonText: "Reintentar",
            onError: () {
              BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
            },
          );
        } else {
          return BasicErrorScreen(
            error: "Error: Estado desconocido en CreateOrderState",
            title: "Punto de venta",
            errorButtonText: "Reintentar",
            onError: () {
              BlocProvider.of<CreateOrderBloc>(context).add(const NewOrder());
            },
          );
        }
      },
    );
  }
}

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final list = [const CreateOrderTab(), const OrdersReportTab()];
  int _selectedIndex = 0;
  final bottomNavigationBarItems = [
    const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ventas'),
    const BottomNavigationBarItem(
      icon: Icon(Icons.account_balance_wallet),
      label: 'Reportes',
    ),
  ];

  void onTab(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: list),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: onTab,
        items: bottomNavigationBarItems,
      ),
    );
  }
}
