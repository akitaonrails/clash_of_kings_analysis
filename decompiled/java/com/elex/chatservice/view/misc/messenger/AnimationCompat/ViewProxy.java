package com.elex.chatservice.view.misc.messenger.AnimationCompat;

import android.view.View;
import com.elex.chatservice.view.misc.messenger.Animation.View10;

/* JADX INFO: loaded from: classes3.dex */
public class ViewProxy {
    public static float getAlpha(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getAlpha();
        }
        return view.getAlpha();
    }

    public static void setAlpha(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setAlpha(f);
        } else {
            view.setAlpha(f);
        }
    }

    public static float getPivotX(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getPivotX();
        }
        return view.getPivotX();
    }

    public static void setPivotX(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setPivotX(f);
        } else {
            view.setPivotX(f);
        }
    }

    public static float getPivotY(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getPivotY();
        }
        return view.getPivotY();
    }

    public static void setPivotY(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setPivotY(f);
        } else {
            view.setPivotY(f);
        }
    }

    public static float getRotation(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getRotation();
        }
        return view.getRotation();
    }

    public static void setRotation(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setRotation(f);
        } else {
            view.setRotation(f);
        }
    }

    public static float getRotationX(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getRotationX();
        }
        return view.getRotationX();
    }

    public void setRotationX(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setRotationX(f);
        } else {
            view.setRotationX(f);
        }
    }

    public static float getRotationY(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getRotationY();
        }
        return view.getRotationY();
    }

    public void setRotationY(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setRotationY(f);
        } else {
            view.setRotationY(f);
        }
    }

    public static float getScaleX(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getScaleX();
        }
        return view.getScaleX();
    }

    public static void setScaleX(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setScaleX(f);
        } else {
            view.setScaleX(f);
        }
    }

    public static float getScaleY(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getScaleY();
        }
        return view.getScaleY();
    }

    public static void setScaleY(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setScaleY(f);
        } else {
            view.setScaleY(f);
        }
    }

    public static int getScrollX(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getScrollX();
        }
        return view.getScrollX();
    }

    public static void setScrollX(View view, int i) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setScrollX(i);
        } else {
            view.setScrollX(i);
        }
    }

    public static int getScrollY(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getScrollY();
        }
        return view.getScrollY();
    }

    public static void setScrollY(View view, int i) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setScrollY(i);
        } else {
            view.setScrollY(i);
        }
    }

    public static float getTranslationX(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getTranslationX();
        }
        return view.getTranslationX();
    }

    public static void setTranslationX(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setTranslationX(f);
        } else {
            view.setTranslationX(f);
        }
    }

    public static float getTranslationY(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getTranslationY();
        }
        return view.getTranslationY();
    }

    public static void setTranslationY(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setTranslationY(f);
        } else {
            view.setTranslationY(f);
        }
    }

    public static float getX(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getX();
        }
        return view.getX();
    }

    public static void setX(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setX(f);
        } else {
            view.setX(f);
        }
    }

    public static float getY(View view) {
        if (View10.NEED_PROXY) {
            return View10.wrap(view).getY();
        }
        return view.getY();
    }

    public static void setY(View view, float f) {
        if (View10.NEED_PROXY) {
            View10.wrap(view).setY(f);
        } else {
            view.setY(f);
        }
    }

    public static Object wrap(View view) {
        return View10.NEED_PROXY ? View10.wrap(view) : view;
    }
}
