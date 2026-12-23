package rs.frizeraj.location

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.LocationManager
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import androidx.core.content.ContextCompat
import androidx.core.location.LocationManagerCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry

class FrizerajLocationPlugin :
    FlutterPlugin,
    ActivityAware,
    PluginRegistry.RequestPermissionsResultListener,
    LocationHostApi {
    private lateinit var context: Context
    private var activityBinding: ActivityPluginBinding? = null
    private var request: Request? = null
    private val handler = Handler(Looper.getMainLooper())

    private class Request(val callback: (Result<NativeLocation>) -> Unit) {
        val signals = mutableListOf<CancellationSignal>()
        var waitingForPermission = false
        var remainingProviders = 0
        var timeout: Runnable? = null
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        LocationHostApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        LocationHostApi.setUp(binding.binaryMessenger, null)
        request?.let { finish(it, NativeLocation(NativeLocationStatus.UNAVAILABLE)) }
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        removeActivityBinding()
    }

    override fun onDetachedFromActivity() {
        removeActivityBinding()
        request?.let { finish(it, NativeLocation(NativeLocationStatus.UNAVAILABLE)) }
    }

    private fun removeActivityBinding() {
        activityBinding?.removeRequestPermissionsResultListener(this)
        activityBinding = null
    }

    override fun currentLocation(callback: (Result<NativeLocation>) -> Unit) {
        val activity = activityBinding?.activity
        if (activity == null || request != null) {
            callback(Result.success(NativeLocation(NativeLocationStatus.UNAVAILABLE)))
            return
        }
        val pending = Request(callback)
        request = pending
        if (hasLocationPermission()) {
            locate(pending)
            return
        }
        pending.waitingForPermission = true
        activity.requestPermissions(arrayOf(COARSE, FINE), LOCATION_REQUEST)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean {
        val pending = request ?: return false
        if (requestCode != LOCATION_REQUEST || !pending.waitingForPermission) return false
        pending.waitingForPermission = false
        if (hasLocationPermission()) {
            locate(pending)
        } else {
            finish(pending, NativeLocation(NativeLocationStatus.PERMISSION_DENIED))
        }
        return true
    }

    private fun hasPermission(permission: String) =
        ContextCompat.checkSelfPermission(context, permission) == PackageManager.PERMISSION_GRANTED

    private fun hasLocationPermission() = hasPermission(COARSE) || hasPermission(FINE)

    private fun locate(pending: Request) {
        val manager = context.getSystemService(LocationManager::class.java)
        if (manager == null || !LocationManagerCompat.isLocationEnabled(manager)) {
            finish(pending, NativeLocation(NativeLocationStatus.LOCATION_DISABLED))
            return
        }
        val providers = buildList {
            if (hasPermission(FINE)) add(LocationManager.GPS_PROVIDER)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) add(LocationManager.FUSED_PROVIDER)
            add(LocationManager.NETWORK_PROVIDER)
        }.filter { it in manager.allProviders && manager.isProviderEnabled(it) }
        if (providers.isEmpty()) {
            finish(pending, NativeLocation(NativeLocationStatus.UNAVAILABLE))
            return
        }

        pending.remainingProviders = providers.size
        pending.timeout = Runnable {
            finish(pending, NativeLocation(NativeLocationStatus.UNAVAILABLE))
        }.also { handler.postDelayed(it, LOCATION_TIMEOUT_MS) }
        val executor = ContextCompat.getMainExecutor(context)
        for (provider in providers) {
            if (request !== pending) break
            val signal = CancellationSignal()
            pending.signals.add(signal)
            try {
                LocationManagerCompat.getCurrentLocation(manager, provider, signal, executor) { fix ->
                    if (fix == null) {
                        providerUnavailable(pending)
                    } else {
                        finish(
                            pending,
                            NativeLocation(NativeLocationStatus.FOUND, fix.latitude, fix.longitude),
                        )
                    }
                }
            } catch (_: SecurityException) {
                finish(pending, NativeLocation(NativeLocationStatus.PERMISSION_DENIED))
            } catch (_: IllegalArgumentException) {
                providerUnavailable(pending)
            }
        }
    }

    private fun providerUnavailable(pending: Request) {
        if (request !== pending) return
        pending.remainingProviders--
        if (pending.remainingProviders == 0) {
            finish(pending, NativeLocation(NativeLocationStatus.UNAVAILABLE))
        }
    }

    private fun finish(pending: Request, result: NativeLocation) {
        if (request !== pending) return
        request = null
        pending.timeout?.let(handler::removeCallbacks)
        pending.signals.forEach { it.cancel() }
        pending.callback(Result.success(result))
    }

    private companion object {
        const val COARSE = Manifest.permission.ACCESS_COARSE_LOCATION
        const val FINE = Manifest.permission.ACCESS_FINE_LOCATION
        const val LOCATION_REQUEST = 2525
        const val LOCATION_TIMEOUT_MS = 8_000L
    }
}
