package com.elex.chatservice.view.misc.messenger.AnimationCompat;

import android.animation.AnimatorListenerAdapter;
import android.animation.ObjectAnimator;
import android.view.animation.Interpolator;
import com.elex.chatservice.view.misc.messenger.Animation.AnimatorListenerAdapter10;
import com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10;
import com.elex.chatservice.view.misc.messenger.Animation.View10;

/* JADX INFO: loaded from: classes3.dex */
public class ObjectAnimatorProxy {
    private Object objectAnimator;

    public ObjectAnimatorProxy(Object obj) {
        this.objectAnimator = obj;
    }

    public static Object ofFloat(Object obj, String str, float... fArr) {
        if (View10.NEED_PROXY) {
            return ObjectAnimator10.ofFloat(obj, str, fArr);
        }
        return ObjectAnimator.ofFloat(obj, str, fArr);
    }

    public static Object ofInt(Object obj, String str, int... iArr) {
        if (View10.NEED_PROXY) {
            return ObjectAnimator10.ofInt(obj, str, iArr);
        }
        return ObjectAnimator.ofInt(obj, str, iArr);
    }

    public static ObjectAnimatorProxy ofFloatProxy(Object obj, String str, float... fArr) {
        if (View10.NEED_PROXY) {
            return new ObjectAnimatorProxy(ObjectAnimator10.ofFloat(obj, str, fArr));
        }
        return new ObjectAnimatorProxy(ObjectAnimator.ofFloat(obj, str, fArr));
    }

    public static ObjectAnimatorProxy ofIntProxy(Object obj, String str, int... iArr) {
        if (View10.NEED_PROXY) {
            return new ObjectAnimatorProxy(ObjectAnimator10.ofInt(obj, str, iArr));
        }
        return new ObjectAnimatorProxy(ObjectAnimator.ofInt(obj, str, iArr));
    }

    public ObjectAnimatorProxy setDuration(long j) {
        if (View10.NEED_PROXY) {
            ((ObjectAnimator10) this.objectAnimator).setDuration(j);
        } else {
            ((ObjectAnimator) this.objectAnimator).setDuration(j);
        }
        return this;
    }

    public void setInterpolator(Interpolator interpolator) {
        if (View10.NEED_PROXY) {
            ((ObjectAnimator10) this.objectAnimator).setInterpolator(interpolator);
        } else {
            ((ObjectAnimator) this.objectAnimator).setInterpolator(interpolator);
        }
    }

    public ObjectAnimatorProxy start() {
        if (View10.NEED_PROXY) {
            ((ObjectAnimator10) this.objectAnimator).start();
        } else {
            ((ObjectAnimator) this.objectAnimator).start();
        }
        return this;
    }

    public void setAutoCancel(boolean z) {
        if (View10.NEED_PROXY) {
            ((ObjectAnimator10) this.objectAnimator).setAutoCancel(z);
        } else {
            ((ObjectAnimator) this.objectAnimator).setAutoCancel(z);
        }
    }

    public boolean isRunning() {
        if (View10.NEED_PROXY) {
            return ((ObjectAnimator10) this.objectAnimator).isRunning();
        }
        return ((ObjectAnimator) this.objectAnimator).isRunning();
    }

    public void end() {
        if (View10.NEED_PROXY) {
            ((ObjectAnimator10) this.objectAnimator).end();
        } else {
            ((ObjectAnimator) this.objectAnimator).end();
        }
    }

    public void cancel() {
        if (View10.NEED_PROXY) {
            ((ObjectAnimator10) this.objectAnimator).cancel();
        } else {
            ((ObjectAnimator) this.objectAnimator).cancel();
        }
    }

    public ObjectAnimatorProxy addListener(AnimatorListenerAdapterProxy animatorListenerAdapterProxy) {
        if (View10.NEED_PROXY) {
            ((ObjectAnimator10) this.objectAnimator).addListener((AnimatorListenerAdapter10) animatorListenerAdapterProxy.animatorListenerAdapter);
        } else {
            ((ObjectAnimator) this.objectAnimator).addListener((AnimatorListenerAdapter) animatorListenerAdapterProxy.animatorListenerAdapter);
        }
        return this;
    }

    public boolean equals(Object obj) {
        return this.objectAnimator == obj;
    }
}
