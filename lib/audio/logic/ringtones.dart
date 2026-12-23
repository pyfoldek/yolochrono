import 'dart:io';
import 'dart:math';

import 'package:clock_app/common/data/paths.dart';
import 'package:clock_app/common/types/file_item.dart';
import 'package:clock_app/common/utils/list_storage.dart';
import 'package:clock_app/developer/logic/logger.dart';
import 'package:flutter/services.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart';

const _ringtonesChannel = MethodChannel('yolochrono/ringtones');

/// Alarm sounds of the phone. Empty in background isolates, and while the
/// system is still scanning its media.
Future<List<FileItem>> _querySystemRingtones() async {
  try {
    final sounds = await _ringtonesChannel
            .invokeListMethod<Map<Object?, Object?>>('getAlarmSounds') ??
        [];
    return sounds
        .map((sound) => FileItem(sound['title'] as String,
            sound['uri'] as String, FileItemType.audio,
            isDeletable: false))
        .toList();
  } on PlatformException catch (e) {
    logger.e("Could not read system ringtones: ${e.message}");
  } on MissingPluginException {
    // No activity, as in tests and background isolates.
  }
  return [];
}

/// Adds the system sounds if they could not be read on the first launch.
Future<void> addMissingSystemRingtones() async {
  bool isSystem(FileItem item) => item.uri.startsWith('content://');

  if ((await loadList<FileItem>("ringtones")).any(isSystem)) return;
  final system = await _querySystemRingtones();
  if (system.isEmpty) return;
  // Read again: the list may have changed while the system was answering.
  final saved = await loadList<FileItem>("ringtones");
  await saveList<FileItem>("ringtones", [...saved, ...system]);
}

Future<List<FileItem>> getSystemRingtones() async {
  final ringtones = await _querySystemRingtones();

  // If no ringtones are found, add a default one
  if (ringtones.isEmpty) {
    ByteData data = await rootBundle.load("assets/ringtones/default.mp3");
    List<int> bytes =
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

    String path = join(getRingtonesDirectoryPathSync(), "default.mp3");
    await File(path).writeAsBytes(bytes);

    ringtones
        .add(FileItem("Default", path, FileItemType.audio, isDeletable: false));
  }
  return ringtones;
}

Future<String> getDefaultRingtoneUri() async {
  return (await loadList<FileItem>("ringtones"))
      .firstWhere((ringtone) => ringtone.type == FileItemType.audio)
      .uri;
}

Future<int> getRandomRingtoneIndex() async {
  final ringtonesCount = (await loadList<FileItem>("ringtones")).length;
  Random random = Random();
  return random.nextInt(ringtonesCount);
}

Future<List<int>> getNRandomRingtoneIndices(int n) async {
  final ringtonesCount = (await loadList<FileItem>("ringtones")).length;
  Random random = Random();
  List<int> indices = [];
  while (indices.length < n) {
    int index = random.nextInt(ringtonesCount);
    indices.add(index);
  }
  return indices;
}

const methodChannel = MethodChannel('com.vicolo.chrono/documents');

Future<String> getRingtoneUri(FileItem fileItem) async {
  switch (fileItem.type) {
    case FileItemType.directory:
      try {
        List<FileSystemEntity> audioFiles =
            (await Directory(fileItem.uri).list(recursive: true).toList())
                .whereType<File>()
                .where((item) =>
                    lookupMimeType(item.path)?.startsWith('audio/') ?? false)
                .toList();

        if (audioFiles.isNotEmpty) {
          logger.t("Audio files found in directory ${fileItem.uri}");
          Random random = Random();
          int index = random.nextInt(audioFiles.length);
          FileSystemEntity documentFile = audioFiles[index];
          // logger.t("${documentFile.name} ${documentFile.uri}");
          return documentFile.uri.toString();
        } else {
          logger.t(
              "No audio files found in directory ${fileItem.uri}, using default");
          // Choose a default ringtone if directory doesn't have any audio
          return await getDefaultRingtoneUri();
        }
      } catch (e) {
        logger.e("Error loading melody from directory: $e");
        return await getDefaultRingtoneUri();
      }

    case FileItemType.audio:
      return fileItem.uri;

    default:
      return await getDefaultRingtoneUri();
  }
}
