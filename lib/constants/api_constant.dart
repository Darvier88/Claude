class ApiUrl {
  // static const String _baseUrl = "fmb7qb9d-3030.use2.devtunnels.ms";

  // static const String _baseUrl = "192.168.100.92:3030"; // Macak
  // static const String _baseUrl = "192.168.100.12:3035"; // BioDynamics

  // static const String _baseUrl = "biodynamics.tech";
  // static const String _apiUrl = "macak_dev";

  static const String _baseUrl = "macak.tech";
  static const String _apiUrl = "api";

  static const String _imagesUrl = "/images";
  static const String _loginEndpoint = "/user/login";
  static const String _validateSessionEndpoint = "/user/validate";
  static const String _attenderEndpoint = "/attender";
  static const String _loginAttenderEndpoint = "/attender/login";
  static const String _validateSessionAttenderEndpoint = "/attender/validate";
  static const String _eventEndpoint = "/event";
  static const String _storeEndpoint = "/store";
  static const String _orderEndpoint = "/order";
  static const String _getNOrdersEndpoint = "/order/last_n_orders";
  static const String _getNTransactionsEndpoint = "/transaction/get_n_transactions";
  static const String _getNOrdersByCode = "/transaction/get_n_orders";
  static const String _cancelLastTransactionEndpoint =
      "/transaction/cancel_last_recharge";
  static const String _cancelLastOrderEndpoint = "/transaction/cancel_order";
  static const String _tokenByIdEndpoint = "/token";
  static const String _tokenTransferEndpoint = "/token/transfer";
  static const String _tokenByAttenderIdEndpoint = "/token/by_attender";
  static const String _tokenByCodeEndpoint = "/token/by_code";
  static const String _rechargeBalanceEndpoint = "/token/recharge_balance";
  static const String _rechargeBalanceAttenderEndpoint =
      "/token/recharge_balance_attender";
  static const String _productsByStoreEndpoint = "/store/products";
  static const String _reportByQuantityEndpoint = "/dashboard/sold_products";
  static const String _reportByCostEndpoint = "/dashboard/total_per_product";
  static const String _dashboardStoreEndpoint = "/dashboard/store";

  static const String _purchaseTicketEndpoint = "/purchase_ticket";
  static const String _purchaseTicketItemEndpoint = "/purchase_ticket_item";
  static const String _prechargeTransactionEndpoint = "/precharge_transaction";

  static const String _getAllEventsEndpoint = "/event/get_all";
  static const String _getImageByEventEndpoint = "/image/";
  static const String _getTicketsByEventEndpoint = "/ticket/event";
  static const String _getPurchaseTicketsByAttenderEndpoint = "/purchase_ticket/attender";
  static const String _checkEventUserEndpoint = "/precharge_transaction/total";
  static const String _deleteAccountEndpoint = "/attender/me";
  static const String _logoutAllSessionsEndpoint = "/attender/logout-all-sessions";
  static const String _changePasswordEndpoint = "/attender/change-password";
  static const String _linkDocumentEndpoint = "/attender/link-document";

  static const String _validateEventCodeEndpoint = "/event/validate_code";
  static const String _checkPurchaseTicketItemEndpoint = "/purchase_ticket_item/check";
  static const String _requestPasswordResetEndpoint = "/attender/request-password-reset";
  static const String _resetPasswordEndpoint = "/attender/reset-password";
  static const String _downloadTicketEndpoint = "/purchase_ticket/download_ticket";
  static const String _sendTicketEndpoint = "/purchase_ticket/send_ticket";

  static const String _payphoneTransactionEndpoint = "/payphone_transaction";
  static const String _payphoneTransactionPendingByAttenderEndpoint =
      "/payphone_transaction/pending/by_attender";
  static const String _payphoneTransactionUpdateByClientTransactionIdEndpoint =
      "/payphone_transaction/by_client_id";

  static String get baseUrl => _baseUrl;

  static String get imagesUrl => _apiUrl + _imagesUrl;

  static String get loginEndpoint => _apiUrl + _loginEndpoint;
  static String get validateSessionEndpoint => _apiUrl + _validateSessionEndpoint;

  static String get attenderEndpoint => _apiUrl + _attenderEndpoint;
  static String get registerAttenderEndpoint => _apiUrl + _attenderEndpoint;
  static String get loginAttenderEndpoint => _apiUrl + _loginAttenderEndpoint;
  static String get validateSessionAttenderEndpoint =>
      _apiUrl + _validateSessionAttenderEndpoint;

  static String get eventEndpoint => _apiUrl + _eventEndpoint;
  static String get storeEndpoint => _apiUrl + _storeEndpoint;
  static String get orderEndpoint => _apiUrl + _orderEndpoint;
  static String get getNOrdersEndpoint => _apiUrl + _getNOrdersEndpoint;
  static String get getNTransactionsEndpoint => _apiUrl + _getNTransactionsEndpoint;
  static String get getNOrdersByCode => _apiUrl + _getNOrdersByCode;
  static String get cancelLastTransactionEndpoint =>
      _apiUrl + _cancelLastTransactionEndpoint;
  static String get cancelLastOrderEndpoint => _apiUrl + _cancelLastOrderEndpoint;
  static String get tokenByIdEndpoint => _apiUrl + _tokenByIdEndpoint;
  static String get tokenByCodeEndpoint => _apiUrl + _tokenByCodeEndpoint;
  static String get tokenByAttenderIdEndpoint => _apiUrl + _tokenByAttenderIdEndpoint;
  static String get rechargeBalanceEndpoint => _apiUrl + _rechargeBalanceEndpoint;
  static String get rechargeBalanceAttenderEndpoint =>
      _apiUrl + _rechargeBalanceAttenderEndpoint;
  static String get productsByStoreEndpoint => _apiUrl + _productsByStoreEndpoint;

  static String get reportByQuantityEndpoint => _apiUrl + _reportByQuantityEndpoint;
  static String get reportByCostEndpoint => _apiUrl + _reportByCostEndpoint;
  static String get dashboardStoreEndpoint => _apiUrl + _dashboardStoreEndpoint;

  static String get getAllEventsEndpoint => _apiUrl + _getAllEventsEndpoint;
  static String get getPurchaseTicketsByAttenderEndpoint =>
      _apiUrl + _getPurchaseTicketsByAttenderEndpoint;
  static String get getTicketsByEventEndpoint => _apiUrl + _getTicketsByEventEndpoint;
  static String get getImageByEventEndpoint => _apiUrl + _getImageByEventEndpoint;

  static String get purchaseTicketEndpoint => _apiUrl + _purchaseTicketEndpoint;
  static String get purchaseTicketItemEndpoint => _apiUrl + _purchaseTicketItemEndpoint;
  static String get prechargeTransactionEndpoint =>
      _apiUrl + _prechargeTransactionEndpoint;
  static String get checkEventUserEndpoint => _apiUrl + _checkEventUserEndpoint;
  static String get deleteAccountEndpoint => _apiUrl + _deleteAccountEndpoint;
  static String get logoutAllSessionsEndpoint => _apiUrl + _logoutAllSessionsEndpoint;
  static String get changePasswordEndpoint => _apiUrl + _changePasswordEndpoint;
  static String get linkDocumentEndpoint => _apiUrl + _linkDocumentEndpoint;
  static String get tokenTransferEndpoint => _apiUrl + _tokenTransferEndpoint;

  static String get validateEventCodeEndpoint => _apiUrl + _validateEventCodeEndpoint;

  static String get checkPurchaseTicketItemEndpoint =>
      _apiUrl + _checkPurchaseTicketItemEndpoint;
  static String get requestPasswordResetEndpoint =>
      _apiUrl + _requestPasswordResetEndpoint;
  static String get resetPasswordEndpoint => _apiUrl + _resetPasswordEndpoint;
  static String get downloadTicketEndpoint => _apiUrl + _downloadTicketEndpoint;
  static String get sendTicketEndpoint => _apiUrl + _sendTicketEndpoint;

  static String get payphoneTransactionEndpoint => _apiUrl + _payphoneTransactionEndpoint;
  static String get payphoneTransactionPendingByAttenderEndpoint =>
      _apiUrl + _payphoneTransactionPendingByAttenderEndpoint;
  static String get payphoneTransactionUpdateByClientTransactionIdEndpoint =>
      _apiUrl + _payphoneTransactionUpdateByClientTransactionIdEndpoint;
}

