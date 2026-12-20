/// Contrato de conectividad real (D12, ADR 0008).
///
/// La capa de dominio/datos depende de este contrato, no del plugin.
abstract class NetworkInfo {
  Future<bool> get hasInternetAccess;

  Stream<bool> get onStatusChange;
}
