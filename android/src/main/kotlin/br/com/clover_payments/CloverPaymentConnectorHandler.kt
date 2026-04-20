package br.com.clover_payments

import android.app.Activity
import android.graphics.BitmapFactory
import com.clover.connector.sdk.v3.IPaymentConnectorListener
import com.clover.connector.sdk.v3.PaymentConnector
import com.clover.remote.client.CloverDeviceErrorEvent
import com.clover.remote.client.MerchantInfo
import com.clover.remote.client.WebSocketCloverTransport
import com.clover.remote.client.messages.*
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class CloverPaymentConnectorHandler(
    private val activity: Activity,
    private val remoteApplicationId: String,
) : IPaymentConnectorListener {

    private var connector: PaymentConnector? = null
    private var sink: EventChannel.EventSink? = null
    private var pendingSaleResult: MethodChannel.Result? = null

    fun setSink(sink: EventChannel.EventSink?) {
        this.sink = sink
    }

    fun connect() {
        val config = WebSocketCloverTransport.Configuration(
            activity,
            remoteApplicationId,
            /* appName */ activity.applicationInfo.loadLabel(activity.packageManager).toString(),
            /* appId */ activity.packageName,
            /* appVersion */ "1",
        )
        connector = PaymentConnector(activity, config, this)
        connector!!.initializeConnection()
    }

    fun disconnect() {
        connector?.dispose()
        connector = null
    }

    fun sale(amountCents: Int, externalId: String, result: MethodChannel.Result) {
        val conn = connector
        if (conn == null) {
            result.error(
                "DEVICE_NOT_CONNECTED",
                "PaymentConnector not initialized or device not ready.",
                null,
            )
            return
        }
        pendingSaleResult = result
        val request = SaleRequest(amountCents.toLong(), externalId).apply {
            cardEntryMethods = CardEntryMethods.DEFAULT
            disablePrinting = false
            disableReceiptSelection = false
        }
        conn.sale(request)
    }

    fun printImage(imageBytes: ByteArray, result: MethodChannel.Result) {
        val conn = connector ?: run {
            result.error("NOT_INITIALIZED", "Call initialize() first.", null)
            return
        }
        val bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size) ?: run {
            result.error("INVALID_IMAGE", "Could not decode image bytes.", null)
            return
        }
        conn.printImageObject(bitmap)
        result.success(null)
    }

    // --- Device lifecycle ---

    override fun onDeviceConnected() {
        sink?.success(mapOf("channel" to "device", "type" to "connected"))
    }

    override fun onDeviceDisconnected() {
        sink?.success(mapOf("channel" to "device", "type" to "disconnected"))
        pendingSaleResult?.error("DEVICE_NOT_CONNECTED", "Device disconnected during transaction.", null)
        pendingSaleResult = null
    }

    override fun onDeviceReady(merchantInfo: MerchantInfo?) {
        sink?.success(mapOf("channel" to "device", "type" to "ready"))
    }

    override fun onDeviceError(deviceErrorEvent: CloverDeviceErrorEvent?) {
        sink?.success(
            mapOf(
                "channel" to "device",
                "type" to "error",
                "message" to deviceErrorEvent?.message,
            ),
        )
    }

    // --- Sale response ---

    override fun onSaleResponse(response: SaleResponse?) {
        val result = pendingSaleResult ?: return
        pendingSaleResult = null
        if (response == null) {
            result.error("PAYMENT_FAILED", "No response from device.", null)
            return
        }
        result.success(buildSaleResultMap(response))
    }

    private fun buildSaleResultMap(response: SaleResponse): Map<String, Any?> {
        val payment = response.payment
        val card = payment?.cardTransaction
        return mapOf(
            "success" to response.success,
            "reason" to response.reason?.name,
            "message" to response.message,
            "paymentId" to payment?.id,
            "externalPaymentId" to payment?.externalPaymentId,
            "amountCents" to payment?.amount?.toInt(),
            "tipAmountCents" to payment?.tipAmount?.toInt(),
            "cardTransaction" to card?.let {
                mapOf(
                    "cardType" to it.cardType?.name,
                    "last4" to it.last4,
                    "entryType" to it.entryType?.name,
                    "authCode" to it.authCode,
                )
            },
        )
    }

    // --- Unused IPaymentConnectorListener stubs ---

    override fun onAuthResponse(response: AuthResponse?) {}
    override fun onPreAuthResponse(response: PreAuthResponse?) {}
    override fun onTipAdjustAuthResponse(response: TipAdjustAuthResponse?) {}
    override fun onCapturePreAuthResponse(response: CapturePreAuthResponse?) {}
    override fun onVerifySignatureRequest(request: VerifySignatureRequest?) {}
    override fun onConfirmPaymentRequest(request: ConfirmPaymentRequest?) {}
    override fun onCloseoutResponse(response: CloseoutResponse?) {}
    override fun onVoidPaymentResponse(response: VoidPaymentResponse?) {}
    override fun onRefundPaymentResponse(response: RefundPaymentResponse?) {}
    override fun onManualRefundResponse(response: ManualRefundResponse?) {}
    override fun onRetrievePendingPaymentsResponse(response: RetrievePendingPaymentsResponse?) {}
    override fun onReadCardDataResponse(response: ReadCardDataResponse?) {}
    override fun onTipAdded(message: TipAddedMessage?) {}
    override fun onVaultCardResponse(response: VaultCardResponse?) {}
    override fun onRetrieveDeviceStatusResponse(response: RetrieveDeviceStatusResponse?) {}
    override fun onResetDeviceResponse(response: ResetDeviceResponse?) {}
    override fun onRetrievePaymentResponse(response: RetrievePaymentResponse?) {}
    override fun onDisplayReceiptOptionsResponse(response: DisplayReceiptOptionsResponse?) {}
    override fun onCustomActivityResponse(response: CustomActivityResponse?) {}
    override fun onMessageFromActivity(message: MessageFromActivity?) {}
    override fun onInvalidStateTransitionResponse(response: InvalidStateTransitionResponse?) {}
    override fun onPrintPaymentReceipt(message: PrintPaymentReceiptMessage?) {}
    override fun onPrintPaymentDeclineReceipt(message: PrintPaymentDeclineReceiptMessage?) {}
    override fun onPrintPaymentMerchantCopyReceipt(message: PrintPaymentMerchantCopyReceiptMessage?) {}
    override fun onPrintRefundPaymentReceipt(message: PrintRefundPaymentReceiptMessage?) {}
    override fun onPrintManualRefundReceipt(message: PrintManualRefundReceiptMessage?) {}
    override fun onPrintManualRefundDeclineReceipt(message: PrintManualRefundDeclineReceiptMessage?) {}
}
