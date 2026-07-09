class AppSession {
  const AppSession({
    required this.siteUrl,
    required this.sessionId,
    required this.userName,
    this.salt = '',
  });

  final String siteUrl;
  final String sessionId;
  final String userName;
  final String salt;
}
