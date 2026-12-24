package com.licham.lich_am

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class LichAmLargeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val data = HomeWidgetPlugin.getData(context)
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_large)
            views.setTextViewText(R.id.tv_solar_day, data.getString("solar_day", "--"))
            views.setTextViewText(R.id.tv_month_year, data.getString("solar_month_year", "Lịch Âm"))
            views.setTextViewText(R.id.tv_lunar_short, data.getString("lunar_date_short", ""))
            views.setTextViewText(R.id.tv_canchi, data.getString("lunar_canchi", ""))
            views.setTextViewText(R.id.tv_event_1, data.getString("event_line_1", "Chạm để mở Lịch Âm"))
            views.setTextViewText(R.id.tv_event_2, data.getString("event_line_2", ""))
            views.setTextViewText(R.id.tv_event_3, data.getString("event_line_3", ""))

            val intent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(
                context, 2, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
