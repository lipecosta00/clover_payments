package br.com.clover_payments

import com.clover.connector.sdk.v3.IPaymentConnectorListener
import com.clover.connector.sdk.v3.PaymentConnector
import com.clover.remote.client.messages.*
import io.flutter.plugin.common.EventChannel

/**
 * Listens to PaymentConnector print callbacks and forwards them as events on the EventChannel.
 * All non-print IPaymentConnectorListener methods are no-ops; the main payment callbacks
 * are handled by [CloverPaymentConnectorHandler].
 */
class CloverPrintHandler : IPaymentConnectorListener {

    private var sink: EventChannel.EventSink? = null

    fun setSink(sink: EventChannel.EventSink?) {
        this.sink = sink
    }

    override fun onPrintPaymentReceipt(message: PrintPaymentReceiptMessage?) {
        sink?.success(
            mapOf(
                "channel" to "print",
                "type" to "paymentReceiptPrint",
                "receiptText" to null,
                "payment" to buildPaymentMap(message?.payment),
            ),
        )
    }

    override fun onPrintPaymentMerchantCopyReceipt(message: PrintPaymentMerchantCopyReceiptMessage?) {
        sink?.success(
            mapOf(
                "channel" to "print",
                "type" to "merchantReceiptPrint",
                "receiptText" to null,
                "payment" to buildPaymentMap(message?.payment),
            ),
        )
    }

    override fun onPrintRefundPaymentReceipt(message: PrintRefundPaymentReceiptMessage?) {
        sink?.success(
            mapOf(
                "channel" to "print",
                "type" to "receiptPrint",
                "receiptText" to null,
                "payment" to null,
            ),
        )
    }

    override fun onPrintPaymentDeclineReceipt(message: PrintPaymentDeclineReceiptMessage?) {}
    override fun onPrintManualRefundReceipt(message: PrintManualRefundReceiptMessage?) {}
    override fun onPrintManualRefundDeclineReceipt(message: PrintManualRefundDeclineReceiptMessage?) {}

    // All other IPaymentConnectorListener callbacks are handled by CloverPaymentConnectorHandler
    override fun onSaleResponse(response: com.clover.remote.client.messages.SaleResponse?) {}
    override fun onAuthResponse(response: com.clover.remote.client.messages.AuthResponse?) {}
    override fun onPreAuthResponse(response: com.clover.remote.client.messages.PreAuthResponse?) {}
    override fun onTipAdjustAuthResponse(response: com.clover.remote.client.messages.TipAdjustAuthResponse?) {}
    override fun onCapturePreAuthResponse(response: com.clover.remote.client.messages.CapturePreAuthResponse?) {}
    override fun onVerifySignatureRequest(request: com.clover.remote.client.messages.VerifySignatureRequest?) {}
    override fun onConfirmPaymentRequest(request: com.clover.remote.client.messages.ConfirmPaymentRequest?) {}
    override fun onCloseoutResponse(response: com.clover.remote.client.messages.CloseoutResponse?) {}
    override fun onVoidPaymentResponse(response: com.clover.remote.client.messages.VoidPaymentResponse?) {}
    override fun onRefundPaymentResponse(response: com.clover.remote.client.messages.RefundPaymentResponse?) {}
    override fun onManualRefundResponse(response: com.clover.remote.client.messages.ManualRefundResponse?) {}
    override fun onRetrievePendingPaymentsResponse(response: com.clover.remote.client.messages.RetrievePendingPaymentsResponse?) {}
    override fun onReadCardDataResponse(response: com.clover.remote.client.messages.ReadCardDataResponse?) {}
    override fun onDeviceConnected() {}
    override fun onDeviceDisconnected() {}
    override fun onDeviceReady(merchantInfo: com.clover.remote.client.MerchantInfo?) {}
    override fun onDeviceError(deviceErrorEvent: com.clover.remote.client.CloverDeviceErrorEvent?) {}
    override fun onTipAdded(message: com.clover.remote.client.messages.TipAddedMessage?) {}
    override fun onVaultCardResponse(response: com.clover.remote.client.messages.VaultCardResponse?) {}
    override fun onRetrieveDeviceStatusResponse(response: com.clover.remote.client.messages.RetrieveDeviceStatusResponse?) {}
    override fun onResetDeviceResponse(response: com.clover.remote.client.messages.ResetDeviceResponse?) {}
    override fun onRetrievePaymentResponse(response: com.clover.remote.client.messages.RetrievePaymentResponse?) {}
    override fun onDisplayReceiptOptionsResponse(response: com.clover.remote.client.messages.DisplayReceiptOptionsResponse?) {}
    override fun onCustomActivityResponse(response: com.clover.remote.client.messages.CustomActivityResponse?) {}
    override fun onMessageFromActivity(message: com.clover.remote.client.messages.MessageFromActivity?) {}
    override fun onInvalidStateTransitionResponse(response: com.clover.remote.client.messages.InvalidStateTransitionResponse?) {}

    private fun buildPaymentMap(payment: com.clover.sdk.v3.payments.Payment?): Map<String, Any?>? {
        return payment?.let {
            mapOf(
                "paymentId" to it.id,
                "amountCents" to it.amount?.toInt(),
            )
        }
    }
}
