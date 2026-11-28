import 'dart:io';

const _usage =
    'Run from the Flutter project root: dart scaffold.dart <feature> [--injectable]';
final _featureName = RegExp(r'^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$');

void main(List<String> arguments) {
  if (arguments.length == 1 && arguments.single == '--help') {
    stdout.writeln(_usage);
    return;
  }
  if (arguments.isEmpty ||
      arguments.length > 2 ||
      (arguments.length == 2 && arguments.last != '--injectable') ||
      !_featureName.hasMatch(arguments.first)) {
    stderr.writeln(_usage);
    exitCode = 2;
    return;
  }

  try {
    final feature = arguments.first;
    _createFeature(
      Directory.current,
      feature,
      injectable: arguments.length == 2,
    );
    stdout.writeln('Created lib/features/$feature with Page, Cubit and State.');
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 2;
  } on FileSystemException catch (error) {
    stderr.writeln(error);
    exitCode = 2;
  }
}

void _createFeature(
  Directory root,
  String feature, {
  required bool injectable,
}) {
  if (!File.fromUri(root.uri.resolve('pubspec.yaml')).existsSync() ||
      !Directory.fromUri(root.uri.resolve('lib/')).existsSync()) {
    throw const FormatException(
      'Run this script from the Flutter project root with pubspec.yaml and lib/.',
    );
  }

  final parent = Directory.fromUri(root.uri.resolve('lib/features/'));
  final target = Directory.fromUri(parent.uri.resolve(feature));
  _requireFreePath(target, feature);

  parent.createSync(recursive: true);
  final staging = parent.createTempSync('.$feature-');
  final words = feature
      .split('_')
      .map((word) => word[0].toUpperCase() + word.substring(1));
  final type = words.join();
  final title = words.join(' ');
  try {
    for (final template in _sources(feature, type, title, injectable).entries) {
      File.fromUri(staging.uri.resolve(template.key))
        ..createSync(recursive: true)
        ..writeAsStringSync(template.value);
    }
    _requireFreePath(target, feature);
    staging.renameSync(target.path);
  } finally {
    if (staging.existsSync()) staging.deleteSync(recursive: true);
  }
}

void _requireFreePath(Directory target, String feature) {
  if (FileSystemEntity.typeSync(target.path, followLinks: false) !=
      FileSystemEntityType.notFound) {
    throw FormatException(
      'A feature already exists at lib/features/$feature/.',
    );
  }
}

Map<String, String> _sources(
  String feature,
  String type,
  String title,
  bool injectable,
) => {
  'presentation/pages/${feature}_page.dart':
      '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/${feature}_cubit.dart';
import '../cubit/${feature}_state.dart';

class ${type}Page extends StatelessWidget {
  const ${type}Page({required this.createCubit, super.key});

  final ${type}Cubit Function() createCubit;

  @override
  Widget build(BuildContext context) => BlocProvider<${type}Cubit>(
    create: (_) => createCubit(),
    child: BlocBuilder<${type}Cubit, ${type}State>(
      builder: (context, state) => Center(child: Text(state.title)),
    ),
  );
}
''',
  'presentation/cubit/${feature}_cubit.dart':
      '''
import 'package:flutter_bloc/flutter_bloc.dart';
${injectable ? "import 'package:injectable/injectable.dart';\n" : ''}
import '${feature}_state.dart';

${injectable ? '@injectable\n' : ''}class ${type}Cubit extends Cubit<${type}State> {
  ${type}Cubit() : super(const ${type}State(title: '$title'));
}
''',
  'presentation/cubit/${feature}_state.dart':
      '''
final class ${type}State {
  const ${type}State({required this.title});

  final String title;
}
''',
};
