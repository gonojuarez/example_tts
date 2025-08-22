import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import  'share_actions_selector.dart'

if(dart.library.io) 'MobileShare.dart';

abstract class ShareActions {
  void shareText(String phrase,{BuildContext? context}){}
  void shareImage(Uint8List imageData, String phrase,{BuildContext? context}){}
  void shareAudio(Uint8List audioData, String phrase,{BuildContext? context}){}
  factory ShareActions ()=> getShareActions();
}