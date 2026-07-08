package com.elex.chatservice.view.misc.messenger.Animation;

import android.os.Looper;
import android.util.AndroidRuntimeException;
import android.view.animation.AccelerateDecelerateInterpolator;
import android.view.animation.AnimationUtils;
import android.view.animation.Interpolator;
import android.view.animation.LinearInterpolator;
import com.elex.chatservice.view.misc.messenger.AndroidUtilities;
import com.elex.chatservice.view.misc.messenger.Animation.Animator10;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;

/* JADX INFO: loaded from: classes3.dex */
public class ValueAnimator extends Animator10 {
    public static final int INFINITE = -1;
    public static final int RESTART = 1;
    public static final int REVERSE = 2;
    static final int RUNNING = 1;
    static final int SEEKED = 2;
    static final int STOPPED = 0;
    protected static ThreadLocal<AnimationHandler> sAnimationHandler = new ThreadLocal<>();
    private static final Interpolator sDefaultInterpolator = new AccelerateDecelerateInterpolator();
    private static float sDurationScale = 1.0f;
    private long mDelayStartTime;
    private long mPauseTime;
    long mStartTime;
    PropertyValuesHolder[] mValues;
    HashMap<String, PropertyValuesHolder> mValuesMap;
    long mSeekTime = -1;
    private boolean mResumed = false;
    private boolean mPlayingBackwards = false;
    private int mCurrentIteration = 0;
    private float mCurrentFraction = 0.0f;
    private boolean mStartedDelay = false;
    int mPlayingState = 0;
    private boolean mRunning = false;
    private boolean mStarted = false;
    private boolean mStartListenersCalled = false;
    boolean mInitialized = false;
    private long mDuration = (long) (sDurationScale * 300.0f);
    private long mUnscaledDuration = 300;
    private long mStartDelay = 0;
    private long mUnscaledStartDelay = 0;
    private int mRepeatCount = 0;
    private int mRepeatMode = 1;
    private Interpolator mInterpolator = sDefaultInterpolator;
    private ArrayList<AnimatorUpdateListener> mUpdateListeners = null;

    public interface AnimatorUpdateListener {
        void onAnimationUpdate(ValueAnimator valueAnimator);
    }

    public static void setDurationScale(float f) {
        sDurationScale = f;
    }

    public static float getDurationScale() {
        return sDurationScale;
    }

    public static ValueAnimator ofInt(int... iArr) {
        ValueAnimator valueAnimator = new ValueAnimator();
        valueAnimator.setIntValues(iArr);
        return valueAnimator;
    }

    public static ValueAnimator ofFloat(float... fArr) {
        ValueAnimator valueAnimator = new ValueAnimator();
        valueAnimator.setFloatValues(fArr);
        return valueAnimator;
    }

    public static ValueAnimator ofPropertyValuesHolder(PropertyValuesHolder... propertyValuesHolderArr) {
        ValueAnimator valueAnimator = new ValueAnimator();
        valueAnimator.setValues(propertyValuesHolderArr);
        return valueAnimator;
    }

    public static ValueAnimator ofObject(TypeEvaluator typeEvaluator, Object... objArr) {
        ValueAnimator valueAnimator = new ValueAnimator();
        valueAnimator.setObjectValues(objArr);
        valueAnimator.setEvaluator(typeEvaluator);
        return valueAnimator;
    }

    public void setIntValues(int... iArr) {
        if (iArr == null || iArr.length == 0) {
            return;
        }
        PropertyValuesHolder[] propertyValuesHolderArr = this.mValues;
        if (propertyValuesHolderArr == null || propertyValuesHolderArr.length == 0) {
            setValues(PropertyValuesHolder.ofInt("", iArr));
        } else {
            propertyValuesHolderArr[0].setIntValues(iArr);
        }
        this.mInitialized = false;
    }

    public void setFloatValues(float... fArr) {
        if (fArr == null || fArr.length == 0) {
            return;
        }
        PropertyValuesHolder[] propertyValuesHolderArr = this.mValues;
        if (propertyValuesHolderArr == null || propertyValuesHolderArr.length == 0) {
            setValues(PropertyValuesHolder.ofFloat("", fArr));
        } else {
            propertyValuesHolderArr[0].setFloatValues(fArr);
        }
        this.mInitialized = false;
    }

    public void setObjectValues(Object... objArr) {
        if (objArr == null || objArr.length == 0) {
            return;
        }
        PropertyValuesHolder[] propertyValuesHolderArr = this.mValues;
        if (propertyValuesHolderArr == null || propertyValuesHolderArr.length == 0) {
            setValues(PropertyValuesHolder.ofObject("", (TypeEvaluator) null, objArr));
        } else {
            propertyValuesHolderArr[0].setObjectValues(objArr);
        }
        this.mInitialized = false;
    }

