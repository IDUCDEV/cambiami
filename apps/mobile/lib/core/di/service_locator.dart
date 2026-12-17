import 'dart:async';

import 'package:cambiami/core/di/service_locator.config.dart';
import 'package:cambiami/core/network/network_info.dart';
import 'package:cambiami/core/network/network_info_impl.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<GetIt> configureDependencies() async {
  final configured = await getIt.init();
  if (!configured.isRegistered<NetworkInfo>()) {
    configured.registerLazySingleton<NetworkInfo>(
      NetworkInfoImpl.new,
      dispose: (network) {
        if (network is NetworkInfoImpl) {
          unawaited(network.dispose());
        }
      },
    );
  }
  return configured;
}
