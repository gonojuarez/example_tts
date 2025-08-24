import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
enum TTSVolume{MUTE,LOW,MEDIUM,HIGH,MAX}
enum TtsState { unavailable, initializing, ready, speaking, stopped, paused }
class TTSProvider {
  static final TTSProvider _instance = TTSProvider._internal();

  factory TTSProvider() => _instance;
  TTSProvider._internal();


  final FlutterTts _flutterTts = FlutterTts();
  bool _isTtsInitialized = false;
  bool get initilized => _isTtsInitialized;

  FlutterTts get tts => _flutterTts;

  final ValueNotifier<TtsState> state = ValueNotifier(TtsState.unavailable);


  String _language = 'en';

  String? _lastSpokenText; // To store the last spoken text for resume

  String get language=> _language;

  TTSVolume _volume = TTSVolume.MEDIUM;

  Future<void> setState(TtsState value)async{
    state.value =value;
  }

  Future<void> initializeTts() async {
    try {
      if(!kIsWeb){
        if(Platform.isIOS){
          _flutterTts.setSharedInstance(true);
          await _flutterTts.setIosAudioCategory(IosTextToSpeechAudioCategory.ambient,
              [
                IosTextToSpeechAudioCategoryOptions.allowBluetooth,
                IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
                IosTextToSpeechAudioCategoryOptions.mixWithOthers
              ],
              IosTextToSpeechAudioMode.voicePrompt
          );
        }
        await _flutterTts.awaitSynthCompletion(true);
      }
      _flutterTts.setVolume(_getVolume(_volume));
      _isTtsInitialized = true;
      setState(TtsState.ready);
    } catch (e) {
      log('$e',name: 'ttsError');
      state.value = TtsState.unavailable;
    }
  }

  Future<void> speak(String text) async {
    if(text.isNotEmpty){
      state.value = TtsState.speaking;
      _flutterTts.speak(text);
    }
  }

  Future<void> changeLanguage(String lang)async {
    _language = lang;
    _flutterTts.setLanguage(_language);
    stop();
  }


  Future<void> stop() async {
    _flutterTts.stop();
    setState(TtsState.stopped);
  }

  double _getVolume(TTSVolume volume){
    switch(volume){
      case TTSVolume.MUTE:
        return 0.0;
      case TTSVolume.LOW:
        return 0.25;
      case TTSVolume.MEDIUM:
        return 0.5;
      case TTSVolume.HIGH:
        return 0.75;
      case TTSVolume.MAX:
        return 1.0;
      default:
        return 0.5;
    }
  }

  Future<void> chooseVolume(TTSVolume volume)async{
    _volume = volume;
    initializeTts();
  }



}