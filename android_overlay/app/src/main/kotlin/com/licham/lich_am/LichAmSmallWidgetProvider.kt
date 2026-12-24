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

internal object WidgetStyleHelper {
    fun bgRes(style: String?): Int = when (style) {
        "oled_black" -> R.drawable.widget_bg_oled
        "purple_night" -> R.drawable.widget_bg_purple
        "light_glass" -> R.drawable.widget_bg_light
        else -> R.drawable.widget_bg
    }

    fun textColor(data: SharedPreferences, style: String?): Int {
        if (style == "light_glass") return Color.parseColor("#1A1C24")
        return data.getInt("widget_text_color", Color.WHITE)
    }

    fun accentColor(data: SharedPreferences): Int =
        data.getInt("widget_accent_color", Color.parseColor("#FFE0A94E"))

    fun scale(fontScale: String?): Float = when (fontScale) {
        "small" -> 0.88f
        "large" -> 1.14f
        else -> 1.0f
    }
}

class LichAmSmallWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val data = HomeWidgetPlugin.getData(context)
        val bgStyle = data.getString("widget_bg_style", "glass_dark")
        val textCol = WidgetStyleHelper.textColor(data, bgStyle)
        val accentCol = WidgetStyleHelper.accentColor(data)
        val sc = WidgetStyleHelper.scale(data.getString("widget_font_scale", "medium"))

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_small)
            views.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyleHelper.bgRes(bgStyle))
            views.setTextViewText(R.id.tv_solar_day, data.getString("solar_day", "--"))
            views.setTextViewText(R.id.tv_weekday, data.getString("weekday_short", "Hôm nay"))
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
    }
}
