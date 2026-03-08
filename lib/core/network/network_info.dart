abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl();
  
  @override
  Future<bool> get isConnected async {
    // Simplified - always return true for now
    return true;
  }
  
  @override
  Stream<bool> get onConnectivityChanged {
    // Simplified - return a stream that always emits true
    return Stream.value(true);
  }
}
