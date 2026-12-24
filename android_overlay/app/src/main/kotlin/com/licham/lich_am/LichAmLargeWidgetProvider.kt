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

class LichAmLargeWidgetProvider : AppWidgetProvider() {
    companion object {
        const val ACTION_SELECT_DAY = "com.licham.lich_am.ACTION_SELECT_DAY"
        const val EXTRA_ISO = "iso"
        const val PREF_SELECTED_ISO = "widget_large_selected_iso"

        private val ROW_IDS = intArrayOf(
            R.id.day_row_0, R.id.day_row_1, R.id.day_row_2,
            R.id.day_row_3, R.id.day_row_4, R.id.day_row_5
        )

        private val CELL_IDS = intArrayOf(
            R.id.day_cell_0, R.id.day_cell_1, R.id.day_cell_2, R.id.day_cell_3, R.id.day_cell_4, R.id.day_cell_5, R.id.day_cell_6,
            R.id.day_cell_7, R.id.day_cell_8, R.id.day_cell_9, R.id.day_cell_10, R.id.day_cell_11, R.id.day_cell_12, R.id.day_cell_13,
            R.id.day_cell_14, R.id.day_cell_15, R.id.day_cell_16, R.id.day_cell_17, R.id.day_cell_18, R.id.day_cell_19, R.id.day_cell_20,
            R.id.day_cell_21, R.id.day_cell_22, R.id.day_cell_23, R.id.day_cell_24, R.id.day_cell_25, R.id.day_cell_26, R.id.day_cell_27,
            R.id.day_cell_28, R.id.day_cell_29, R.id.day_cell_30, R.id.day_cell_31, R.id.day_cell_32, R.id.day_cell_33, R.id.day_cell_34,
            R.id.day_cell_35, R.id.day_cell_36, R.id.day_cell_37, R.id.day_cell_38, R.id.day_cell_39, R.id.day_cell_40, R.id.day_cell_41
        )

        private fun selectDayIntent(context: Context, iso: String, reqCode: Int): PendingIntent {
            val intent = Intent(context, LichAmLargeWidgetProvider::class.java).apply {
                action = ACTION_SELECT_DAY
                putExtra(EXTRA_ISO, iso)
            }
            return PendingIntent.getBroadcast(
                context,
                reqCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_SELECT_DAY) {
            val iso = intent.getStringExtra(EXTRA_ISO) ?: return
            HomeWidgetPlugin.getData(context).edit().putString(PREF_SELECTED_ISO, iso).apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, LichAmLargeWidgetProvider::class.java))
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
            val cal = Calendar.getInstance()
            val year = cal.get(Calendar.YEAR)
            val month = cal.get(Calendar.MONTH) + 1
            val todayDay = cal.get(Calendar.DAY_OF_MONTH)
            val monthPrefix = String.format(Locale.US, "%04d-%02d-", year, month)

            val savedIso = data.getString(PREF_SELECTED_ISO, null)
            val activeIso = if (!savedIso.isNullOrEmpty() && savedIso.startsWith(monthPrefix)) {
                savedIso
            } else {
                WidgetStyleHelper.todayIso()
            }
            val selectedDay = activeIso.split("-").getOrNull(2)?.toIntOrNull() ?: todayDay
            val dayMap = WidgetStyleHelper.getDayMapForIso(data, activeIso)
                .ifEmpty { WidgetStyleHelper.getTodayMap(data) }

            val bgStyle = data.getString("widget_bg_style", "glass_dark")
            val snow = WidgetStyleHelper.isSnow(data)
            val textCol = WidgetStyleHelper.textColor(data, bgStyle)
            val accentCol = WidgetStyleHelper.accentColor(data)
            val sc = WidgetStyleHelper.scale(data.getString("widget_font_scale", "medium"))
            val font = WidgetStyleHelper.fontFamily(data)
            val lunarMapRaw = WidgetStyleHelper.getMonthLunarMap(data)
            val layoutId = WidgetStyleHelper.layoutFor("large", font)
            val cardRes = WidgetStyleHelper.innerCardRes(bgStyle)
            val pillRes = WidgetStyleHelper.pillRes(bgStyle)

            val first = Calendar.getInstance().apply { set(year, month - 1, 1) }
            val startOffset = (first.get(Calendar.DAY_OF_WEEK) + 5) % 7
            val daysInMonth = cal.getActualMaximum(Calendar.DAY_OF_MONTH)
            val rows = (startOffset + daysInMonth + 6) / 7

            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, layoutId)
                views.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyleHelper.bgRes(bgStyle, snow))
                views.setInt(R.id.card_ev_1, "setBackgroundResource", cardRes)
                views.setInt(R.id.card_ev_2, "setBackgroundResource", cardRes)
                views.setInt(R.id.card_ev_3, "setBackgroundResource", cardRes)
                views.setInt(R.id.bar_ev_1, "setBackgroundColor", accentCol)
                views.setInt(R.id.btn_add_event, "setBackgroundResource", pillRes)
                views.setInt(R.id.btn_calendar_list, "setBackgroundResource", pillRes)

                WidgetStyleHelper.applySnow(views, snow, 350f, 252f, 0.42f)

                views.setImageViewBitmap(
                    R.id.iv_calendar_grid,
                    WidgetStyleHelper.createMiniCalendarBitmap(font, textCol, lunarMapRaw, selectedDay)
                )

                // Gắn click cho từng ô ngày trên lưới lịch tháng 4x3
                for (r in 0 until 6) {
                    views.setViewVisibility(ROW_IDS[r], if (r < rows) View.VISIBLE else View.GONE)
                }
                for (i in 0 until 42) {
                    val d = i - startOffset + 1
                    if (d in 1..daysInMonth) {
                        val iso = String.format(Locale.US, "%04d-%02d-%02d", year, month, d)
                        views.setOnClickPendingIntent(CELL_IDS[i], selectDayIntent(context, iso, 1000 + d))
                    } else {
                        views.setOnClickPendingIntent(CELL_IDS[i], WidgetStyleHelper.launchIntent(context, "today", activeIso))
                    }
                }

                views.setTextViewText(R.id.tv_month_year, WidgetStyleHelper.str(dayMap, data, "solar_month_year", WidgetStyleHelper.fallbackMonthYear()))
                views.setTextViewText(R.id.tv_lunar_short, WidgetStyleHelper.str(dayMap, data, "today_short_header", "Hôm nay"))
                views.setTextViewText(R.id.tv_event_1_time, WidgetStyleHelper.str(dayMap, data, "event_1_time", "Lịch trình"))
                views.setTextViewText(R.id.tv_event_1, WidgetStyleHelper.str(dayMap, data, "event_1_title", "Chạm để mở Lịch Âm"))
                views.setTextViewText(R.id.tv_event_2_time, WidgetStyleHelper.str(dayMap, data, "event_2_time", "Ghi chú"))
                views.setTextViewText(R.id.tv_event_2, WidgetStyleHelper.str(dayMap, data, "event_2_title", ""))
                views.setTextViewText(R.id.tv_event_3_time, WidgetStyleHelper.str(dayMap, data, "event_3_time", "Công việc"))
                views.setTextViewText(R.id.tv_event_3, WidgetStyleHelper.str(dayMap, data, "event_3_title", ""))

                views.setTextColor(R.id.tv_month_year, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextColor(R.id.tv_event_1_time, accentCol)
                views.setTextColor(R.id.tv_event_1, textCol)
                views.setTextColor(R.id.tv_event_2, WidgetStyleHelper.withAlpha(textCol, 0xE0))
                views.setTextColor(R.id.tv_event_3, WidgetStyleHelper.withAlpha(textCol, 0xC0))
                views.setTextColor(R.id.btn_add_event, textCol)
                views.setTextColor(R.id.btn_open_calendar, WidgetStyleHelper.withAlpha(textCol, 0xE0))
                views.setTextColor(R.id.btn_open_tasks, WidgetStyleHelper.withAlpha(textCol, 0xE0))

                views.setTextViewTextSize(R.id.tv_month_year, TypedValue.COMPLEX_UNIT_SP, 12.5f * sc)
                views.setTextViewTextSize(R.id.tv_lunar_short, TypedValue.COMPLEX_UNIT_SP, 11f * sc)
                views.setTextViewTextSize(R.id.tv_event_1_time, TypedValue.COMPLEX_UNIT_SP, 9.5f * sc)
                views.setTextViewTextSize(R.id.tv_event_1, TypedValue.COMPLEX_UNIT_SP, 11f * sc)
                views.setTextViewTextSize(R.id.tv_event_2_time, TypedValue.COMPLEX_UNIT_SP, 9.5f * sc)
                views.setTextViewTextSize(R.id.tv_event_2, TypedValue.COMPLEX_UNIT_SP, 11f * sc)
                views.setTextViewTextSize(R.id.tv_event_3_time, TypedValue.COMPLEX_UNIT_SP, 9.5f * sc)
                views.setTextViewTextSize(R.id.tv_event_3, TypedValue.COMPLEX_UNIT_SP, 11f * sc)

                views.setOnClickPendingIntent(R.id.widget_root, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.tv_month_year, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.card_ev_1, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.card_ev_2, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.card_ev_3, WidgetStyleHelper.launchIntent(context, "tasks"))
                views.setOnClickPendingIntent(R.id.btn_add_event, WidgetStyleHelper.launchIntent(context, "add_event", activeIso))
                views.setOnClickPendingIntent(R.id.btn_open_calendar, WidgetStyleHelper.launchIntent(context, "today", activeIso))
                views.setOnClickPendingIntent(R.id.btn_open_tasks, WidgetStyleHelper.launchIntent(context, "tasks"))
                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        } catch (_: Exception) {}
    }
}
