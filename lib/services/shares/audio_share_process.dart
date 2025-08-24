import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tts_example/services/shares/share_actions.dart';
import 'package:tts_example/tts_provider.dart';
import 'package:path_provider/path_provider.dart';


class AudioShareProcess{
  static const platform = MethodChannel('com.package/example/export_audio');

  ShareSentences(String sentences)async{
    Directory? tempDir = await getTemporaryDirectory();
    String name = '${DateTime.now().millisecondsSinceEpoch}';
    String wavPath = '${tempDir.path}/${name}.wav';

    // Create the initial .wav file from TTS. This is our input file.
    await TTSProvider().tts.synthesizeToFile(sentences, wavPath, true);
    if(Platform.isAndroid){
    try {
      // 2. Invoke the native method via your channel.
      //    Pass the path of the .wav file you just created.

      final String? outputPath = await platform.invokeMethod('exportAudio', {
        'inputPath': wavPath,
      });

      if (outputPath != null && outputPath.isNotEmpty) {
        // --- SUCCESS ---
        // The native code successfully converted the file.
        print('Native conversion successful. Output at: $outputPath');

        final File convertedFile = File(outputPath);
        final Uint8List audioData = await convertedFile.readAsBytes();

        // Share the final audio data
        ShareActions().shareAudio(audioData, sentences);

        // Clean up the converted file after sharing
        await convertedFile.delete();

      } else {
        // Handle cases where the native code returns null or an empty path
        print('Error: Native export returned a null or empty path.');
      }

    } on PlatformException catch (e) {
      // --- FAILURE ---
      // Handle any errors that occurred on the native side.
      print('Error calling platform channel: ${e.message}');
    } finally {
      // Always clean up the original .wav file
      await File(wavPath).delete();
    }
  } else if(Platform.isIOS){
      try {
        // 1. Invoke the native method, passing the 'text' directly.
        final String? outputPath = await platform.invokeMethod('exportAudio', {
          'text': sentences, // Pass the text to be synthesized
        });

        if (outputPath != null && outputPath.isNotEmpty) {
          // --- SUCCESS ---
          print('Native TTS synthesis successful. Output at: $outputPath');

          final File convertedFile = File(outputPath);
          final Uint8List audioData = await convertedFile.readAsBytes();

          // Share the final audio data
          ShareActions().shareAudio(audioData, sentences);

          // Clean up the file created by the native code
          await convertedFile.delete();

        } else {
          print('Error: Native export returned a null or empty path.');
        }

      } on PlatformException catch (e) {
        print('Error calling platform channel: ${e.message}');
      }
    }
  }

}