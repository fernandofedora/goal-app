import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/session_controller.dart';

extension UserScopeRef on Ref {
  /// Hace que un provider de datos se reconstruya al cambiar de cuenta, para
  /// que nunca muestre datos en caché de otro usuario.
  String? watchUserId() =>
      watch(currentUserProvider.select((user) => user?.publicId));
}
