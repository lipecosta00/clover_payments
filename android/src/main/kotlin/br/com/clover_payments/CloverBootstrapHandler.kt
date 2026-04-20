package br.com.clover_payments

import android.accounts.Account
import android.content.Context
import android.os.Build
import com.clover.sdk.util.CloverAccount
import com.clover.sdk.v1.merchant.MerchantConnector
import com.clover.sdk.v3.merchant.MerchantDevicesV2Connector
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class CloverBootstrapHandler(private val context: Context) {

    fun getBootstrapInfo(result: MethodChannel.Result) {
        val account: Account? = CloverAccount.getAccount(context)
        if (account == null) {
            result.error(
                "BOOTSTRAP_FAILED",
                "Clover account not found. Ensure the terminal is activated.",
                null,
            )
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            val merchantResult = HashMap<String, Any?>()
            val deviceResult = HashMap<String, Any?>()
            var merchantError: String? = null
            var deviceError: String? = null

            // Merchant info
            val merchantConnector = MerchantConnector(context, account, null)
            merchantConnector.connect()
            try {
                val merchant = merchantConnector.merchant
                merchantResult["id"] = merchant?.id
                merchantResult["name"] = merchant?.name
                merchantResult["taxId"] = extractTaxId(merchant)
                merchantResult["currency"] = merchant?.currency?.code
                merchantResult["phone"] = merchant?.phone
                merchantResult["address"] = merchant?.address?.address1
            } catch (e: Exception) {
                merchantError = e.message
            } finally {
                merchantConnector.disconnect()
            }

            // Device info
            val deviceConnector = MerchantDevicesV2Connector(context, account, null)
            deviceConnector.connect()
            try {
                val device = deviceConnector.thisDevice
                deviceResult["serial"] = device?.serial
                deviceResult["uuid"] = device?.uuid
                deviceResult["model"] = device?.model
                deviceResult["productCategory"] = device?.productCategory
                deviceResult["isFallbackSerial"] = false
            } catch (e: Exception) {
                deviceError = e.message
                // Fallback to Build serial
                @Suppress("DEPRECATION")
                val fallbackSerial = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    try { Build.getSerial() } catch (_: SecurityException) { Build.UNKNOWN }
                } else {
                    Build.SERIAL
                }
                deviceResult["serial"] = fallbackSerial
                deviceResult["isFallbackSerial"] = true
            } finally {
                deviceConnector.disconnect()
            }

            val response = hashMapOf<String, Any?>(
                "success" to (merchantError == null),
                "merchant" to merchantResult,
                "device" to deviceResult,
                "merchantError" to merchantError,
                "deviceError" to deviceError,
            )

            withContext(Dispatchers.Main) {
                result.success(response)
            }
        }
    }

    private fun extractTaxId(merchant: com.clover.sdk.v1.merchant.Merchant?): String? {
        // CNPJ field location varies by tenant — try known paths in order
        return merchant?.taxId?.takeIf { it.isNotBlank() }
            ?: runCatching {
                merchant?.jsonObject?.optString("federalTaxNumber")?.takeIf { it.isNotBlank() }
            }.getOrNull()
            ?: runCatching {
                merchant?.jsonObject?.optJSONObject("properties")
                    ?.optString("taxId")?.takeIf { it.isNotBlank() }
            }.getOrNull()
    }
}
