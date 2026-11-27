import 'package:shared/shared.dart';

import '../di/di.dart' as di;
import 'supabase_config.dart';

class DataConfig extends Config {
  DataConfig._();

  factory DataConfig.getInstance() {
    return _instance;
  }

  static final DataConfig _instance = DataConfig._();

  @override
  Future<void> config() async {
    await SupabaseConfig().init();
    await di.configureInjection();
  }
}
