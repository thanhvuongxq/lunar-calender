package com.licham.lich_am

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class LichAmMediumWidgetProvider : AppWidgetProvider() {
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
            val layoutId = if (WidgetStyleHelper.isSerif(data)) R.layout.widget_medium_serif else R.layout.widget_medium

            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, layoutId)
                views.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyleHelper.bgRes(bgStyle, snow))
                if (snow) {
                    views.setViewVisibility(R.id.iv_snow_overlay, View.VISIBLE)
                    views.setImageViewBitmap(R.id.iv_snow_overlay, WidgetStyleHelper.createSnowOverlayBitmap(520, 260))
                } else {
                    views.setViewVisibility(R.id.iv_snow_overlay, View.GONE)
                }

                views.setTextViewText(R.id.tv_weekday_only, data.getString("weekday_name", WidgetStyleHelper.fallbackWeekday()))
                views.setTextViewText(R.id.tv_solar_day, data.getString("solar_day", WidgetStyleHelper.fallbackDay()))
                views.setTextViewText(R.id.tv_month_year, data.getString("solar_month_year", WidgetStyleHelper.fallbackMonthYear()))
                views.setTextViewText(R.id.tv_lunar_short, data.getString("lunar_canchi_short", "Lịch Âm"))
                views.setTextViewText(R.id.tv_canchi, "Sự kiện tiếp theo")
                views.setTextViewText(R.id.tv_event_1_time, data.getString("event_1_time", "09:00"))
                views.setTextViewText(R.id.tv_event_1, data.getString("event_1_title", "Chạm để mở Lịch Âm"))
                views.setTextViewText(R.id.tv_event_2_time, data.getString("event_2_time", "14:00"))
                views.setTextViewText(R.id.tv_event_2, data.getString("event_2_title", ""))
                views.setTextViewText(R.id.tv_events_extra, data.getString("events_extra", ""))

                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_weekday_only, textCol)
                views.setTextColor(R.id.tv_month_year, textCol)
                views.setTextColor(R.id.tv_event_1, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 32f * sc)
                views.setTextViewTextSize(R.id.tv_event_1, TypedValue.COMPLEX_UNIT_SP, 11.5f * sc)

                val intent = Intent(context, MainActivity::class.java)
                val pendingIntent = PendingIntent.getActivity(
                    context, 1, intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        } catch (_: Exception) {}
    }
}