class PayPhoneConfig {
  static const String baseUrl = "https://pay.payphonetodoesposible.com";
  static const String bearerToken =
      "b5PKtsTYUoqo3_554yDOClTJkMr3wEG6OFNG02N92zvbt1jgMamRSoERXZuoRxItwfhbhVL2C_S-JYqTwhq7KDQYU-396ARY60_KIPB6wwa_wBpKa-beSpYNLushPr6t1_Mezg6JoYhj8sDhnEtS1hd9uq7M-BwUcLhD9DcwAOU-6IekTRn0qab_YvpB1uw0Ha5dNy5KmScbi9Jri4XL8rsd2TBmf-STJyxKpu2yu504sNefe54XvADla5it72Zv5EqFvY2uSY5hDme5sUDRMg3K2TJXUn-EKUBzj4sXvBneXoI-n_i_axI8asncGIq8BweZRQ";
  static const String bearerTokenTest =
      "RXM9ASFc9ADLnPoiLWTh7YNCgU02JSUdIiB4O4seRzni0JIhoO7fqSLQIvPSHULtV7eRQUJJHzx_KvmzatHwKeHgK0owfsrnv6UzHisojlJYRGZRWtv_MzVQE5R2QB0DJ39W8H8Xvzl4yeJvGH5Dbjypftts9GeeYvp_FJA7GT8X6UQkUo42YWoeAAtEup64y5tJY9mae_eD9EyATMBY05VeuxSVbrvfGfTMUMWTjcHjHX8ho40oQsGz3K6Z2iQqYbcneKteNfY9Fr4AQTpJ3OS7y755eL407Uf51sk3TiC0FTrYpuNdGm9UZgMSqCIi7ojLbg";

  static const String linksEndpoint = "/api/Links";
  static const String saleEndpoint = "/api/Sale/client";

  static Map<String, String> get headers => {
    'Authorization': 'Bearer $bearerToken',
    'Content-Type': 'application/json',
  };
}
