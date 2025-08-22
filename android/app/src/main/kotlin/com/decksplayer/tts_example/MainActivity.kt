package com.decksplayer.tts_example

import android.net.Uri
import androidx.annotation.NonNull
import androidx.core.content.ContextCompat
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.transformer.Composition
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.Transformer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity(){
    private val CHANNEL  = "com.package/example/export_audio"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call, result ->
            if (call.method == "exportAudio") {
                // Get the file path argument from Flutter
                val inputPath = call.argument<String>("inputPath")
                if (inputPath == null) {
                    result.error("INVALID_ARGS", "Input path is null", null)
                    return@setMethodCallHandler
                }
                // Call the export function, passing the result handler
                exportAudioWithTransformer(inputPath, result)
            } else {
                result.notImplemented()
            }
        }
    }

    private fun exportAudioWithTransformer(inputPath: String, channelResult: MethodChannel.Result) {
        val inputFile = File(inputPath)
        if (!inputFile.exists()) {
            channelResult.error("FILE_NOT_FOUND", "The source audio file does not exist.", null)
            return
        }

        val outputFile = File(context.cacheDir, "exported_${System.currentTimeMillis()}.m4a")
        val outputPath = outputFile.absolutePath

        val mediaItem = MediaItem.fromUri(Uri.fromFile(inputFile))

        val transformer = Transformer.Builder(context)
            .setAudioMimeType(MimeTypes.AUDIO_AAC)
            .build()

        // This listener will be passed to the start() method later
        val listener = object : Transformer.Listener {
            override fun onCompleted(composition: Composition, exportResult: ExportResult) {
                channelResult.success(outputPath)
            }

            // 1. Correct the 'onError' signature to be an exact match
            override fun onError(composition: Composition, exportResult: ExportResult, exception: ExportException) {
                channelResult.error("EXPORT_FAILED", exception.localizedMessage, exception.stackTraceToString())
            }
        }
        transformer.addListener(listener)
        // 3. Pass the listener directly into the start() method
        transformer.start(mediaItem, outputPath)
    }
}
