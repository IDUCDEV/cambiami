import 'package:cambiami/core/network/network_info.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Adapter real: el único lugar que importa el paquete de conectividad.
///
/// Usa una instancia propia (`createInstance`), nunca el singleton global.
class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl({InternetConnection? connection})
    : _connection = connection ?? InternetConnection.createInstance();

  final InternetConnection _connection;

  @override
  Future<bool> get hasInternetAccess => _connection.hasInternetAccess;

  @override
  Stream<bool> get onStatusChange => _connection.onStatusChange.map(
    (status) => status == InternetStatus.connected,
  );

  Future<void> dispose() => _connection.dispose();
}
