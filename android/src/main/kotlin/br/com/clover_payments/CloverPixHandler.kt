package br.com.clover_payments

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

class CloverPixHandler(private val activity: Activity) : PluginRegistry.ActivityResultListener {

    private var pendingResult: MethodChannel.Result? = null

    companion object {
        const val PIX_REQUEST_CODE = 9001
        const val ACTION_CLOVER_SITEF = "CloverSiTef_TransacaoAC"
        const val TRANSACTION_CODE_PIX = 122
    }

    fun startPixPayment(amountCents: Int, externalId: String, result: MethodChannel.Result) {
        pendingResult = result
        val intent = Intent(ACTION_CLOVER_SITEF).apply {
            putExtra("codigoTransacao", TRANSACTION_CODE_PIX)
            putExtra("valor", amountCents)
            putExtra("externalId", externalId)
        }
        try {
            activity.startActivityForResult(intent, PIX_REQUEST_CODE)
        } catch (e: ActivityNotFoundException) {
            pendingResult = null
            result.error(
                "PIX_INTENT_NOT_FOUND",
                "SiTef Sales App not installed on this device. Install it from the Clover App Market.",
                null,
            )
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PIX_REQUEST_CODE) return false

        val result = pendingResult ?: return true
        pendingResult = null

        val success = resultCode == Activity.RESULT_OK
        result.success(
            mapOf(
                "success" to success,
                "reason" to if (success) "APPROVED" else "CANCELLED",
                "message" to (data?.getStringExtra("mensagem") ?: ""),
                "paymentId" to data?.getStringExtra("nsuHost"),
                "externalPaymentId" to data?.getStringExtra("externalId"),
                "amountCents" to data?.getIntExtra("valor", 0),
                "tipAmountCents" to null,
                "cardTransaction" to null,
            ),
        )
        return true
    }
}
