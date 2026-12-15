package com.zerotier.one.flutter.system

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build

internal object ConnectionNotifications {
    private const val ASKED = "asked_notifications"

    fun shouldAsk(context: Context): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED &&
            !context.getSharedPreferences("permissions", Context.MODE_PRIVATE).getBoolean(ASKED, false)

    fun markAsked(context: Context) {
        context.getSharedPreferences("permissions", Context.MODE_PRIVATE).edit()
            .putBoolean(ASKED, true).apply()
    }
}
