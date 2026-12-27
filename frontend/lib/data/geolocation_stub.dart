import '../l10n/l10n.dart';

bool isSupported() => false;
Future<(double, double)> currentPosition() async => throw UnsupportedError(l10n.dataLocationNoAccess);
