import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tts_example/services/shares/share_actions.dart';


class MobileShare implements ShareActions {
  @override
  void shareText(String phrase,{BuildContext? context}) {
    Share.share(phrase);
  }

  @override
  void shareImage(Uint8List imageData, String phrase,{BuildContext? context}) {
    Share.shareXFiles([XFile.fromData(imageData,mimeType: 'image/png')],text: phrase);
  }
  @override
  void shareAudio(Uint8List audioData,String phrase,{BuildContext? context})async{


    // Encode to Opus format using FFmpeg

    Share.shareXFiles([XFile.fromData(audioData,mimeType: 'audio/ogg')]);


    // Check if the file was created

  }
}

ShareActions getShareActions()=> MobileShare();