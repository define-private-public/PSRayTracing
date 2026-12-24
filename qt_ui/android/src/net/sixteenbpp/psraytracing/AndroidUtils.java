package net.sixteenbpp.psraytracing;

import android.content.Context;
import android.graphics.Point;
import android.graphics.Rect;
import android.view.WindowManager;


public class AndroidUtils
{
    /**
     * This is an Android native method we need to call to get the physical screen size
     * (in pixels) of our device.
     *
     * \a context must be the active application context.
     */
    public static Point get_device_resolution_in_pixels(Context context)
    {
        WindowManager wm = context.getSystemService(WindowManager.class);
        Rect bounds = wm.getMaximumWindowMetrics().getBounds();
        return new Point(bounds.width(), bounds.height());
    }
}
