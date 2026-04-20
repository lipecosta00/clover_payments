package br.com.clover_payments

import android.app.Activity
import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class CloverPaymentsPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {

    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel

    private var context: Context? = null
    private var activity: Activity? = null

    private var bootstrapHandler: CloverBootstrapHandler? = null
    private var paymentHandler: CloverPaymentConnectorHandler? = null
    private var pixHandler: CloverPixHandler? = null
    private val printHandler = CloverPrintHandler()

    private var eventSink: EventChannel.EventSink? = null
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext

        methodChannel = MethodChannel(binding.binaryMessenger, "clover_payments")
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, "clover_payments/events")
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                eventSink = sink
                paymentHandler?.setSink(sink)
                printHandler.setSink(sink)
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })

        bootstrapHandler = CloverBootstrapHandler(binding.applicationContext)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "initialize" -> {
                val act = activity
                if (act == null) {
                    result.error("NO_ACTIVITY", "Activity is not available.", null)
                    return
                }
                val raid = call.argument<String>("remoteApplicationId") ?: run {
                    result.error("MISSING_PARAM", "remoteApplicationId is required.", null)
                    return
                }
                val handler = CloverPaymentConnectorHandler(act, raid)
                handler.setSink(eventSink)
                paymentHandler = handler

                val pix = CloverPixHandler(act)
                activityBinding?.addActivityResultListener(pix)
                pixHandler = pix

                handler.connect()
                result.success(null)
            }

            "dispose" -> {
                paymentHandler?.disconnect()
                paymentHandler = null
                pixHandler = null
                result.success(null)
            }

            "getBootstrapInfo" -> {
                val ctx = context
                if (ctx == null) {
                    result.error("NO_CONTEXT", "Context is not available.", null)
                    return
                }
                bootstrapHandler?.getBootstrapInfo(result)
                    ?: CloverBootstrapHandler(ctx).getBootstrapInfo(result)
            }

            "sale" -> {
                val type = call.argument<String>("type") ?: run {
                    result.error("MISSING_PARAM", "type is required.", null)
                    return
                }
                val amountCents = call.argument<Int>("amountCents") ?: run {
                    result.error("MISSING_PARAM", "amountCents is required.", null)
                    return
                }
                val externalId = call.argument<String>("externalId") ?: run {
                    result.error("MISSING_PARAM", "externalId is required.", null)
                    return
                }

                when (type) {
                    "pix" -> pixHandler?.startPixPayment(amountCents, externalId, result)
                        ?: result.error("NOT_INITIALIZED", "Call initialize() first.", null)

                    "credit", "debit" -> paymentHandler?.sale(amountCents, externalId, result)
                        ?: result.error("NOT_INITIALIZED", "Call initialize() first.", null)

                    else -> result.error("UNKNOWN_TYPE", "Unknown payment type: $type", null)
                }
            }

            "printImage" -> {
                val bytes = call.argument<ByteArray>("bytes") ?: run {
                    result.error("MISSING_PARAM", "bytes is required.", null)
                    return
                }
                paymentHandler?.printImage(bytes, result)
                    ?: result.error("NOT_INITIALIZED", "Call initialize() first.", null)
            }

            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        paymentHandler?.disconnect()
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        pixHandler?.let { binding.addActivityResultListener(it) }
    }

    override fun onDetachedFromActivity() {
        activity = null
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()
}
