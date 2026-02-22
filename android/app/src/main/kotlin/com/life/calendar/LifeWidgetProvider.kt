package com.life.calendar

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.widget.RemoteViews
import com.life.calendar.life_calendar_flutter.R

class LifeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        appWidgetIds.forEach { appWidgetId ->
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateAppWidget(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val birthDate = prefs.getString("flutter.n_birth_date", null)
        val lifeExpectancy = prefs.getInt("flutter.n_life_expectancy", 80)

        // Generate Bitmap
        val width = 800
        val height = 800
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        
        GridDrawer.drawOnCanvas(
            canvas,
            width.toFloat(),
            height.toFloat(),
            birthDate,
            lifeExpectancy
        )

        val views = RemoteViews(context.packageName, R.layout.widget_layout)
        views.setImageViewBitmap(R.id.widget_image, bitmap)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
