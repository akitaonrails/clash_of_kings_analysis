package com.elex.chatservice.view.misc.messenger.Animation;

import android.view.animation.Interpolator;
import java.util.ArrayList;
import java.util.Iterator;

/* JADX INFO: loaded from: classes3.dex */
public abstract class Animator10 implements Cloneable {
    ArrayList<AnimatorListener> mListeners = null;
    ArrayList<AnimatorPauseListener> mPauseListeners = null;
    boolean mPaused = false;

    public interface AnimatorListener {
        void onAnimationCancel(Animator10 animator10);

        void onAnimationEnd(Animator10 animator10);

        void onAnimationRepeat(Animator10 animator10);

        void onAnimationStart(Animator10 animator10);
    }

    public interface AnimatorPauseListener {
        void onAnimationPause(Animator10 animator10);

        void onAnimationResume(Animator10 animator10);
    }

    public void cancel() {
    }

    public void end() {
    }

    public abstract long getDuration();

    public Interpolator getInterpolator() {
        return null;
    }

    public abstract long getStartDelay();

    public abstract boolean isRunning();

    public abstract Animator10 setDuration(long j);

    public abstract void setInterpolator(Interpolator interpolator);

    public abstract void setStartDelay(long j);

    public void setTarget(Object obj) {
    }

    public void setupEndValues() {
    }

    public void setupStartValues() {
    }

    public void start() {
    }

    public void pause() {
        if (!isStarted() || this.mPaused) {
            return;
        }
        this.mPaused = true;
        ArrayList<AnimatorPauseListener> arrayList = this.mPauseListeners;
        if (arrayList != null) {
            ArrayList arrayList2 = (ArrayList) arrayList.clone();
            arrayList2.size();
            Iterator it = arrayList2.iterator();
            while (it.hasNext()) {
                ((AnimatorPauseListener) it.next()).onAnimationPause(this);
            }
        }
    }

    public void resume() {
        if (this.mPaused) {
            this.mPaused = false;
            ArrayList<AnimatorPauseListener> arrayList = this.mPauseListeners;
            if (arrayList != null) {
                ArrayList arrayList2 = (ArrayList) arrayList.clone();
                arrayList2.size();
                Iterator it = arrayList2.iterator();
                while (it.hasNext()) {
                    ((AnimatorPauseListener) it.next()).onAnimationResume(this);
                }
            }
        }
    }

    public boolean isPaused() {
        return this.mPaused;
    }

    public boolean isStarted() {
        return isRunning();
    }

    public void addListener(AnimatorListener animatorListener) {
        if (this.mListeners == null) {
            this.mListeners = new ArrayList<>();
        }
        this.mListeners.add(animatorListener);
    }

    public void removeListener(AnimatorListener animatorListener) {
        ArrayList<AnimatorListener> arrayList = this.mListeners;
        if (arrayList == null) {
            return;
        }
        arrayList.remove(animatorListener);
        if (this.mListeners.size() == 0) {
            this.mListeners = null;
        }
    }

    public ArrayList<AnimatorListener> getListeners() {
        return this.mListeners;
    }

    public void addPauseListener(AnimatorPauseListener animatorPauseListener) {
        if (this.mPauseListeners == null) {
            this.mPauseListeners = new ArrayList<>();
        }
        this.mPauseListeners.add(animatorPauseListener);
    }

    public void removePauseListener(AnimatorPauseListener animatorPauseListener) {
        ArrayList<AnimatorPauseListener> arrayList = this.mPauseListeners;
        if (arrayList == null) {
            return;
        }
        arrayList.remove(animatorPauseListener);
        if (this.mPauseListeners.size() == 0) {
            this.mPauseListeners = null;
        }
    }

    public void removeAllListeners() {
        ArrayList<AnimatorListener> arrayList = this.mListeners;
        if (arrayList != null) {
            arrayList.clear();
            this.mListeners = null;
        }
        ArrayList<AnimatorPauseListener> arrayList2 = this.mPauseListeners;
        if (arrayList2 != null) {
            arrayList2.clear();
            this.mPauseListeners = null;
        }
    }

    @Override // 
    /* JADX INFO: renamed from: clone, reason: merged with bridge method [inline-methods] */
    public Animator10 mo321clone() {
        try {
            Animator10 animator10 = (Animator10) super.clone();
            ArrayList<AnimatorListener> arrayList = this.mListeners;
            if (arrayList != null) {
                animator10.mListeners = new ArrayList<>();
                arrayList.size();
                Iterator<AnimatorListener> it = arrayList.iterator();
                while (it.hasNext()) {
                    animator10.mListeners.add(it.next());
                }
            }
            ArrayList<AnimatorPauseListener> arrayList2 = this.mPauseListeners;
            if (arrayList2 != null) {
                animator10.mPauseListeners = new ArrayList<>();
                arrayList2.size();
                Iterator<AnimatorPauseListener> it2 = arrayList2.iterator();
                while (it2.hasNext()) {
                    animator10.mPauseListeners.add(it2.next());
                }
            }
            return animator10;
        } catch (CloneNotSupportedException unused) {
            throw new AssertionError();
        }
    }
}
