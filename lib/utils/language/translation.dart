import 'package:meerolink/utils/language/hi.dart';
import 'package:get/get.dart';

import 'mr.dart';
import 'en.dart';

class Translation extends Translations {
  @override
  // TODO: implement keys
  Map<String, Map<String, String>> get keys => {'en': en, 'mr': mr, 'hi': hi};
}
