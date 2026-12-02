import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'talker.g.dart';

@Riverpod(keepAlive: true, name: 'talkerProvider')
Talker _talker(Ref ref) => throw UnimplementedError(
  'Talker logger has not been overridden in main.dart. Ensure this provider is overridden inside ProviderContainer in main.dart.',
);
