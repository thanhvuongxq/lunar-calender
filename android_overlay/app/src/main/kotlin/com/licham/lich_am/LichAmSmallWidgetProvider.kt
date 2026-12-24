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

        // Mũ tuyết góc trên trái
        val topLeft = Path().apply {
            moveTo(0f, 36f)
            quadTo(0f, 0f, 38f, 0f)
            lineTo(width * 0.34f, 0f)
            cubicTo(width * 0.28f, 16f, 34f, 12f, 12f, 34f)
            close()
        }
        canvas.drawPath(topLeft, snowPaint)

        // Mũ tuyết góc trên phải
        val topRight = Path().apply {
            moveTo(width * 0.68f, 0f)
            lineTo(width - 36f, 0f)
            quadTo(width.toFloat(), 0f, width.toFloat(), 36f)
            cubicTo(width - 14f, 22f, width * 0.78f, 18f, width * 0.68f, 0f)
            close()
        }
        canvas.drawPath(topRight, snowPaint)

        // Mũ tuyết góc dưới phải
        val bottomRight = Path().apply {
            moveTo(width * 0.65f, height.toFloat())
            lineTo(width - 32f, height.toFloat())
            quadTo(width.toFloat(), height.toFloat(), width.toFloat(), height - 32f)
            cubicTo(width - 18f, height - 14f, width * 0.76f, height - 14f, width * 0.65f, height.toFloat())
            close()
        }
        canvas.drawPath(bottomRight, snowPaint)

        // Bông tuyết & ánh sao rải rác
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

    fun createMiniCalendarBitmap(isSerif: Boolean, textCol: Int): Bitmap {
        val w = 360
        val h = 300
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)

        val cal = Calendar.getInstance()
        val today = cal.get(Calendar.DAY_OF_MONTH)
        val month = cal.get(Calendar.MONTH)
        val year = cal.get(Calendar.YEAR)

        val first = Calendar.getInstance().apply { set(year, month, 1) }
        val dow = first.get(Calendar.DAY_OF_WEEK) // Sun=1..Sat=7
        val startOffset = (dow + 5) % 7 // Mon=0..Sun=6
        val daysInMonth = cal.getActualMaximum(Calendar.DAY_OF_MONTH)
        val rows = (startOffset + daysInMonth + 6) / 7

        val tf = if (isSerif) Typeface.SERIF else Typeface.SANS_SERIF
        val headerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(180, Color.red(textCol), Color.green(textCol), Color.blue(textCol))
            textSize = 20f
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(tf, Typeface.BOLD)
        }
        val dayPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = textCol
            textSize = 22f
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(tf, Typeface.BOLD)
        }
        val sunPaint = Paint(dayPaint).apply {
            color = Color.parseColor("#FFEF7A7A")
        }
        val todayBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FF7C5CFC")
            style = Paint.Style.FILL
        }

        val colW = w / 7f
        val headers = arrayOf("T2", "T3", "T4", "T5", "T6", "T7", "CN")
        for (i in 0 until 7) {
            canvas.drawText(headers[i], colW * i + colW / 2f, 24f, headerPaint)
        }

        val startY = 36f
        val rowH = (h - startY) / rows.toFloat()
        for (d in 1..daysInMonth) {
            val idx = startOffset + d - 1
            val r = idx / 7
            val c = idx % 7
            val cx = colW * c + colW / 2f
            val cy = startY + rowH * r + rowH / 2f

            if (d == today) {
                val box = RectF(cx - 19f, cy - 19f, cx + 19f, cy + 19f)
                canvas.drawRoundRect(box, 10f, 10f, todayBgPaint)
            }
            val p = if (d == today) dayPaint else if (c == 6) sunPaint else dayPaint
            canvas.drawText(d.toString(), cx, cy + 8f, p)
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
                views.setTextViewText(R.id.tv_event_1, "• " + (data.getString("event_line_1", "Chạm để mở Lịch Âm") ?: ""))

                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_weekday, textCol)
                views.setTextColor(R.id.tv_event_1, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 36f * sc)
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
