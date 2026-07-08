package com.github.rtoshiro.view.video;

import android.content.Context;
import android.media.MediaPlayer;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.os.Parcelable;
import android.util.AttributeSet;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.SurfaceHolder;
import android.view.SurfaceView;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.widget.RelativeLayout;
import androidx.core.view.ViewCompat;
import com.naver.glink.android.sdk.R;
import java.io.IOException;

/* JADX INFO: loaded from: classes3.dex */
public class FullscreenVideoView extends RelativeLayout implements MediaPlayer.OnCompletionListener, MediaPlayer.OnErrorListener, MediaPlayer.OnInfoListener, MediaPlayer.OnPreparedListener, MediaPlayer.OnSeekCompleteListener, MediaPlayer.OnVideoSizeChangedListener, SurfaceHolder.Callback {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static final String f51a = "FullscreenVideoView";
    protected MediaPlayer.OnErrorListener A;
    protected MediaPlayer.OnPreparedListener B;
    protected MediaPlayer.OnSeekCompleteListener C;
    protected MediaPlayer.OnCompletionListener D;
    protected MediaPlayer.OnInfoListener E;
    protected Context j;
    protected MediaPlayer k;
    protected SurfaceHolder l;
    protected SurfaceView m;
    protected boolean n;
    protected boolean o;
    protected boolean p;
    protected State q;
    protected State r;
    protected View s;
    protected ViewGroup t;
    protected ViewGroup.LayoutParams u;
    protected boolean v;
    protected boolean w;
    protected int x;
    protected int y;
    protected int z;

    public enum State {
        IDLE,
        INITIALIZED,
        PREPARED,
        PREPARING,
        STARTED,
        STOPPED,
        PAUSED,
        PLAYBACKCOMPLETED,
        ERROR,
        END
    }

    public FullscreenVideoView(Context context) {
        super(context);
        this.j = context;
        a();
    }

