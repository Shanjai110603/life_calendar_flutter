package com.life.calendar

import android.graphics.Canvas
import android.graphics.Paint
import java.time.LocalDate
import java.time.temporal.ChronoUnit

object GridDrawer {

    private val paint = Paint().apply {
        style = Paint.Style.FILL
        isAntiAlias = true
    }

    fun drawOnCanvas(
        canvas: Canvas,
        width: Float,
        height: Float,
        birthDateStr: String?,
        lifeExpectancy: Int
    ) {
        // Validation
        if (birthDateStr == null) {
            // Draw empty state
            canvas.drawColor(0xFFFFFFFF.toInt())
            return
        }

        val birthDate = try { LocalDate.parse(birthDateStr) } catch(e: Exception) { LocalDate.now() }
        val now = LocalDate.now()
        
        val weeksLived = ChronoUnit.WEEKS.between(birthDate, now).toInt()
        val totalWeeks = lifeExpectancy * 52
        
        // Drawing Logic
        val cols = 52
        val padding = 2f
        val cellSize = (width / cols)
        val cellInnerSize = cellSize - (padding * 2)

        // Colors
        val colorFilled = 0xFF2E7D32.toInt() // Green
        val colorEmpty = 0xFFE0E0E0.toInt() // Grey
        val colorCurrent = 0xFF2979FF.toInt() // Blue
        val colorBg = 0xFFFFFFFF.toInt()

        canvas.drawColor(colorBg)

        for (i in 0 until totalWeeks) {
            val row = i / cols
            val col = i % cols
            
            val x = (col * cellSize) + padding
            val y = (row * cellSize) + padding
            
            // Optimization: Don't draw if off screen (vertical)
            if (y > height) break

            paint.color = when {
                i < weeksLived -> colorFilled
                i == weeksLived -> colorCurrent
                else -> colorEmpty
            }
            
            canvas.drawRect(
                x, y, x + cellInnerSize, y + cellInnerSize, paint
            )
        }
    }
}
