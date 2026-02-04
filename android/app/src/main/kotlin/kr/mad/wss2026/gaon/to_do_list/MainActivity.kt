package kr.mad.wss2026.gaon.to_do_list

import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.widget.Toast
import androidx.annotation.RequiresApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    @RequiresApi(Build.VERSION_CODES.Q)
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "kotlin"
        ).setMethodCallHandler { call, result ->
            if (call.method == "download") {
                val type = call.argument<String>("type")!!
                val bytes = call.argument<ByteArray>("bytes")!!

                if (type == "txt") {
                    val fileName = call.argument<String>("fileName")!!

                    val value = ContentValues().apply {
                        put(MediaStore.Downloads.DISPLAY_NAME, fileName)
                        put(MediaStore.Downloads.MIME_TYPE, "text/plain")
                        put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                    }

                    val uri = contentResolver.insert(
                        MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                        value
                    )

                    contentResolver.openOutputStream(uri!!).use {
                        it!!.write(bytes)
                    }

                    Toast.makeText(this, "파일이 저장되었습니다.", Toast.LENGTH_SHORT).show()
                } else {
                    val value = ContentValues().apply {
                        put(MediaStore.Images.Media.DISPLAY_NAME, "${System.currentTimeMillis()}.$type")
                        put(MediaStore.Images.Media.MIME_TYPE, "image/$type")
                        put(
                            MediaStore.Images.Media.RELATIVE_PATH,
                            Environment.DIRECTORY_PICTURES + "/ToDoList"
                        )
                    }

                    val uri = contentResolver.insert(
                        MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                        value
                    )

                    contentResolver.openOutputStream(uri!!).use {
                        it!!.write(bytes)
                    }

                    Toast.makeText(this, "Image download successful", Toast.LENGTH_SHORT).show()
                }

                result.success(null)
            }
        }
    }
}
