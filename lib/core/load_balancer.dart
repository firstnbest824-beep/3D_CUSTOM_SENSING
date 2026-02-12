class LoadBalancer {
  final List<String> _servers;
  int _currentServerIndex = 0;

  LoadBalancer(this._servers);

  String get nextServer {
    final server = _servers[_currentServerIndex];
    _currentServerIndex = (_currentServerIndex + 1) % _servers.length;
    return server;
  }
}