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
            val dayMap = WidgetStyleHelper.getTodayMap(data)
            val bgStyle = data.getString("widget_bg_style", "glass_dark")
            val snow = WidgetStyleHelper.isSnow(data)
            val textCol = WidgetStyleHelper.textColor(data, bgStyle)
            val accentCol = WidgetStyleHelper.accentColor(data)
            val sc = WidgetStyleHelper.scale(data.getString("widget_font_scale", "medium"))
            val font = WidgetStyleHelper.fontFamily(data)
            val layoutId = WidgetStyleHelper.layoutFor("medium", font)
            val cardRes = WidgetStyleHelper.innerCardRes(bgStyle)

            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, layoutId)
                views.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyleHelper.bgRes(bgStyle, snow))
                views.setInt(R.id.card_date, "setBackgroundResource", cardRes)
                views.setInt(R.id.card_ev_1, "setBackgroundResource", cardRes)
                views.setInt(R.id.card_ev_2, "setBackgroundResource", cardRes)
                views.setInt(R.id.bar_ev_1, "setBackgroundColor", accentCol)

                if (snow) {
                    views.setViewVisibility(R.id.iv_snow_overlay, View.VISIBLE)
                    views.setImageViewBitmap(R.id.iv_snow_overlay, WidgetStyleHelper.createSnowOverlayBitmap(350f, 168f))
                } else {
                    views.setViewVisibility(R.id.iv_snow_overlay, View.GONE)
                }

                views.setTextViewText(R.id.tv_weekday_only, WidgetStyleHelper.str(dayMap, data, "weekday_name", WidgetStyleHelper.fallbackWeekday()))
                views.setTextViewText(R.id.tv_solar_day, WidgetStyleHelper.str(dayMap, data, "solar_day", WidgetStyleHelper.fallbackDay()))
                views.setTextViewText(R.id.tv_month_year, WidgetStyleHelper.str(dayMap, data, "solar_month_year", WidgetStyleHelper.fallbackMonthYear()))
                views.setTextViewText(R.id.tv_lunar_short, WidgetStyleHelper.str(dayMap, data, "lunar_canchi_short", "Lịch Âm"))
                views.setTextViewText(R.id.tv_canchi, WidgetStyleHelper.str(dayMap, data, "next_event_header", "Sự kiện tiếp theo"))
                views.setTextViewText(R.id.tv_event_1_time, WidgetStyleHelper.str(dayMap, data, "event_1_time", "Lịch trình"))
                views.setTextViewText(R.id.tv_event_1, WidgetStyleHelper.str(dayMap, data, "event_1_title", "Chạm để mở Lịch Âm"))
                views.setTextViewText(R.id.tv_event_2_time, WidgetStyleHelper.str(dayMap, data, "event_2_time", "Ghi chú"))
                views.setTextViewText(R.id.tv_event_2, WidgetStyleHelper.str(dayMap, data, "event_2_title", ""))
                views.setTextViewText(R.id.tv_events_extra, WidgetStyleHelper.str(dayMap, data, "events_extra", ""))

                views.setTextColor(R.id.tv_weekday_only, WidgetStyleHelper.withAlpha(textCol, 0xE0))
                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_month_year, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextColor(R.id.tv_canchi, textCol)
                views.setTextColor(R.id.tv_header_icons, WidgetStyleHelper.withAlpha(textCol, 0xCC))
                views.setTextColor(R.id.tv_event_1_time, accentCol)
                views.setTextColor(R.id.tv_event_1, textCol)
                views.setTextColor(R.id.tv_event_2, WidgetStyleHelper.withAlpha(textCol, 0xE0))
                views.setTextColor(R.id.tv_events_extra, WidgetStyleHelper.withAlpha(textCol, 0x99))

                views.setTextViewTextSize(R.id.tv_weekday_only, TypedValue.COMPLEX_UNIT_SP, 11f * sc)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 32f * sc)
                views.setTextViewTextSize(R.id.tv_month_year, TypedValue.COMPLEX_UNIT_SP, 11f * sc)
                views.setTextViewTextSize(R.id.tv_lunar_short, TypedValue.COMPLEX_UNIT_SP, 9.5f * sc)
                views.setTextViewTextSize(R.id.tv_canchi, TypedValue.COMPLEX_UNIT_SP, 12f * sc)
                views.setTextViewTextSize(R.id.tv_event_1_time, TypedValue.COMPLEX_UNIT_SP, 10f * sc)
                views.setTextViewTextSize(R.id.tv_event_1, TypedValue.COMPLEX_UNIT_SP, 11.5f * sc)
                views.setTextViewTextSize(R.id.tv_event_2_time, TypedValue.COMPLEX_UNIT_SP, 10f * sc)
                views.setTextViewTextSize(R.id.tv_event_2, TypedValue.COMPLEX_UNIT_SP, 11.5f * sc)
                views.setTextViewTextSize(R.id.tv_events_extra, TypedValue.COMPLEX_UNIT_SP, 10f * sc)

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
