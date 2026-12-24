package com.licham.lich_am

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.util.TypedValue
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class LichAmLargeWidgetProvider : AppWidgetProvider() {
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
            val layoutId = if (WidgetStyleHelper.isSerif(data)) R.layout.widget_large_serif else R.layout.widget_large

            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, layoutId)
                views.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyleHelper.bgRes(bgStyle, snow))
                val prefix = if (snow) "❄️ " else ""
                views.setTextViewText(R.id.tv_solar_day, data.getString("solar_day", WidgetStyleHelper.fallbackDay()))
                views.setTextViewText(R.id.tv_month_year, prefix + (data.getString("solar_month_year", WidgetStyleHelper.fallbackMonthYear()) ?: ""))
                views.setTextViewText(R.id.tv_lunar_short, data.getString("lunar_date_short", "Lịch Âm"))
                views.setTextViewText(R.id.tv_canchi, data.getString("lunar_canchi", ""))
                views.setTextViewText(R.id.tv_event_1, data.getString("event_line_1", "Chạm để mở Lịch Âm"))
                views.setTextViewText(R.id.tv_event_2, data.getString("event_line_2", ""))
                views.setTextViewText(R.id.tv_event_3, data.getString("event_line_3", ""))

                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_month_year, textCol)
                views.setTextColor(R.id.tv_event_1, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 32f * sc)
                views.setTextViewTextSize(R.id.tv_event_1, TypedValue.COMPLEX_UNIT_SP, 13f * sc)

                val intent = Intent(context, MainActivity::class.java)
                val pendingIntent = PendingIntent.getActivity(
                    context, 2, intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        } catch (_: Exception) {}
    }
}
