package com.SrankBazaar.BusinessListing

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowInsetsController
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import org.json.JSONObject

class MainActivity : FlutterActivity() {

    companion object {
        private const val RZP_REQUEST_CODE = 62442
        private const val RZP_PAYMENT_SUCCESS = 1
        private const val FLUTTER_PREFS_NAME = "FlutterSharedPreferences"
        private const val KEY_RZP_NATIVE_REPLY = "flutter.rzp_native_pending_reply"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Edge-to-edge UI
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            WindowCompat.setDecorFitsSystemWindows(window, false)
            val controller = window.insetsController
            controller?.let {
                // Light status bar (dark icons)
                it.setSystemBarsAppearance(
                    WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS,
                    WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS
                )
                // Light navigation bar (dark icons)
                it.setSystemBarsAppearance(
                    WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS,
                    WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS
                )
            }
        } else {
            // For older devices
            window.setFlags(
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS
            )
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == RZP_REQUEST_CODE) {
            persistRazorpayActivityResult(resultCode, data)
        }
    }

    /**
     * Persists Razorpay CheckoutActivity's ActivityResult synchronously so a
     * recreated process after Google Pay return never loses payment credentials
     * even if Flutter's Splash/UI hasn't attached listeners yet or gets killed.
     */
    private fun persistRazorpayActivityResult(resultCode: Int, data: Intent?) {
        try {
            val rawResult = data?.extras?.getString("RESULT")?.trim().orEmpty()
            val payload = JSONObject().apply {
                put("resultCode", resultCode)
                put("isSuccess", resultCode == RZP_PAYMENT_SUCCESS)
                put("timestampMs", System.currentTimeMillis())
                put("rawResult", rawResult)
            }
            if (rawResult.startsWith("{")) {
                val parsed = JSONObject(rawResult)
                if (resultCode == RZP_PAYMENT_SUCCESS) {
                    payload.put("razorpay_payment_id", parsed.optString("razorpay_payment_id"))
                    payload.put("razorpay_order_id", parsed.optString("razorpay_order_id"))
                    payload.put("razorpay_signature", parsed.optString("razorpay_signature"))
                } else {
                    val err = parsed.optJSONObject("error")
                    if (err != null) {
                        payload.put("errorDescription", err.optString("description"))
                        payload.put("errorReason", err.optString("reason"))
                        payload.put("errorStep", err.optString("step"))
                        val meta = err.optJSONObject("metadata")
                        if (meta != null) {
                            payload.put("razorpay_payment_id", meta.optString("payment_id"))
                            payload.put("razorpay_order_id", meta.optString("order_id"))
                        }
                    }
                }
            }
            getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_RZP_NATIVE_REPLY, payload.toString())
                .commit()
        } catch (_: Exception) {
        }
    }
}
