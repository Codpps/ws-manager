class Api {
  static const String baseUrl = "http://192.168.20.12:5100/WEBADMIN";

  static const String login = "$baseUrl/api/PAMS/ApiAuth/v1/FPostLogin?lang=id";

  static const String profile = "$baseUrl/api/ApiUtilUser/v1/FGetProfile";

  static const String documents =
      "$baseUrl/api/ADMIN/ApiApproval/v1/FGetWaitingApprovals";
}
