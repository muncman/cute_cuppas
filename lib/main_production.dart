import 'package:cute_cuppas/app/app.dart';
import 'package:cute_cuppas/bootstrap.dart';

void main() {
  bootstrap(
    ({required apiClient}) => App(apiClient: apiClient),
  );
}
