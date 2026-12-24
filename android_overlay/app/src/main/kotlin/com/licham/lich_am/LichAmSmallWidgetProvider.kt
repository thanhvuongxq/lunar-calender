package com.licham.lich_am

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF
import android.graphics.Typeface
import android.util.TypedValue
import android.view.View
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

    fun fallbackWeekday(): String {
        val days = arrayOf("Chủ Nhật", "Thứ Hai", "Thứ Ba", "Thứ Tư", "Thứ Năm", "Thứ Sáu", "Thứ Bảy")
        return days[Calendar.getInstance().get(Calendar.DAY_OF_WEEK) - 1]
    }

    fun fallbackMonthYear(): String {
        val c = Calendar.getInstance()
        return "Tháng ${c.get(Calendar.MONTH) + 1}, ${c.get(Calendar.YEAR)}"
    }

    fun createSnowOverlayBitmap(width: Int, height: Int): Bitmap {
        val bmp = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        val snowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(215, 240, 248, 255)
            style = Paint.Style.FILL
        }
        val glowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(95, 255, 230, 160)
            style = Paint.Style.FILL
        }

        val topLeft = Path().apply {
            moveTo(0f, 34f)
            quadTo(0f, 0f, 36f, 0f)
            lineTo(width * 0.34f, 0f)
            cubicTo(width * 0.28f, 15f, 32f, 11f, 10f, 32f)
            close()
        }
        canvas.drawPath(topLeft, snowPaint)

        val topRight = Path().apply {
            moveTo(width * 0.68f, 0f)
            lineTo(width - 34f, 0f)
            quadTo(width.toFloat(), 0f, width.toFloat(), 34f)
            cubicTo(width - 14f, 20f, width * 0.78f, 16f, width * 0.68f, 0f)
            close()
        }
        canvas.drawPath(topRight, snowPaint)

        val bottomRight = Path().apply {
            moveTo(width * 0.65f, height.toFloat())
            lineTo(width - 30f, height.toFloat())
            quadTo(width.toFloat(), height.toFloat(), width.toFloat(), height - 30f)
            cubicTo(width - 16f, height - 13f, width * 0.76f, height - 13f, width * 0.65f, height.toFloat())
            close()
        }
        canvas.drawPath(bottomRight, snowPaint)

        val flakes = arrayOf(
            floatArrayOf(0.12f, 0.22f, 3.5f),
            floatArrayOf(0.86f, 0.16f, 4.2f),
            floatArrayOf(0.24f, 0.74f, 3.0f),
            floatArrayOf(0.76f, 0.68f, 3.6f),
            floatArrayOf(0.52f, 0.12f, 2.8f),
            floatArrayOf(0.92f, 0.48f, 2.6f),
            floatArrayOf(0.08f, 0.56f, 2.5f)
        )
        for (f in flakes) {
            val cx = width * f[0]
            val cy = height * f[1]
            val r = f[2]
            canvas.drawCircle(cx, cy, r * 2.2f, glowPaint)
            canvas.drawCircle(cx, cy, r, snowPaint)
        }
        return bmp
    }

    fun createMiniCalendarBitmap(isSerif: Boolean, textCol: Int, lunarMapRaw: String): Bitmap {
        val w = 390
        val h = 340
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)

        val cal = Calendar.getInstance()
        val today = cal.get(Calendar.DAY_OF_MONTH)
        val month = cal.get(Calendar.MONTH)
        val year = cal.get(Calendar.YEAR)

        val first = Calendar.getInstance().apply { set(year, month, 1) }
        val dow = first.get(Calendar.DAY_OF_WEEK)
        val startOffset = (dow + 5) % 7
        val daysInMonth = cal.getActualMaximum(Calendar.DAY_OF_MONTH)
        val rows = (startOffset + daysInMonth + 6) / 7

        val lunarEntries = if (lunarMapRaw.isNotEmpty()) lunarMapRaw.split(",") else emptyList()

        val tf = if (isSerif) Typeface.SERIF else Typeface.SANS_SERIF
        val headerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(180, Color.red(textCol), Color.green(textCol), Color.blue(textCol))
            textSize = 20f
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(tf, Typeface.BOLD)
        }
        val dayPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = textCol
            textSize = 21f
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(tf, Typeface.BOLD)
        }
        val lunarPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(165, Color.red(textCol), Color.green(textCol), Color.blue(textCol))
            textSize = 13.5f
            textAlign = Paint.Align.CENTER
            typeface = tf
        }
        val goldLunarPaint = Paint(lunarPaint).apply {
            color = Color.parseColor("#FFE0A94E")
        }
        val sunPaint = Paint(dayPaint).apply {
            color = Color.parseColor("#FFEF7A7A")
        }
        val todayBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FF7C5CFC")
            style = Paint.Style.FILL
        }
        val goldBorderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#CCE0A94E")
            style = Paint.Style.STROKE
            strokeWidth = 2f
        }

        val colW = w / 7f
        val headers = arrayOf("T2", "T3", "T4", "T5", "T6", "T7", "CN")
        for (i in 0 until 7) {
            canvas.drawText(headers[i], colW * i + colW / 2f, 22f, headerPaint)
        }

        val startY = 34f
        val rowH = (h - startY) / rows.toFloat()
        for (d in 1..daysInMonth) {
            val idx = startOffset + d - 1
            val r = idx / 7
            val c = idx % 7
            val cx = colW * c + colW / 2f
            val cy = startY + rowH * r + rowH / 2f

            var lunarLabel = ""
            var isSpecial = false
            if (d - 1 < lunarEntries.size) {
                val parts = lunarEntries[d - 1].split(":")
                if (parts.isNotEmpty()) lunarLabel = parts[0]
                if (parts.size > 1) isSpecial = parts[1] == "1"
            }

            val box = RectF(cx - 22f, cy - 22f, cx + 22f, cy + 22f)
            if (d == today) {
                canvas.drawRoundRect(box, 10f, 10f, todayBgPaint)
            } else if (isSpecial) {
                canvas.drawRoundRect(box, 10f, 10f, goldBorderPaint)
            }

            val p = if (d == today) dayPaint else if (c == 6) sunPaint else dayPaint
            canvas.drawText(d.toString(), cx, cy - 1f, p)
            if (lunarLabel.isNotEmpty()) {
                val lp = if (isSpecial && d != today) goldLunarPaint else lunarPaint
                canvas.drawText(lunarLabel, cx, cy + 16f, lp)
            }
        }
        return bmp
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
                if (snow) {
                    views.setViewVisibility(R.id.iv_snow_overlay, View.VISIBLE)
                    views.setImageViewBitmap(R.id.iv_snow_overlay, WidgetStyleHelper.createSnowOverlayBitmap(320, 320))
                } else {
                    views.setViewVisibility(R.id.iv_snow_overlay, View.GONE)
                }

                views.setTextViewText(R.id.tv_solar_day, data.getString("solar_day", WidgetStyleHelper.fallbackDay()))
                views.setTextViewText(R.id.tv_weekday, data.getString("weekday_short", WidgetStyleHelper.fallbackWeekday()))
                views.setTextViewText(R.id.tv_lunar_short, data.getString("lunar_date_short", "Lịch Âm"))
                views.setTextViewText(R.id.tv_canchi, data.getString("lunar_canchi", ""))
                views.setTextViewText(R.id.tv_next_header, data.getString("next_event_header", "Sự kiện tiếp theo"))
                views.setTextViewText(R.id.tv_event_1, "• " + (data.getString("event_1_short", "Chạm để mở Lịch Âm") ?: ""))

                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_weekday, textCol)
                views.setTextColor(R.id.tv_event_1, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 34f * sc)
                views.setTextViewTextSize(R.id.tv_lunar_short, TypedValue.COMPLEX_UNIT_SP, 11.5f * sc)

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