    public void setValues(PropertyValuesHolder... propertyValuesHolderArr) {
        int length = propertyValuesHolderArr.length;
        this.mValues = propertyValuesHolderArr;
        this.mValuesMap = new HashMap<>(length);
        for (PropertyValuesHolder propertyValuesHolder : propertyValuesHolderArr) {
            this.mValuesMap.put(propertyValuesHolder.getPropertyName(), propertyValuesHolder);
        }
        this.mInitialized = false;
    }

    public PropertyValuesHolder[] getValues() {
        return this.mValues;
    }

    void initAnimation() {
        if (this.mInitialized) {
            return;
        }
        PropertyValuesHolder[] propertyValuesHolderArr = this.mValues;
        int length = propertyValuesHolderArr.length;
        for (PropertyValuesHolder propertyValuesHolder : propertyValuesHolderArr) {
            propertyValuesHolder.init();
        }
        this.mInitialized = true;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public ValueAnimator setDuration(long j) {
        if (j < 0) {
            throw new IllegalArgumentException("Animators cannot have negative duration: " + j);
        }
        this.mUnscaledDuration = j;
        this.mDuration = (long) (j * sDurationScale);
        return this;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public long getDuration() {
        return this.mUnscaledDuration;
    }

    public void setCurrentPlayTime(long j) {
        initAnimation();
        long jCurrentAnimationTimeMillis = AnimationUtils.currentAnimationTimeMillis();
        if (this.mPlayingState != 1) {
            this.mSeekTime = j;
            this.mPlayingState = 2;
        }
        this.mStartTime = jCurrentAnimationTimeMillis - j;
        doAnimationFrame(jCurrentAnimationTimeMillis);
    }

    public long getCurrentPlayTime() {
        if (!this.mInitialized || this.mPlayingState == 0) {
            return 0L;
        }
        return AnimationUtils.currentAnimationTimeMillis() - this.mStartTime;
    }

    protected static class AnimationHandler implements Runnable {
        private boolean mAnimationScheduled;
        protected final ArrayList<ValueAnimator> mAnimations = new ArrayList<>();
        private final ArrayList<ValueAnimator> mTmpAnimations = new ArrayList<>();
        protected final ArrayList<ValueAnimator> mPendingAnimations = new ArrayList<>();
        protected final ArrayList<ValueAnimator> mDelayedAnims = new ArrayList<>();
        private final ArrayList<ValueAnimator> mEndingAnims = new ArrayList<>();
        private final ArrayList<ValueAnimator> mReadyAnims = new ArrayList<>();

        protected AnimationHandler() {
        }

        public void start() {
            scheduleAnimation();
        }

        private void doAnimationFrame(long j) {
            while (this.mPendingAnimations.size() > 0) {
                ArrayList<ValueAnimator> arrayList = (ArrayList) this.mPendingAnimations.clone();
                this.mPendingAnimations.clear();
                arrayList.size();
                for (ValueAnimator valueAnimator : arrayList) {
                    if (valueAnimator.mStartDelay == 0) {
                        valueAnimator.startAnimation(this);
                    } else {
                        this.mDelayedAnims.add(valueAnimator);
                    }
                }
            }
            this.mDelayedAnims.size();
            for (ValueAnimator valueAnimator2 : this.mDelayedAnims) {
                if (valueAnimator2.delayedAnimationFrame(j)) {
                    this.mReadyAnims.add(valueAnimator2);
                }
            }
            if (this.mReadyAnims.size() > 0) {
                for (ValueAnimator valueAnimator3 : this.mReadyAnims) {
                    valueAnimator3.startAnimation(this);
                    valueAnimator3.mRunning = true;
                    this.mDelayedAnims.remove(valueAnimator3);
                }
                this.mReadyAnims.clear();
            }
            int size = this.mAnimations.size();
            Iterator<ValueAnimator> it = this.mAnimations.iterator();
            while (it.hasNext()) {
                this.mTmpAnimations.add(it.next());
            }
            for (int i = 0; i < size; i++) {
                ValueAnimator valueAnimator4 = this.mTmpAnimations.get(i);
                if (this.mAnimations.contains(valueAnimator4) && valueAnimator4.doAnimationFrame(j)) {
                    this.mEndingAnims.add(valueAnimator4);
                }
            }
            this.mTmpAnimations.clear();
            if (this.mEndingAnims.size() > 0) {
                Iterator<ValueAnimator> it2 = this.mEndingAnims.iterator();
                while (it2.hasNext()) {
                    it2.next().endAnimation(this);
                }
                this.mEndingAnims.clear();
            }
            if (this.mAnimations.isEmpty() && this.mDelayedAnims.isEmpty()) {
                return;
            }
            scheduleAnimation();
        }

        @Override // java.lang.Runnable
        public void run() {
            this.mAnimationScheduled = false;
            doAnimationFrame(System.nanoTime() / 1000000);
        }

        private void scheduleAnimation() {
            if (this.mAnimationScheduled) {
                return;
            }
            AndroidUtilities.runOnUIThread(this);
            this.mAnimationScheduled = true;
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public long getStartDelay() {
        return this.mUnscaledStartDelay;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setStartDelay(long j) {
        this.mStartDelay = (long) (j * sDurationScale);
        this.mUnscaledStartDelay = j;
    }

    public Object getAnimatedValue() {
        PropertyValuesHolder[] propertyValuesHolderArr = this.mValues;
        if (propertyValuesHolderArr == null || propertyValuesHolderArr.length <= 0) {
            return null;
        }
        return propertyValuesHolderArr[0].getAnimatedValue();
    }

    public Object getAnimatedValue(String str) {
        PropertyValuesHolder propertyValuesHolder = this.mValuesMap.get(str);
        if (propertyValuesHolder != null) {
            return propertyValuesHolder.getAnimatedValue();
        }
        return null;
    }

    public void setRepeatCount(int i) {
        this.mRepeatCount = i;
    }

    public int getRepeatCount() {
        return this.mRepeatCount;
    }

    public void setRepeatMode(int i) {
        this.mRepeatMode = i;
    }

    public int getRepeatMode() {
        return this.mRepeatMode;
    }

    public void addUpdateListener(AnimatorUpdateListener animatorUpdateListener) {
        if (this.mUpdateListeners == null) {
            this.mUpdateListeners = new ArrayList<>();
        }
        this.mUpdateListeners.add(animatorUpdateListener);
    }

    public void removeAllUpdateListeners() {
        ArrayList<AnimatorUpdateListener> arrayList = this.mUpdateListeners;
        if (arrayList == null) {
            return;
        }
        arrayList.clear();
        this.mUpdateListeners = null;
    }

    public void removeUpdateListener(AnimatorUpdateListener animatorUpdateListener) {
        ArrayList<AnimatorUpdateListener> arrayList = this.mUpdateListeners;
        if (arrayList == null) {
            return;
        }
        arrayList.remove(animatorUpdateListener);
        if (this.mUpdateListeners.size() == 0) {
            this.mUpdateListeners = null;
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setInterpolator(Interpolator interpolator) {
        if (interpolator != null) {
            this.mInterpolator = interpolator;
        } else {
            this.mInterpolator = new LinearInterpolator();
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public Interpolator getInterpolator() {
        return this.mInterpolator;
    }

    public void setEvaluator(TypeEvaluator typeEvaluator) {
        PropertyValuesHolder[] propertyValuesHolderArr;
        if (typeEvaluator == null || (propertyValuesHolderArr = this.mValues) == null || propertyValuesHolderArr.length <= 0) {
            return;
        }
        propertyValuesHolderArr[0].setEvaluator(typeEvaluator);
    }

    private void notifyStartListeners() {
        if (this.mListeners != null && !this.mStartListenersCalled) {
            ArrayList arrayList = (ArrayList) this.mListeners.clone();
            arrayList.size();
            Iterator it = arrayList.iterator();
            while (it.hasNext()) {
                ((Animator10.AnimatorListener) it.next()).onAnimationStart(this);
            }
        }
        this.mStartListenersCalled = true;
    }

    private void start(boolean z) {
        if (Looper.myLooper() == null) {
            throw new AndroidRuntimeException("Animators may only be run on Looper threads");
        }
        this.mPlayingBackwards = z;
        this.mCurrentIteration = 0;
        this.mPlayingState = 0;
        this.mStarted = true;
        this.mStartedDelay = false;
        this.mPaused = false;
        AnimationHandler orCreateAnimationHandler = getOrCreateAnimationHandler();
        orCreateAnimationHandler.mPendingAnimations.add(this);
        if (this.mStartDelay == 0) {
            setCurrentPlayTime(0L);
            this.mPlayingState = 0;
            this.mRunning = true;
            notifyStartListeners();
        }
        orCreateAnimationHandler.start();
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void start() {
        start(false);
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void cancel() {
        AnimationHandler orCreateAnimationHandler = getOrCreateAnimationHandler();
        if (this.mPlayingState != 0 || orCreateAnimationHandler.mPendingAnimations.contains(this) || orCreateAnimationHandler.mDelayedAnims.contains(this)) {
            if ((this.mStarted || this.mRunning) && this.mListeners != null) {
                if (!this.mRunning) {
                    notifyStartListeners();
                }
                Iterator it = ((ArrayList) this.mListeners.clone()).iterator();
                while (it.hasNext()) {
                    ((Animator10.AnimatorListener) it.next()).onAnimationCancel(this);
                }
            }
            endAnimation(orCreateAnimationHandler);
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void end() {
        AnimationHandler orCreateAnimationHandler = getOrCreateAnimationHandler();
        if (!orCreateAnimationHandler.mAnimations.contains(this) && !orCreateAnimationHandler.mPendingAnimations.contains(this)) {
            this.mStartedDelay = false;
            startAnimation(orCreateAnimationHandler);
            this.mStarted = true;
        } else if (!this.mInitialized) {
            initAnimation();
        }
        animateValue(this.mPlayingBackwards ? 0.0f : 1.0f);
        endAnimation(orCreateAnimationHandler);
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void resume() {
        if (this.mPaused) {
            this.mResumed = true;
        }
        super.resume();
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void pause() {
        boolean z = this.mPaused;
        super.pause();
        if (z || !this.mPaused) {
            return;
        }
        this.mPauseTime = -1L;
        this.mResumed = false;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public boolean isRunning() {
        return this.mPlayingState == 1 || this.mRunning;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public boolean isStarted() {
        return this.mStarted;
    }

    public void reverse() {
        this.mPlayingBackwards = !this.mPlayingBackwards;
        if (this.mPlayingState == 1) {
            long jCurrentAnimationTimeMillis = AnimationUtils.currentAnimationTimeMillis();
            this.mStartTime = jCurrentAnimationTimeMillis - (this.mDuration - (jCurrentAnimationTimeMillis - this.mStartTime));
        } else if (this.mStarted) {
            end();
        } else {
            start(true);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void endAnimation(AnimationHandler animationHandler) {
        animationHandler.mAnimations.remove(this);
        animationHandler.mPendingAnimations.remove(this);
        animationHandler.mDelayedAnims.remove(this);
        this.mPlayingState = 0;
        this.mPaused = false;
        if ((this.mStarted || this.mRunning) && this.mListeners != null) {
            if (!this.mRunning) {
                notifyStartListeners();
            }
            ArrayList arrayList = (ArrayList) this.mListeners.clone();
            arrayList.size();
            Iterator it = arrayList.iterator();
            while (it.hasNext()) {
                ((Animator10.AnimatorListener) it.next()).onAnimationEnd(this);
            }
        }
        this.mRunning = false;
        this.mStarted = false;
        this.mStartListenersCalled = false;
        this.mPlayingBackwards = false;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void startAnimation(AnimationHandler animationHandler) {
        initAnimation();
        animationHandler.mAnimations.add(this);
        if (this.mStartDelay <= 0 || this.mListeners == null) {
            return;
        }
        notifyStartListeners();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean delayedAnimationFrame(long j) {
        if (!this.mStartedDelay) {
            this.mStartedDelay = true;
            this.mDelayStartTime = j;
        } else {
            if (this.mPaused) {
                if (this.mPauseTime < 0) {
                    this.mPauseTime = j;
                }
                return false;
            }
            if (this.mResumed) {
                this.mResumed = false;
                long j2 = this.mPauseTime;
                if (j2 > 0) {
                    this.mDelayStartTime += j - j2;
                }
            }
            long j3 = j - this.mDelayStartTime;
            long j4 = this.mStartDelay;
            if (j3 > j4) {
                this.mStartTime = j - (j3 - j4);
                this.mPlayingState = 1;
                return true;
            }
        }
        return false;
    }

    boolean animationFrame(long j) {
        int i = this.mPlayingState;
        boolean z = true;
        if (i != 1 && i != 2) {
            return false;
        }
        long j2 = this.mDuration;
        float fMin = j2 > 0 ? (j - this.mStartTime) / j2 : 1.0f;
        if (fMin >= 1.0f) {
            int i2 = this.mCurrentIteration;
            int i3 = this.mRepeatCount;
            if (i2 < i3 || i3 == -1) {
                if (this.mListeners != null) {
                    this.mListeners.size();
                    Iterator<Animator10.AnimatorListener> it = this.mListeners.iterator();
                    while (it.hasNext()) {
                        it.next().onAnimationRepeat(this);
                    }
                }
                if (this.mRepeatMode == 2) {
                    this.mPlayingBackwards = !this.mPlayingBackwards;
                }
                this.mCurrentIteration += (int) fMin;
                fMin %= 1.0f;
                this.mStartTime += this.mDuration;
                z = false;
            } else {
                fMin = Math.min(fMin, 1.0f);
            }
        } else {
            z = false;
        }
        if (this.mPlayingBackwards) {
            fMin = 1.0f - fMin;
        }
        animateValue(fMin);
        return z;
    }

    final boolean doAnimationFrame(long j) {
        if (this.mPlayingState == 0) {
            this.mPlayingState = 1;
            long j2 = this.mSeekTime;
            if (j2 < 0) {
                this.mStartTime = j;
            } else {
                this.mStartTime = j - j2;
                this.mSeekTime = -1L;
            }
        }
        if (this.mPaused) {
            if (this.mPauseTime < 0) {
                this.mPauseTime = j;
            }
            return false;
        }
        if (this.mResumed) {
            this.mResumed = false;
            long j3 = this.mPauseTime;
            if (j3 > 0) {
                this.mStartTime += j - j3;
            }
        }
        return animationFrame(Math.max(j, this.mStartTime));
    }

    public float getAnimatedFraction() {
        return this.mCurrentFraction;
    }

    void animateValue(float f) {
        float interpolation = this.mInterpolator.getInterpolation(f);
        this.mCurrentFraction = interpolation;
        PropertyValuesHolder[] propertyValuesHolderArr = this.mValues;
        int length = propertyValuesHolderArr.length;
        for (PropertyValuesHolder propertyValuesHolder : propertyValuesHolderArr) {
            propertyValuesHolder.calculateValue(interpolation);
        }
        ArrayList<AnimatorUpdateListener> arrayList = this.mUpdateListeners;
        if (arrayList != null) {
            arrayList.size();
            Iterator<AnimatorUpdateListener> it = this.mUpdateListeners.iterator();
            while (it.hasNext()) {
                it.next().onAnimationUpdate(this);
            }
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    /* JADX INFO: renamed from: clone */
    public ValueAnimator mo321clone() {
        ValueAnimator valueAnimator = (ValueAnimator) super.mo321clone();
        ArrayList<AnimatorUpdateListener> arrayList = this.mUpdateListeners;
        if (arrayList != null) {
            valueAnimator.mUpdateListeners = new ArrayList<>();
            arrayList.size();
            Iterator<AnimatorUpdateListener> it = arrayList.iterator();
            while (it.hasNext()) {
                valueAnimator.mUpdateListeners.add(it.next());
            }
        }
        valueAnimator.mSeekTime = -1L;
        valueAnimator.mPlayingBackwards = false;
        valueAnimator.mCurrentIteration = 0;
        valueAnimator.mInitialized = false;
        valueAnimator.mPlayingState = 0;
        valueAnimator.mStartedDelay = false;
        PropertyValuesHolder[] propertyValuesHolderArr = this.mValues;
        if (propertyValuesHolderArr != null) {
            int length = propertyValuesHolderArr.length;
            valueAnimator.mValues = new PropertyValuesHolder[length];
            valueAnimator.mValuesMap = new HashMap<>(length);
            for (int i = 0; i < length; i++) {
                PropertyValuesHolder propertyValuesHolderClone = propertyValuesHolderArr[i].mo325clone();
                valueAnimator.mValues[i] = propertyValuesHolderClone;
                valueAnimator.mValuesMap.put(propertyValuesHolderClone.getPropertyName(), propertyValuesHolderClone);
            }
        }
        return valueAnimator;
    }

    public static int getCurrentAnimationsCount() {
        AnimationHandler animationHandler = sAnimationHandler.get();
        if (animationHandler != null) {
            return animationHandler.mAnimations.size();
        }
        return 0;
    }

    public static void clearAllAnimations() {
        AnimationHandler animationHandler = sAnimationHandler.get();
        if (animationHandler != null) {
            animationHandler.mAnimations.clear();
            animationHandler.mPendingAnimations.clear();
            animationHandler.mDelayedAnims.clear();
        }
    }

    private static AnimationHandler getOrCreateAnimationHandler() {
        AnimationHandler animationHandler = sAnimationHandler.get();
        if (animationHandler != null) {
            return animationHandler;
        }
        AnimationHandler animationHandler2 = new AnimationHandler();
        sAnimationHandler.set(animationHandler2);
        return animationHandler2;
    }
}
