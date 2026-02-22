package com.life.calendar

import android.content.Context
import android.graphics.Canvas
import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder

class LifeWallpaperService : WallpaperService() {

    override fun onCreateEngine(): Engine {
        return LifeEngine()
    }

    inner class LifeEngine : Engine() {
        private var isVisible = false
        
        // Flutter Shared Preferences
        private val prefs by lazy {
            getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        }

        override fun onVisibilityChanged(visible: Boolean) {
            isVisible = visible
            if (visible) {
                draw()
            }
        }

        override fun onSurfaceChanged(holder: SurfaceHolder?, format: Int, width: Int, height: Int) {
            super.onSurfaceChanged(holder, format, width, height)
            draw()
        }

        private fun draw() {
            val holder = surfaceHolder
            var canvas: Canvas? = null
            try {
                canvas = holder.lockCanvas()
                if (canvas != null) {
                    val birthDate = prefs.getString("flutter.n_birth_date", null)
                    val lifeExpectancy = prefs.getInt("flutter.n_life_expectancy", 80).toInt()
                    
                    GridDrawer.drawOnCanvas(
                        canvas,
                        canvas.width.toFloat(),
                        canvas.height.toFloat(),
                        birthDate,
                        lifeExpectancy
                    )
                }
            } finally {
                if (canvas != null) {
                    try {
                        holder.unlockCanvasAndPost(canvas)
                    } catch (e: Exception) {
                        e.printStackTrace()
                    }
                }
            }
        }
    }
}
