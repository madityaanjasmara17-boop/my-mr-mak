package local.adfree.browser;

import android.graphics.Canvas;
import android.graphics.ColorFilter;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.PixelFormat;
import android.graphics.drawable.Drawable;

/**
 * A 24x24 line icon from a small SVG path subset (M m L l H h V v, implicit
 * repeats), drawn with round caps like the icons in ui.html.
 */
public class PathIcon extends Drawable {
    private final Path path = new Path();
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final int size;

    public PathIcon(String d, int color, int strokePx) {
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setColor(color);
        paint.setStrokeWidth(strokePx);
        size = strokePx * 12;
        parse(d);
    }

    private void parse(String d) {
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("[MmLlHhVv]|-?\\d*\\.?\\d+").matcher(d);
        java.util.List<String> tok = new java.util.ArrayList<>();
        while (m.find()) tok.add(m.group());
        float x = 0;
        float y = 0;
        char cmd = 'M';
        int i = 0;
        while (i < tok.size()) {
            String t = tok.get(i);
            if (Character.isLetter(t.charAt(0))) { cmd = t.charAt(0); i++; continue; }
            switch (cmd) {
                case 'M': x = f(tok, i); y = f(tok, i + 1); path.moveTo(x, y); i += 2; cmd = 'L'; break;
                case 'm': x += f(tok, i); y += f(tok, i + 1); path.moveTo(x, y); i += 2; cmd = 'l'; break;
                case 'L': x = f(tok, i); y = f(tok, i + 1); path.lineTo(x, y); i += 2; break;
                case 'l': x += f(tok, i); y += f(tok, i + 1); path.lineTo(x, y); i += 2; break;
                case 'H': x = f(tok, i); path.lineTo(x, y); i++; break;
                case 'h': x += f(tok, i); path.lineTo(x, y); i++; break;
                case 'V': y = f(tok, i); path.lineTo(x, y); i++; break;
                case 'v': y += f(tok, i); path.lineTo(x, y); i++; break;
                default: i++;
            }
        }
    }

    private static float f(java.util.List<String> tok, int i) { return i < tok.size() ? Float.parseFloat(tok.get(i)) : 0; }

    @Override
    public void draw(Canvas c) {
        float s = getBounds().width() / 24f;
        c.save();
        c.translate(getBounds().left, getBounds().top);
        c.scale(s, s);
        float w = paint.getStrokeWidth();
        paint.setStrokeWidth(w / s);
        c.drawPath(path, paint);
        paint.setStrokeWidth(w);
        c.restore();
    }

    @Override public int getIntrinsicWidth() { return size; }
    @Override public int getIntrinsicHeight() { return size; }
    @Override public void setAlpha(int a) { paint.setAlpha(a); }
    @Override public void setColorFilter(ColorFilter cf) { paint.setColorFilter(cf); }
    @Override public int getOpacity() { return PixelFormat.TRANSLUCENT; }
}
