// ignore_for_file: avoid_print

import 'dart:io';

void main(List<String> args) {
  final pubspecFile = File('pubspec.yaml');
  if (!pubspecFile.existsSync()) {
    print('Error: pubspec.yaml not found.');
    exit(1);
  }

  final content = pubspecFile.readAsStringSync();
  final versionRegex = RegExp(r'^version:\s*([0-9]+)\.([0-9]+)\.([0-9]+)\+([0-9]+)', multiLine: true);
  final match = versionRegex.firstMatch(content);

  if (match == null) {
    print('Error: Could not find valid version: X.Y.Z+B in pubspec.yaml');
    exit(1);
  }

  int major = int.parse(match.group(1)!);
  int minor = int.parse(match.group(2)!);
  int patch = int.parse(match.group(3)!);
  int build = int.parse(match.group(4)!);

  final type = args.isNotEmpty ? args[0].toLowerCase() : 'build';

  if (type == 'major') {
    major++;
    minor = 0;
    patch = 0;
  } else if (type == 'minor') {
    minor++;
    patch = 0;
  } else if (type == 'patch') {
    patch++;
  }
  build++;

  final newVersion = '$major.$minor.$patch+$build';
  final newContent = content.replaceFirst(versionRegex, 'version: $newVersion');
  pubspecFile.writeAsStringSync(newContent);

  print('Bumped version from ${match.group(0)} to version: $newVersion');
}
