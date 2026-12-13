import 'dart:io';

/// Copies a file chosen with the file picker into [appDir] and returns the new
/// path. The picker hands out copies in the cache folder, which Android may
/// empty at any time.
Future<String> persistPickedFile(String sourcePath, Directory appDir) async {
  final name = sourcePath.split(RegExp(r'[/\\]')).last;
  final folder = Directory(
    '${appDir.path}/admin_files/${DateTime.now().microsecondsSinceEpoch}',
  );
  await folder.create(recursive: true);
  final copy = await File(sourcePath).copy('${folder.path}/$name');
  return copy.path;
}
