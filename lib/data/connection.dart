import 'dart:io';

/// Whether the phone can reach the internet. The map tiles need it; everything else in the
/// demo app works offline.
///
/// It is a variable so that widget tests, which have no network, can replace it.
Future<bool> Function() hasInternet = _lookUpMapServer;

Future<bool> _lookUpMapServer() async {
  try {
    final result = await InternetAddress.lookup('basemaps.cartocdn.com').timeout(const Duration(seconds: 3));
    return result.isNotEmpty;
  } on Exception {
    return false;
  }
}
