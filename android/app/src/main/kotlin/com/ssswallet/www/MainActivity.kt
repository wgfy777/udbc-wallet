package com.tokenbuff.wallet

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import io.flutter.plugins.GeneratedPluginRegistrant
import io.flutter.embedding.engine.FlutterEngine
import android.os.Bundle
import android.view.WindowManager
import android.util.Log

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationChannelGroup
import android.app.NotificationManager
import android.content.Context
import android.os.Build
import android.net.Uri
import android.media.AudioManager

class MainActivity: FlutterFragmentActivity() {

    var imageResult : MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine)
        initChannel()
        MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), "image_flutter").setMethodCallHandler { call, result ->
            imageResult = result
            if (call.method == "createAvatar") {
                var params = call.arguments as Map<String, String>
                var intent = Intent()
//                var data = Blockies.createStringData(params?.get("address"))
//                imageResult?.success(data)

            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
//        ///禁止截屏
//        getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);
//        ///设置进入后台后，多任务列表为空白页
//        getWindow().setFlags(WindowManager.LayoutParams.FLAG_SECURE,WindowManager.LayoutParams.FLAG_SECURE);
    }

    private fun initChannel() {
        Log.d("TAG", "initChannel:call_channel1")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Log.d("TAG", "initChannel:call_channel2")
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager?
            if (nm != null) {
                Log.d("TAG", "initChannel:call_channel3")
                val notificationChannelGroup = NotificationChannelGroup("call_group", "通话通知组")
                nm.createNotificationChannelGroup(notificationChannelGroup)
                val notificationChannel = NotificationChannel("call_channel", "通话通知", NotificationManager.IMPORTANCE_HIGH)
                notificationChannel.group = "call_group"
                notificationChannel.enableLights(true)
                notificationChannel.enableVibration(true)
                notificationChannel.setSound( Uri.parse("android.resource://" + this.packageName + "/raw/call"),Notification.AUDIO_ATTRIBUTES_DEFAULT)
                nm.createNotificationChannel(notificationChannel)
                Log.d("TAG", "initChannel:call_channel4")
            }
        }
    }



}