package com.aeldata.ulektz

import android.util.Log
import android.view.WindowManager
import androidx.annotation.NonNull
//import com.aeldata.ulektz.flutterPdfView.PDFViewFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import java.io.File

class MainActivity: FlutterActivity() {

    private val channel = "openBooks"
    var result: MethodChannel.Result? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {

//        flutterEngine
//                .platformViewsController
//                .registry
//                .registerViewFactory("ulektz/pdfview", PDFViewFactory(flutterEngine.dartExecutor.binaryMessenger))

        GeneratedPluginRegistrant.registerWith(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel).setMethodCallHandler { call, result ->
            this.result = result
            when (call.method)
            {
                "preventScreenshot" -> {
                    if(call.argument<Boolean>("canTakeScreenshot")!!){
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }else{
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                }
                "decryptPdf" -> {
                    result.success( if( call.argument<String>("encryptionType").equals("1") )
                    {
                        DecryptPdf.run(call.argument<String>("key"),
                                call.argument<String>("sourcePath"),
                                call.argument<String>("targetPath"))
                    }
                    else
                    {
                        AES_Cipher.decryptPDF(call.argument<String>("key"),
                                call.argument<String>("sourcePath"),
                                call.argument<String>("targetPath"))
                    })

                }
                "writeBytes" -> {
                    val data = call.argument<String>("data")
                    val targetPath = call.argument<String>("targetPath")!!
                    val outputPdf = File(targetPath)
                    if (!outputPdf.exists()) {
                        outputPdf.createNewFile()
                    }
                    outputPdf.writeBytes(DecryptPdf.changeHexDecimal(data))
                    result.success(true)
                }
                "decryptFile" -> {
                    result.success( if( call.argument<String>("encryptionType").equals("1") )
                    {
                        Log.e("DecryptionProcess", "DecryptionProcess() :: " + call.argument<String>("encryptionType"));

                        DecryptFile.run(call.argument<String>("key"),
                                call.argument<String>("sourcePath"))
                    }
                    else
                    {
                        Log.e("DecryptionProcess", "DecryptionProcess() :: " + call.argument<String>("encryptionType"));

                        AES_Cipher.decryptEPUB(call.argument<String>("key"),
                                call.argument<String>("sourcePath"))
                    })
                }
            }
        }

    }

}
