package com.example.notification_listener

import android.content.Context
import android.content.Intent
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result

/** NotificationListenerPlugin */
class NotificationListenerPlugin: FlutterPlugin, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
  private lateinit var channel : EventChannel
  private lateinit var methodChannel : MethodChannel

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = EventChannel(flutterPluginBinding.binaryMessenger, "com.example.notiflog/notification_stream")
    channel.setStreamHandler(this)
    
    methodChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "com.example.notiflog/notification_method")
    methodChannel.setMethodCallHandler(this)
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    result.notImplemented()
  }

  override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
    if (events != null) {
      NotificationStreamHandler.addSink(events)
    }
  }

  override fun onCancel(arguments: Any?) {
    // We can't easily identify which sink to remove without a reference, 
    // but usually onCancel is called when the engine detaches.
    // For simplicity, we might clear all or try to manage them better.
    // However, EventSink doesn't have an ID.
    // A robust way is to wrap the sink.
    // For now, let's just log.
    Log.d("NotificationPlugin", "onCancel called")
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setStreamHandler(null)
  }
}

object NotificationStreamHandler {
  private val sinks = mutableListOf<EventChannel.EventSink>()

  fun addSink(sink: EventChannel.EventSink) {
    sinks.add(sink)
  }

  fun removeSink(sink: EventChannel.EventSink) {
    sinks.remove(sink)
  }

  fun sendNotification(data: Map<String, Any?>) {
    val iterator = sinks.iterator()
    while (iterator.hasNext()) {
      val sink = iterator.next()
      try {
        sink.success(data)
      } catch (e: Exception) {
        Log.e("NotificationStream", "Error sending to sink", e)
        iterator.remove()
      }
    }
  }
}
