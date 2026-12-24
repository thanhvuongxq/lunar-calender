package com.licham.lich_am

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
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
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONObject
import java.util.Calendar
import java.util.Locale
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.sin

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

    fun isLight(style: String?): Boolean = style == "light_glass"

    fun innerCardRes(style: String?): Int =
        if (isLight(style)) R.drawable.widget_inner_card_light else R.drawable.widget_inner_card

    fun pillRes(style: String?): Int =
        if (isLight(style)) R.drawable.widget_pill_bg_light else R.drawable.widget_pill_bg

    fun textColor(data: SharedPreferences, style: String?): Int {
        val col = try {
            val hex = data.getString("widget_text_color_hex", null)
            if (hex != null) Color.parseColor(hex) else Color.WHITE
        } catch (_: Exception) {
            Color.WHITE
        }
        return if (isLight(style) && col == Color.WHITE) {
            Color.parseColor("#FF1A1C24")
        } else {
            col
        }
    }

    fun withAlpha(color: Int, alpha: Int): Int =
        Color.argb(alpha, Color.red(color), Color.green(color), Color.blue(color))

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

    fun fontFamily(data: SharedPreferences): String {
        return try {
            data.getString("widget_font_family", "sans") ?: "sans"
        } catch (_: Exception) {
            "sans"
        }
    }

    fun isSnow(data: SharedPreferences): Boolean {
        return try {
            data.getBoolean("widget_snow_enabled", true)
        } catch (_: Exception) {
            true
        }
    }

    fun layoutFor(size: String, font: String): Int = when (size) {
        "small" -> when (font) {
            "serif" -> R.layout.widget_small_serif
            "monospace" -> R.layout.widget_small_mono
            "cursive" -> R.layout.widget_small_cursive
            else -> R.layout.widget_small
        }
        "medium" -> when (font) {
            "serif" -> R.layout.widget_medium_serif
            "monospace" -> R.layout.widget_medium_mono
            "cursive" -> R.layout.widget_medium_cursive
            else -> R.layout.widget_medium
        }
        else -> when (font) {
            "serif" -> R.layout.widget_large_serif
            "monospace" -> R.layout.widget_large_mono
            "cursive" -> R.layout.widget_large_cursive
            else -> R.layout.widget_large
        }
    }

    fun todayIso(): String {
        val c = Calendar.getInstance()
        return String.format(
            Locale.US,
            "%04d-%02d-%02d",
            c.get(Calendar.YEAR),
            c.get(Calendar.MONTH) + 1,
            c.get(Calendar.DAY_OF_MONTH)
        )
    }

    fun todayMonthKey(): String {
        val c = Calendar.getInstance()
        return String.format(
            Locale.US,
            "month_map_%04d-%02d",
            c.get(Calendar.YEAR),
            c.get(Calendar.MONTH) + 1
        )
    }

    fun getDayMapForIso(data: SharedPreferences, iso: String): Map<String, String> {
        val result = mutableMapOf<String, String>()
        val raw = data.getString("widget_days_json", null)
        if (!raw.isNullOrEmpty()) {
            try {
                val root = JSONObject(raw)
                if (root.has(iso)) {
                    val obj = root.getJSONObject(iso)
                    val keys = obj.keys()
                    while (keys.hasNext()) {
                        val k = keys.next()
                        result[k] = obj.optString(k, "")
                    }
                    return result
                }
            } catch (_: Exception) {}
        }
        return result
    }

    /**
     * Trả về bản đồ chuỗi cho ngày hôm nay. Ưu tiên dữ liệu đã tính trước trong
     * `widget_days_json[YYYY-MM-DD]` để widget tự sang ngày mới đúng dù chưa mở app.
     */
    fun getTodayMap(data: SharedPreferences): Map<String, String> =
        getDayMapForIso(data, todayIso())

    fun str(dayMap: Map<String, String>, data: SharedPreferences, key: String, fallback: String): String {
        val v = dayMap[key]
        if (v != null) return v
        return data.getString(key, fallback) ?: fallback
    }

    fun getMonthLunarMap(data: SharedPreferences): String {
        val keyed = data.getString(todayMonthKey(), null)
        if (!keyed.isNullOrEmpty()) return keyed
        return data.getString("month_lunar_map", "") ?: ""
    }

    fun launchIntent(context: Context, path: String, dateIso: String? = null): PendingIntent {
        val uriStr = if (!dateIso.isNullOrEmpty()) {
            "licham://widget/$path?date=$dateIso"
        } else {
            "licham://widget/$path"
        }
        return HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse(uriStr)
        )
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

    private val SNOW_FRAME_IDS = intArrayOf(
        R.id.iv_snow_0, R.id.iv_snow_1, R.id.iv_snow_2, R.id.iv_snow_3
    )

    /**
     * Gắn hiệu ứng tuyết rơi 4 khung hình bằng ViewFlipper (chạy gốc trên launcher Android,
     * không tốn pin chạy dịch vụ nền) và giữ tổng dung lượng bitmap an toàn dưới giới hạn 1MB Binder.
     */
    fun applySnow(views: RemoteViews, snow: Boolean, wDp: Float, hDp: Float, density: Float) {
        if (!snow) {
            views.setViewVisibility(R.id.vf_snow_overlay, View.GONE)
            return
        }
        views.setViewVisibility(R.id.vf_snow_overlay, View.VISIBLE)
        val total = SNOW_FRAME_IDS.size
        for (i in 0 until total) {
            views.setImageViewBitmap(
                SNOW_FRAME_IDS[i],
                createSnowOverlayBitmap(wDp, hDp, i, total, density)
            )
        }
    }

    /**
     * Khớp 1:1 với WidgetSnowPainter bên Flutter. Với các khung hình `frameIndex > 0`,
     * bông tuyết và ngôi sao tuyết dịch xuống dưới (lặp mượt qua cạnh đáy lên đỉnh).
     */
    fun createSnowOverlayBitmap(
        wDp: Float,
        hDp: Float,
        frameIndex: Int = 0,
        totalFrames: Int = 1,
        density: Float = 1f
    ): Bitmap {
        val bmp = Bitmap.createBitmap(
            max(1, (wDp * density).toInt()),
            max(1, (hDp * density).toInt()),
            Bitmap.Config.ARGB_8888
        )
        val canvas = Canvas(bmp)
        canvas.scale(density, density)
        val phase = if (totalFrames > 0) frameIndex.toFloat() / totalFrames.toFloat() else 0f

        val snow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(215, 240, 248, 255)
            style = Paint.Style.FILL
        }
        val glow = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(95, 255, 230, 160)
            style = Paint.Style.FILL
        }
        val starPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.argb(200, 240, 248, 255)
            strokeWidth = 1f
            strokeCap = Paint.Cap.ROUND
            style = Paint.Style.STROKE
        }

        val n = max(4, (wDp / 34f).toInt())
        val seg = wDp / n
        val top = Path().apply {
            moveTo(0f, 0f)
            lineTo(wDp, 0f)
            lineTo(wDp, 7f)
            for (i in n - 1 downTo 0) {
                val x0 = seg * (i + 1)
                val x1 = seg * i
                quadTo((x0 + x1) / 2f, if (i % 2 == 0) 16f else 13f, x1, 7f)
            }
            close()
        }
        canvas.drawPath(top, snow)

        val br = Path().apply {
            moveTo(wDp * 0.55f, hDp)
            quadTo(wDp * 0.72f, hDp - 11f, wDp * 0.86f, hDp - 12f)
            quadTo(wDp * 0.95f, hDp - 13f, wDp, hDp - 17f)
            lineTo(wDp, hDp)
            close()
        }
        canvas.drawPath(br, snow)

        val bl = Path().apply {
            moveTo(0f, hDp - 9f)
            quadTo(wDp * 0.14f, hDp - 13f, wDp * 0.3f, hDp)
            lineTo(0f, hDp)
            close()
        }
        canvas.drawPath(bl, snow)

        val flakes = arrayOf(
            floatArrayOf(0.12f, 0.30f, 1.6f),
            floatArrayOf(0.86f, 0.26f, 2.0f),
            floatArrayOf(0.24f, 0.74f, 1.4f),
            floatArrayOf(0.70f, 0.62f, 1.7f),
            floatArrayOf(0.50f, 0.20f, 1.3f),
            floatArrayOf(0.93f, 0.50f, 1.2f),
            floatArrayOf(0.06f, 0.56f, 1.2f),
            floatArrayOf(0.38f, 0.88f, 1.0f),
            floatArrayOf(0.62f, 0.40f, 1.0f)
        )
        for (f in flakes) {
            val cx = wDp * ((f[0] + sin(phase * Math.PI * 2.0 + f[1] * 6.0).toFloat() * 0.02f + 1f) % 1f)
            val cy = hDp * ((f[1] + phase) % 1f)
            canvas.drawCircle(cx, cy, f[2] * 2.2f, glow)
            canvas.drawCircle(cx, cy, f[2], snow)
        }

        val stars = arrayOf(
            floatArrayOf(0.90f, 0.17f, 5.0f),
            floatArrayOf(0.08f, 0.38f, 4.0f),
            floatArrayOf(0.78f, 0.82f, 4.5f)
        )
        for (s in stars) {
            val cx = wDp * s[0]
            val cy = hDp * ((s[1] + phase * 0.5f) % 1f)
            val r = s[2]
            for (k in 0 until 3) {
                val a = Math.PI / 3.0 * k + Math.PI / 2.0
                val dx = (cos(a) * r).toFloat()
                val dy = (sin(a) * r).toFloat()
                canvas.drawLine(cx - dx, cy - dy, cx + dx, cy + dy, starPaint)
            }
        }
        return bmp
    }

    private fun resolveTypeface(font: String): Typeface = when (font) {
        "serif" -> Typeface.SERIF
        "monospace" -> Typeface.MONOSPACE
        "cursive" -> Typeface.create("cursive", Typeface.NORMAL)
        else -> Typeface.SANS_SERIF
    }

    /**
     * Khớp 1:1 với MiniCalendarPainter bên Flutter (flag: 0 thường, 1 đặc biệt,
     * 2 ngày nghỉ lễ/bù, 3 ngày đi làm bù).
     */
    fun createMiniCalendarBitmap(
        font: String,
        textCol: Int,
        lunarMapRaw: String,
        selectedDay: Int = -1
    ): Bitmap {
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

        val tf = resolveTypeface(font)
        val red = Color.parseColor("#FFEF7A7A")
        val gold = Color.parseColor("#FFE0A94E")

        val headerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = withAlpha(textCol, 180)
            textSize = 20f
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(tf, Typeface.BOLD)
        }
        val headerSunPaint = Paint(headerPaint).apply {
            color = withAlpha(red, 200)
        }
        val dayPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = textCol
            textSize = 21f
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(tf, Typeface.BOLD)
        }
        val sunPaint = Paint(dayPaint).apply { color = red }

        val lunarPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = withAlpha(textCol, 165)
            textSize = 13.5f
            textAlign = Paint.Align.CENTER
            typeface = tf
        }
        val goldLunarPaint = Paint(lunarPaint).apply { color = gold }
        val redLunarPaint = Paint(lunarPaint).apply { color = red }

        val todayBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FF7C5CFC")
            style = Paint.Style.FILL
        }
        val todayBorderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FF7C5CFC")
            style = Paint.Style.STROKE
            strokeWidth = 2.5f
        }
        val offBgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#33EF5350")
            style = Paint.Style.FILL
        }
        val goldBorderPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#CCE0A94E")
            style = Paint.Style.STROKE
            strokeWidth = 2f
        }
        val makeupDotPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#FF29B6F6")
            style = Paint.Style.FILL
        }

        val colW = w / 7f
        val headers = arrayOf("T2", "T3", "T4", "T5", "T6", "T7", "CN")
        for (i in 0 until 7) {
            canvas.drawText(
                headers[i],
                colW * i + colW / 2f,
                22f,
                if (i == 6) headerSunPaint else headerPaint
            )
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
            var flag = 0
            if (d - 1 < lunarEntries.size) {
                val parts = lunarEntries[d - 1].split(":")
                if (parts.isNotEmpty()) lunarLabel = parts[0]
                if (parts.size > 1) flag = parts[1].toIntOrNull() ?: 0
            }

            val isSelected = (selectedDay > 0 && d == selectedDay) || (selectedDay <= 0 && d == today)
            val box = RectF(cx - 22f, cy - 22f, cx + 22f, cy + 22f)
            if (isSelected) {
                canvas.drawRoundRect(box, 10f, 10f, todayBgPaint)
            } else if (d == today) {
                canvas.drawRoundRect(box, 10f, 10f, todayBorderPaint)
            } else if (flag == 2) {
                canvas.drawRoundRect(box, 10f, 10f, offBgPaint)
            } else if (flag == 1) {
                canvas.drawRoundRect(box, 10f, 10f, goldBorderPaint)
            }
            if (flag == 3 && !isSelected) {
                canvas.drawCircle(cx + 17f, cy - 17f, 3.5f, makeupDotPaint)
            }

            val p = if (isSelected) dayPaint else if (c == 6 || flag == 2) sunPaint else dayPaint
            canvas.drawText(d.toString(), cx, cy - 1f, p)
            if (lunarLabel.isNotEmpty()) {
                val lp = when {
                    isSelected -> lunarPaint
                    flag == 2 -> redLunarPaint
                    flag == 1 -> goldLunarPaint
                    else -> lunarPaint
                }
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
            val dayMap = WidgetStyleHelper.getTodayMap(data)
            val bgStyle = data.getString("widget_bg_style", "glass_dark")
            val snow = WidgetStyleHelper.isSnow(data)
            val textCol = WidgetStyleHelper.textColor(data, bgStyle)
            val accentCol = WidgetStyleHelper.accentColor(data)
            val sc = WidgetStyleHelper.scale(data.getString("widget_font_scale", "medium"))
            val font = WidgetStyleHelper.fontFamily(data)
            val layoutId = WidgetStyleHelper.layoutFor("small", font)
            val pillRes = WidgetStyleHelper.pillRes(bgStyle)

            for (appWidgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, layoutId)
                views.setInt(R.id.widget_root, "setBackgroundResource", WidgetStyleHelper.bgRes(bgStyle, snow))
                views.setInt(R.id.tv_weekday, "setBackgroundResource", pillRes)
                views.setInt(R.id.tv_event_1, "setBackgroundResource", pillRes)
                views.setInt(R.id.divider_line, "setBackgroundColor", WidgetStyleHelper.withAlpha(textCol, 0x26))

                WidgetStyleHelper.applySnow(views, snow, 168f, 168f, 0.7f)

                views.setTextViewText(R.id.tv_solar_day, WidgetStyleHelper.str(dayMap, data, "solar_day", WidgetStyleHelper.fallbackDay()))
                views.setTextViewText(R.id.tv_weekday, WidgetStyleHelper.str(dayMap, data, "weekday_short", WidgetStyleHelper.fallbackWeekday()))
                views.setTextViewText(R.id.tv_lunar_short, WidgetStyleHelper.str(dayMap, data, "lunar_date_short", "Lịch Âm"))
                views.setTextViewText(R.id.tv_canchi, WidgetStyleHelper.str(dayMap, data, "lunar_canchi", ""))
                views.setTextViewText(R.id.tv_next_header, WidgetStyleHelper.str(dayMap, data, "next_event_header", "Sự kiện tiếp theo"))
                views.setTextViewText(R.id.tv_event_1, "• " + WidgetStyleHelper.str(dayMap, data, "event_1_short", "Chạm để mở Lịch Âm"))

                views.setTextColor(R.id.tv_weekday, textCol)
                views.setTextColor(R.id.tv_solar_day, textCol)
                views.setTextColor(R.id.tv_lunar_short, accentCol)
                views.setTextColor(R.id.tv_canchi, WidgetStyleHelper.withAlpha(textCol, 0xB8))
                views.setTextColor(R.id.tv_next_header, WidgetStyleHelper.withAlpha(textCol, 0xCC))
                views.setTextColor(R.id.tv_event_1, textCol)

                views.setTextViewTextSize(R.id.tv_weekday, TypedValue.COMPLEX_UNIT_SP, 10.5f * sc)
                views.setTextViewTextSize(R.id.tv_solar_day, TypedValue.COMPLEX_UNIT_SP, 34f * sc)
                views.setTextViewTextSize(R.id.tv_lunar_short, TypedValue.COMPLEX_UNIT_SP, 11.5f * sc)
                views.setTextViewTextSize(R.id.tv_canchi, TypedValue.COMPLEX_UNIT_SP, 10f * sc)
                views.setTextViewTextSize(R.id.tv_next_header, TypedValue.COMPLEX_UNIT_SP, 9.5f * sc)
                views.setTextViewTextSize(R.id.tv_event_1, TypedValue.COMPLEX_UNIT_SP, 10.5f * sc)

                views.setOnClickPendingIntent(R.id.widget_root, WidgetStyleHelper.launchIntent(context, "today"))
                views.setOnClickPendingIntent(R.id.tv_event_1, WidgetStyleHelper.launchIntent(context, "today"))
                appWidgetManager.updateAppWidget(appWidgetId, views)
            }
        } catch (_: Exception) {}
    }
}
