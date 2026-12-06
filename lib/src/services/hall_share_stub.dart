import 'package:share_plus/share_plus.dart';

Future<void> shareHallJson(String json) {
  return Share.share(json, subject: 'Spoke Card');
}