    public FullscreenVideoView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.j = context;
        a();
    }

    public FullscreenVideoView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.j = context;
        a();
    }

    @Override // android.view.View
    protected void onSizeChanged(int i, int i2, int i3, int i4) {
        super.onSizeChanged(i, i2, i3, i4);
        s();
    }

    @Override // android.view.View
    public Parcelable onSaveInstanceState() {
        Log.d(f51a, "onSaveInstanceState");
        return super.onSaveInstanceState();
    }

    @Override // android.view.View
    public void onRestoreInstanceState(Parcelable parcelable) {
        Log.d(f51a, "onRestoreInstanceState");
        super.onRestoreInstanceState(parcelable);
    }

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        Log.d(f51a, "onDetachedFromWindow - detachedByFullscreen: " + this.p);
        super.onDetachedFromWindow();
        if (!this.p) {
            if (this.k != null) {
                this.m.setVisibility(8);
                this.k.setOnPreparedListener(null);
                this.k.setOnErrorListener(null);
                this.k.setOnSeekCompleteListener(null);
                this.k.setOnCompletionListener(null);
                this.k.setOnInfoListener(null);
                if (this.k.isPlaying()) {
                    this.k.stop();
                }
                this.k.release();
            }
            this.n = false;
            this.o = false;
            a(State.END);
        }
        this.p = false;
    }

    @Override // android.view.SurfaceHolder.Callback
    public synchronized void surfaceCreated(SurfaceHolder surfaceHolder) {
        Log.d(f51a, "surfaceCreated called = " + this.q);
        this.k.setDisplay(this.l);
        if (!this.o) {
            this.o = true;
            if (this.q != State.PREPARED && this.q != State.PAUSED && this.q != State.STARTED && this.q != State.PLAYBACKCOMPLETED) {
                g();
            }
        }
    }

    @Override // android.view.SurfaceHolder.Callback
    public void surfaceChanged(SurfaceHolder surfaceHolder, int i, int i2, int i3) {
        Log.d(f51a, "surfaceChanged called");
        s();
    }

    @Override // android.view.SurfaceHolder.Callback
    public void surfaceDestroyed(SurfaceHolder surfaceHolder) {
        Log.d(f51a, "surfaceDestroyed called");
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null && mediaPlayer.isPlaying()) {
            this.k.pause();
        }
        this.o = false;
    }

    @Override // android.media.MediaPlayer.OnPreparedListener
    public synchronized void onPrepared(MediaPlayer mediaPlayer) {
        Log.d(f51a, "onPrepared called");
        this.n = true;
        g();
    }

    @Override // android.media.MediaPlayer.OnSeekCompleteListener
    public void onSeekComplete(MediaPlayer mediaPlayer) {
        Log.d(f51a, "onSeekComplete");
        q();
        if (this.r != null) {
            int i = AnonymousClass3.f54a[this.r.ordinal()];
            if (i == 1) {
                h();
            } else if (i == 2) {
                a(State.PLAYBACKCOMPLETED);
            } else if (i == 3) {
                a(State.PREPARED);
            }
        }
        MediaPlayer.OnSeekCompleteListener onSeekCompleteListener = this.C;
        if (onSeekCompleteListener != null) {
            onSeekCompleteListener.onSeekComplete(mediaPlayer);
        }
    }

    /* JADX INFO: renamed from: com.github.rtoshiro.view.video.FullscreenVideoView$3, reason: invalid class name */
    static /* synthetic */ class AnonymousClass3 {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final /* synthetic */ int[] f54a;

        static {
            int[] iArr = new int[State.values().length];
            f54a = iArr;
            try {
                iArr[State.STARTED.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                f54a[State.PLAYBACKCOMPLETED.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                f54a[State.PREPARED.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
        }
    }

    public void onCompletion(MediaPlayer mediaPlayer) {
        if (this.k != null && this.q != State.ERROR) {
            Log.d(f51a, "onCompletion");
            if (!this.k.isLooping()) {
                a(State.PLAYBACKCOMPLETED);
            } else {
                h();
            }
        }
        MediaPlayer.OnCompletionListener onCompletionListener = this.D;
        if (onCompletionListener != null) {
            onCompletionListener.onCompletion(mediaPlayer);
        }
        this.m.setVisibility(8);
    }

    @Override // android.media.MediaPlayer.OnInfoListener
    public boolean onInfo(MediaPlayer mediaPlayer, int i, int i2) {
        Log.d(f51a, "onInfo " + i);
        MediaPlayer.OnInfoListener onInfoListener = this.E;
        if (onInfoListener != null) {
            return onInfoListener.onInfo(mediaPlayer, i, i2);
        }
        return false;
    }

    public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
        Log.d(f51a, "onError called - " + i + " - " + i2);
        q();
        a(State.ERROR);
        MediaPlayer.OnErrorListener onErrorListener = this.A;
        if (onErrorListener != null) {
            return onErrorListener.onError(mediaPlayer, i, i2);
        }
        k();
        j();
        return false;
    }

    @Override // android.media.MediaPlayer.OnVideoSizeChangedListener
    public void onVideoSizeChanged(MediaPlayer mediaPlayer, int i, int i2) {
        Log.d(f51a, "onVideoSizeChanged = " + i + " - " + i2);
        if (this.y == 0 && this.z == 0) {
            this.y = i;
            this.z = i2;
            s();
        }
    }

    protected void a() {
        if (isInEditMode()) {
            return;
        }
        this.w = false;
        a(State.IDLE);
        this.v = false;
        this.x = -1;
        setBackgroundColor(ViewCompat.MEASURED_STATE_MASK);
        b();
    }

    protected void b() {
        this.k = new MediaPlayer();
        this.m = new SurfaceView(this.j);
        RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(-1, -1);
        layoutParams.addRule(13);
        this.m.setLayoutParams(layoutParams);
        this.m.setZOrderOnTop(true);
        this.m.setZOrderMediaOverlay(true);
        addView(this.m);
        SurfaceHolder holder = this.m.getHolder();
        this.l = holder;
        holder.setType(3);
        this.l.addCallback(this);
        if (this.s == null) {
            this.s = ((LayoutInflater) this.j.getSystemService("layout_inflater")).inflate(R.layout.item_video_progress, (ViewGroup) null);
        }
        RelativeLayout.LayoutParams layoutParams2 = new RelativeLayout.LayoutParams(-2, -2);
        layoutParams2.addRule(13);
        this.s.setLayoutParams(layoutParams2);
        addView(this.s);
    }

    protected void c() {
        SurfaceHolder surfaceHolder = this.l;
        if (surfaceHolder != null) {
            surfaceHolder.removeCallback(this);
            this.l = null;
        }
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            mediaPlayer.release();
            this.k = null;
        }
        SurfaceView surfaceView = this.m;
        if (surfaceView != null) {
            removeView(surfaceView);
        }
        View view = this.s;
        if (view != null) {
            removeView(view);
        }
    }

    protected void o() {
        p();
        this.n = false;
        this.z = -1;
        this.y = -1;
        this.k.setOnPreparedListener(this);
        this.k.setOnErrorListener(this);
        this.k.setOnSeekCompleteListener(this);
        this.k.setOnInfoListener(this);
        this.k.setOnVideoSizeChangedListener(this);
        this.k.setAudioStreamType(3);
        a(State.PREPARING);
        this.k.prepareAsync();
    }

    protected void g() {
        if (this.o && this.n) {
            MediaPlayer mediaPlayer = this.k;
            if (mediaPlayer != null) {
                this.y = mediaPlayer.getVideoWidth();
                this.z = this.k.getVideoHeight();
            }
            s();
            q();
            a(State.PREPARED);
            if (this.w) {
                h();
            }
            MediaPlayer.OnPreparedListener onPreparedListener = this.B;
            if (onPreparedListener != null) {
                onPreparedListener.onPrepared(this.k);
            }
        }
    }

    protected void p() {
        View view = this.s;
        if (view != null) {
            view.setVisibility(0);
        }
    }

    protected void q() {
        View view = this.s;
        if (view != null) {
            view.setVisibility(8);
        }
    }

    public synchronized State getCurrentState() {
        return this.q;
    }

    public boolean r() {
        return this.v;
    }

    public void setFullscreen(boolean z) {
        if (this.k == null) {
            Log.e(f51a, "Media Player is not initialized");
            return;
        }
        if (this.q == State.ERROR || this.v == z) {
            return;
        }
        this.v = z;
        final boolean zIsPlaying = this.k.isPlaying();
        if (zIsPlaying) {
            i();
        }
        boolean z2 = true;
        if (this.v) {
            View viewFindViewById = getRootView().findViewById(android.R.id.content);
            ViewParent parent = getParent();
            if (parent instanceof ViewGroup) {
                if (this.t == null) {
                    this.t = (ViewGroup) parent;
                }
                this.p = true;
                this.u = getLayoutParams();
                this.t.removeView(this);
            } else {
                Log.e(f51a, "Parent View is not a ViewGroup");
            }
            if (viewFindViewById instanceof ViewGroup) {
                ((ViewGroup) viewFindViewById).addView(this);
            } else {
                Log.e(f51a, "RootView is not a ViewGroup");
            }
        } else {
            ViewParent parent2 = getParent();
            if (parent2 instanceof ViewGroup) {
                ViewGroup viewGroup = this.t;
                if (viewGroup == null || viewGroup.getParent() == null) {
                    z2 = false;
                } else {
                    this.p = true;
                }
                ((ViewGroup) parent2).removeView(this);
                if (z2) {
                    this.t.addView(this);
                    setLayoutParams(this.u);
                }
            }
        }
        s();
        new Handler(Looper.getMainLooper()).post(new Runnable() { // from class: com.github.rtoshiro.view.video.FullscreenVideoView.1
            @Override // java.lang.Runnable
            public void run() {
                if (!zIsPlaying || FullscreenVideoView.this.k == null) {
                    return;
                }
                FullscreenVideoView.this.h();
            }
        });
    }

    public void s() {
        if (this.z == -1 || this.y == -1 || this.m == null) {
            return;
        }
        new Handler(Looper.getMainLooper()).post(new Runnable() { // from class: com.github.rtoshiro.view.video.FullscreenVideoView.2
            @Override // java.lang.Runnable
            public void run() {
                int i;
                int i2;
                View view = (View) FullscreenVideoView.this.getParent();
                if (view != null) {
                    float f = FullscreenVideoView.this.y / FullscreenVideoView.this.z;
                    int width = view.getWidth();
                    int height = view.getHeight();
                    float f2 = width;
                    float f3 = height;
                    if (f > f2 / f3) {
                        i2 = (int) (f2 / f);
                        i = width;
                    } else {
                        i = (int) (f * f3);
                        i2 = height;
                    }
                    ViewGroup.LayoutParams layoutParams = FullscreenVideoView.this.m.getLayoutParams();
                    layoutParams.width = i;
                    layoutParams.height = i2;
                    FullscreenVideoView.this.m.setLayoutParams(layoutParams);
                    Log.d(FullscreenVideoView.f51a, "Resizing: initialMovieWidth: " + FullscreenVideoView.this.y + " - initialMovieHeight: " + FullscreenVideoView.this.z);
                    Log.d(FullscreenVideoView.f51a, "Resizing: screenWidth: " + width + " - screenHeight: " + height);
                }
            }
        });
    }

    public boolean t() {
        return this.w;
    }

    public void setShouldAutoplay(boolean z) {
        this.w = z;
    }

    @Deprecated
    public void u() {
        setFullscreen(!this.v);
    }

    public int getCurrentPosition() {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            return mediaPlayer.getCurrentPosition();
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public int getDuration() {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            return mediaPlayer.getDuration();
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public int getVideoHeight() {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            return mediaPlayer.getVideoHeight();
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public int getVideoWidth() {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            return mediaPlayer.getVideoWidth();
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public boolean v() {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            return mediaPlayer.isLooping();
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public boolean w() {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            return mediaPlayer.isPlaying();
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void i() {
        Log.d(f51a, "pause");
        if (this.k != null) {
            this.m.setVisibility(8);
            a(State.PAUSED);
            this.k.pause();
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void j() {
        Log.d(f51a, "reset");
        if (this.k != null) {
            a(State.IDLE);
            c();
            b();
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void h() {
        Log.d(f51a, "start");
        if (this.k != null) {
            this.m.setVisibility(0);
            a(State.STARTED);
            this.k.setOnCompletionListener(this);
            this.k.start();
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void k() {
        Log.d(f51a, "stop");
        if (this.k != null) {
            a(State.STOPPED);
            this.k.stop();
            this.k.release();
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public State getState() {
        return this.q;
    }

    public void a(int i) {
        Log.d(f51a, "seekTo = " + i);
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            if (mediaPlayer.getDuration() <= -1 || i > this.k.getDuration()) {
                return;
            }
            this.r = this.q;
            this.k.pause();
            this.k.seekTo(i);
            p();
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnCompletionListener(MediaPlayer.OnCompletionListener onCompletionListener) {
        if (this.k != null) {
            this.D = onCompletionListener;
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnErrorListener(MediaPlayer.OnErrorListener onErrorListener) {
        if (this.k != null) {
            this.A = onErrorListener;
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnBufferingUpdateListener(MediaPlayer.OnBufferingUpdateListener onBufferingUpdateListener) {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            mediaPlayer.setOnBufferingUpdateListener(onBufferingUpdateListener);
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnInfoListener(MediaPlayer.OnInfoListener onInfoListener) {
        if (this.k != null) {
            this.E = onInfoListener;
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnSeekCompleteListener(MediaPlayer.OnSeekCompleteListener onSeekCompleteListener) {
        if (this.k != null) {
            this.C = onSeekCompleteListener;
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnVideoSizeChangedListener(MediaPlayer.OnVideoSizeChangedListener onVideoSizeChangedListener) {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            mediaPlayer.setOnVideoSizeChangedListener(onVideoSizeChangedListener);
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnPreparedListener(MediaPlayer.OnPreparedListener onPreparedListener) {
        if (this.k != null) {
            this.B = onPreparedListener;
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setLooping(boolean z) {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            mediaPlayer.setLooping(z);
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setVolume(float f, float f2) {
        MediaPlayer mediaPlayer = this.k;
        if (mediaPlayer != null) {
            mediaPlayer.setVolume(f, f2);
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setVideoPath(String str) throws IOException {
        if (this.k != null) {
            if (this.q != State.IDLE) {
                throw new IllegalStateException("FullscreenVideoView Invalid State: " + this.q);
            }
            this.k.setDataSource(str);
            a(State.INITIALIZED);
            o();
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setVideoURI(Uri uri) throws IOException {
        if (this.k != null) {
            if (this.q != State.IDLE) {
                throw new IllegalStateException("FullscreenVideoView Invalid State: " + this.q);
            }
            this.k.setDataSource(this.j, uri);
            a(State.INITIALIZED);
            o();
            return;
        }
        throw new RuntimeException("Media Player is not initialized");
    }

    public void setOnProgressView(View view) {
        View view2 = this.s;
        if (view2 != null) {
            removeView(view2);
        }
        this.s = view;
        if (view != null) {
            addView(view);
        }
    }

    protected void a(State state) {
        this.q = state;
    }
}
