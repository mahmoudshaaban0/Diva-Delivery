import 'dart:convert';
import 'dart:io';

import 'package:mason/mason.dart';

/// Adds the feature's endpoint key, so the generated data source compiles
/// and follows the "endpoints live in the env files" rule:
/// - `<NAME>_ENDPOINT` in every `env/*.json` (value `/<name>`);
/// - `static const String <name>Endpoint = String.fromEnvironment(...)` on
///   `Env` (`lib/core/constants/env.dart`).
void run(HookContext context) {
  final logger = context.logger;
  final words = _words(context.vars['name'] as String);
  final constant = '${words.map((w) => w.toUpperCase()).join('_')}_ENDPOINT';
  final pascal = words
      .map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join();
  final camel = '${pascal[0].toLowerCase()}${pascal.substring(1)}Endpoint';
  final path = '/${words.map((w) => w.toLowerCase()).join('-')}';

  // ---- env/*.json ------------------------------------------------------
  final envDir = Directory('env');
  if (envDir.existsSync()) {
    for (final file in envDir.listSync().whereType<File>()) {
      if (!file.path.endsWith('.json')) continue;
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      if (json.containsKey(constant)) continue;
      json[constant] = path;
      file.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(json)}\n',
      );
      logger.info('Added $constant to ${file.path}');
    }
  } else {
    logger.warn('env/ not found (run from the project root): add $constant.');
  }

  // ---- Env -------------------------------------------------------------
  final envFile = File('lib/core/constants/env.dart');
  if (!envFile.existsSync()) {
    logger.warn('env.dart not found: add Env.$camel yourself.');
    return;
  }
  var env = envFile.readAsStringSync();
  if (env.contains(" $camel ")) {
    logger.warn('Env.$camel already exists.');
  } else {
    final end = env.lastIndexOf('}');
    env = '${env.substring(0, end).trimRight()}\n\n'
        '  // ${words.join(' ')}.\n'
        '  static const String $camel = String.fromEnvironment(\n'
        "    '$constant',\n"
        '  );\n'
        '}\n';
    envFile.writeAsStringSync(env);
    Process.runSync('dart', ['format', envFile.path]);
    logger.info('Added Env.$camel');
  }

  // Templates can't know the final line lengths, so format the output.
  final snake = words.map((w) => w.toLowerCase()).join('_');
  Process.runSync('dart', ['format', 'lib/features/$snake']);

  logger
    ..success('Feature ready. Next:')
    ..info('  fvm dart run build_runner build --delete-conflicting-outputs')
    ..info('  (registers the data source, repository and cubit with '
        'injectable)');
}

List<String> _words(String s) => s
    .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]} ${m[2]}')
    .split(RegExp(r'[\s_\-]+'))
    .where((w) => w.isNotEmpty)
    .toList();
