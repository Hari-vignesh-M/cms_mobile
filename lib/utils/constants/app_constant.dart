class AppConstant {
  AppConstant._();

  static const String appName = 'CMS';

  /// Name recorded against every status change / follow-up / demo until real
  /// authentication is wired in.
  static const String currentUser = 'CMS Admin';

  static const int defaultPageSize = 10;
  static const List<int> pageSizes = [10, 20, 50];
}
