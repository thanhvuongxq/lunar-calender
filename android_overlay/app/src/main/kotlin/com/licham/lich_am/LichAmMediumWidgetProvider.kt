package com.licham.lich_am

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Calendar
import java.util.Locale

class LichAmMediumWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_SHIFT_DAY = "com.licham.lich_am.ACTION_SHIFT_DAY"
        const val EXTRA_DELTA = "delta"
        const val PREF_SELECTED_ISO = "widget_medium_selected_iso"

        private fun parseIsoOrToday(iso: String?): Calendar {
            val cal = Calendar.getInstance()
            if (!iso.isNullOrEmpty()) {
                val parts = iso.split("-")
                if (parts.size == 3) {
                    val y = parts[0].toIntOrNull()
                    val m = parts[1].toIntOrNull()
                    val d = parts[2].toIntOrNull()
                    if (y != null && m != null && d != null) {
                        cal.set(y, m - 1, d)
                        return cal
                    }
                }
            }
            return cal
        }

        private fun formatIso(cal: Calendar): String = String.format(
            Locale.US,
            "%04d-%02d-%02d",
            cal.get(Calendar.YEAR),
            cal.get(Calendar.MONTH) + 1,
            cal.get(Calendar.DAY_OF_MONTH)
        )

        private fun shiftIntent(context: Context, delta: Int): PendingIntent {
            val intent = Intent(context, LichAmMediumWidgetProvider::class.java).apply {
                action = ACTION_SHIFT_DAY
                putExtra(EXTRA_DELTA, delta)
            }
            return PendingIntent.getBroadcast(
                context,
                200 + delta,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_SHIFT_DAY) {
            val delta = intent.getIntExtra(EXTRA_DELTA, 0)
            val data = HomeWidgetPlugin.getData(context)
            val currentIso = data.getString(PREF_SELECTED_ISO, null)
            val cal = if (delta == 0) {
                Calendar.getInstance()
            } else {
                parseIsoOrToday(currentIso).apply { add(Calendar.DAY_OF_MONTH, delta) }
            }
            data.edit().putString(PREF_SELECTED_ISO, formatIso(cal)).apply()

            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, LichAmMediumWidgetProvider::class.java))
            if (ids.isNotEmpty()) onUpdate(context, manager, ids)
        }
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        try {
            val data = HomeWidgetPlugin.getData(context)
            val selectedIso = data.getString(PREF_SELECTED_ISO, null)?.takeIf { it.isNotEmpty() }
                ?: WidgetStyleHelper.todayIso()
            val dayMap = WidgetStyleHelper.getDayMapForIso(data, selectedIso)
                .ifEmpty { WidgetStyleHelper.getTodayMap(data) }
            val activeIso = if (WidgetStyleHelper.getDayMapForIso(data, selectedIso).isNotEmpty()) {
                selectedIso
            } else {
                WidgetStyleHelper.todayIso()
            }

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
                views.setInt(R.id.btn_add_event, "setBackgroundResource", WidgetStyleHelper.pillRes(bgStyle))

                WidgetStyleHelper.applySnow(views, snow, 350f, 168f, 0.5f)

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

                views.setTextColor(R.id.btn_prev_day, WidgetStyleHelper.withAlpha(textCol, 0xB8))
                views.setTextColor(R.id.btn_next_day, WidgetStyleHelper.withAlpha(textCol, 0xB8))
                views.setTextColor(R.id.tv_weekday_only, WidgetStyleHelper.withAlpha(textCol, 0xE0))
                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_month_year, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextColor(R.id.tv_canchi, textCol)
                views.setTextColor(R.id.btn_open_calendar, WidgetStyleHelper.withAlpha(textCol, 0xCC))
                views.setTextColor(R.id.btn_add_event, textCol)
                views.setTextColor(R.id.tv_event_1_time, accentCol)
                views.setTextColor(R.id.tv_event_1, textCol)
                views.setTextColor(R.id.tv_event_2, WidgetStyleHelper.withAlpha(textCol, 0xE0))
                views.setTextColor(R.id.tv_events_extra, WidgetStyleHelper.withAlpha(textCol, 0x99))

                views.setTextViewTextSize(R.id.tv_weekday_only, TypedValue.COMPLEX_UNIT_SP, 10.5f * sc)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 32f * sc)
                views.setTextViewTextSize(R.id.tv_month_year, TypedValue.COMPLEX_UNIT_SP, 11f * sc)
                views.setTextViewTextSize(R.id.tv_lunar_short, TypedValue.COMPLEX_UNIT_SP, 9.5f * sc)
                views.setTextViewTextSize(R.id.tv_canchi, TypedValue.COMPLEX_UNIT_SP, 12f * sc)
                views.setTextViewTextSize(R.id.tv_event_1_time, TypedValue.COMPLEX_UNIT_SP, 10f * sc)
                views.setTextViewTextSize(R.id.tv_event_1, TypedValue.COMPLEX_UNIT_SP, 11.5f * sc)
                views.setTextViewTextSize(R.id.tv_event_2_time, TypedValue.COMPLEX_UNIT_SP, 10f * sc)
                views.setTextViewTextSize(R.id.tv_event_2, TypedValue.COMPLEX_UNIT_SP, 11.5f * sc)
                views.setTextViewTextSize(R.id.tv_events_extra, TypedValue.COMPLEX_UNIT_SP, 10f * sc)

                views.setOnClickPendingIntent(R.id.widget_root, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.card_date, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.btn_prev_day, shiftIntent(context, -1))
                views.setOnClickPendingIntent(R.id.btn_next_day, shiftIntent(context, 1))
                views.setOnClickPendingIntent(R.id.btn_open_calendar, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.btn_add_event, WidgetStyleHelper.launchIntent(context, "add_event", activeIso))
                views.setOnClickPendingIntent(R.id.card_ev_1, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.card_ev_2, WidgetStyleHelper.launchIntent(context, "tasks"))
                views.setOnClickPendingIntent(R.id.tv_events_extra, WidgetStyleHelper.launchIntent(context, "tasks"))
                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        } catch (_: Exception) {}
    }
}
