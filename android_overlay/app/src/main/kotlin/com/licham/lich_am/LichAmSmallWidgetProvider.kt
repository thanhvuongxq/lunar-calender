package com.licham.lich_am

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.util.TypedValue
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Calendar

internal object WidgetStyleHelper {
    fun bgRes(style: String?, snow: Boolean): Int {
        if (style == "christmas_snow" || (snow && style == "glass_dark")) {
            return R.drawable.widget_bg_christmas
        }
        return when (style) {
            "oled_black" -> R.drawable.widget_bg_oled
            "purple_night" -> R.drawable.widget_bg_purple
            "light_glass" -> R.drawable.widget_bg_light
            else -> R.drawable.widget_bg
        }
    }

    fun textColor(data: SharedPreferences, style: String?): Int {
        if (style == "light_glass") return Color.parseColor("#1A1C24")
        return try {
            val hex = data.getString("widget_text_color_hex", null)
            if (hex != null) Color.parseColor(hex) else Color.WHITE
        } catch (_: Exception) {
            Color.WHITE
        }
    }

    fun accentColor(data: SharedPreferences): Int {
        return try {
            val hex = data.getString("widget_accent_color_hex", null)
            if (hex != null) Color.parseColor(hex) else Color.parseColor("#FFE0A94E")
        } catch (_: Exception) {
            Color.parseColor("#FFE0A94E")
        }
    }

    fun scale(fontScale: String?): Float = when (fontScale) {
        "small" -> 0.88f
        "large" -> 1.14f
        else -> 1.0f
    }

    fun isSerif(data: SharedPreferences): Boolean {
        return try {
            val f = data.getString("widget_font_family", "sans")
            f == "serif" || f == "cursive"
        } catch (_: Exception) {
            false
        }
    }

    fun isSnow(data: SharedPreferences): Boolean {
        return try {
            data.getBoolean("widget_snow_enabled", true)
        } catch (_: Exception) {
            true
        }
    }

    fun fallbackDay(): String = Calendar.getInstance().get(Calendar.DAY_OF_MONTH).toString()

    fun fallbackMonthYear(): String {
        val c = Calendar.getInstance()
        return "Tháng ${c.get(Calendar.MONTH) + 1}, ${c.get(Calendar.YEAR)}"
    }
}

class LichAmSmallWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        try {
            val data = HomeWidgetPlugin.getData(context)
            val bgStyle = data.getString("widget_bg_style", "glass_dark")
            val snow = WidgetStyleHelper.isSnow(data)
            val textCol = WidgetStyleHelper.textColor(data, bgStyle)
            val accentCol = WidgetStyleHelper.accentColor(data)
            val sc = WidgetStyleHelper.scale(data.getString("widget_font_scale", "medium"))
            val layoutId = if (WidgetStyleHelper.isSerif(data)) R.layout.widget_small_serif else R.layout.widget_small

            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, layoutId)
                views.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyleHelper.bgRes(bgStyle, snow))
                val prefix = if (snow) "❄️ " else ""
                views.setTextViewText(R.id.tv_solar_day, data.getString("solar_day", WidgetStyleHelper.fallbackDay()))
                views.setTextViewText(R.id.tv_weekday, prefix + (data.getString("weekday_short", WidgetStyleHelper.fallbackMonthYear()) ?: ""))
                views.setTextViewText(R.id.tv_lunar_short, data.getString("lunar_date_short", "Lịch Âm"))
                views.setTextViewText(R.id.tv_canchi, data.getString("lunar_canchi", ""))

                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_weekday, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 34f * sc)
                views.setTextViewTextSize(R.id.tv_lunar_short, TypedValue.COMPLEX_UNIT_SP, 12f * sc)

                val intent = Intent(context, MainActivity::class.java)
                val pendingIntent = PendingIntent.getActivity(
                    context, 0, intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        } catch (_: Exception) {}
    }
}
