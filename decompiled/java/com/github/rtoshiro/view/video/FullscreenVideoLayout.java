package com.github.rtoshiro.view.video;

import android.content.Context;
import android.graphics.drawable.Drawable;
import android.media.MediaPlayer;
import android.os.Handler;
import android.util.AttributeSet;
import android.util.Log;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageButton;
import android.widget.RelativeLayout;
import android.widget.SeekBar;
import android.widget.TextView;
import androidx.core.content.ContextCompat;
import com.github.rtoshiro.view.video.FullscreenVideoView;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.c;
import java.util.Locale;

/* JADX INFO: loaded from: classes3.dex */
public class FullscreenVideoLayout extends FullscreenVideoView implements MediaPlayer.OnPreparedListener, View.OnClickListener, View.OnTouchListener, SeekBar.OnSeekBarChangeListener {
    private static final String F = "FullscreenVideoLayout";
    protected static final Handler h = new Handler();
    private a G;

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    protected View f49a;
    protected SeekBar b;
    protected ImageButton c;
    protected ImageButton d;
    protected TextView e;
    protected TextView f;
    protected View.OnTouchListener g;
    protected Runnable i;

    public interface a {
        void a();

        void a(FullscreenVideoView.State state);

        void a(boolean z);
    }

    public FullscreenVideoLayout(Context context) {
        super(context);
        this.i = new Runnable() { // from class: com.github.rtoshiro.view.video.FullscreenVideoLayout.1
            @Override // java.lang.Runnable
            public void run() {
                FullscreenVideoLayout.this.f();
                FullscreenVideoLayout.h.postDelayed(this, 200L);
            }
        };
    }

    public FullscreenVideoLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.i = new Runnable() { // from class: com.github.rtoshiro.view.video.FullscreenVideoLayout.1
            @Override // java.lang.Runnable
            public void run() {
                FullscreenVideoLayout.this.f();
                FullscreenVideoLayout.h.postDelayed(this, 200L);
            }
        };
    }

    public FullscreenVideoLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.i = new Runnable() { // from class: com.github.rtoshiro.view.video.FullscreenVideoLayout.1
            @Override // java.lang.Runnable
            public void run() {
                FullscreenVideoLayout.this.f();
                FullscreenVideoLayout.h.postDelayed(this, 200L);
            }
        };
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    protected void a() {
        Log.d(F, "init");
        super.a();
        if (isInEditMode()) {
            return;
        }
        super.setOnTouchListener(this);
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    protected void b() {
        super.b();
        if (this.f49a == null) {
            this.f49a = ((LayoutInflater) this.j.getSystemService("layout_inflater")).inflate(R.layout.item_view_videocontrols, (ViewGroup) this, false);
        }
        if (this.f49a != null) {
            RelativeLayout.LayoutParams layoutParams = new RelativeLayout.LayoutParams(-1, -2);
            layoutParams.addRule(12);
            addView(this.f49a, layoutParams);
            this.b = (SeekBar) this.f49a.findViewById(R.id.vcv_seekbar);
            this.d = (ImageButton) this.f49a.findViewById(R.id.vcv_img_fullscreen);
            this.c = (ImageButton) this.f49a.findViewById(R.id.vcv_img_play);
            this.e = (TextView) this.f49a.findViewById(R.id.vcv_txt_total);
            this.f = (TextView) this.f49a.findViewById(R.id.vcv_txt_elapsed);
        }
        ImageButton imageButton = this.c;
        if (imageButton != null) {
            imageButton.setOnClickListener(this);
        }
        ImageButton imageButton2 = this.d;
        if (imageButton2 != null) {
            imageButton2.setVisibility(c.i() ? 4 : 0);
            this.d.setOnClickListener(this);
        }
        SeekBar seekBar = this.b;
        if (seekBar != null) {
            seekBar.setOnSeekBarChangeListener(this);
        }
        View view = this.f49a;
        if (view != null) {
            view.setVisibility(4);
        }
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    protected void c() {
        super.c();
        View view = this.f49a;
        if (view != null) {
            removeView(view);
        }
    }

    protected void d() {
        Log.d(F, "startCounter");
        h.postDelayed(this.i, 200L);
    }

    protected void e() {
        Log.d(F, "stopCounter");
        h.removeCallbacks(this.i);
    }

    protected void f() {
        if (this.f == null) {
            return;
        }
        int currentPosition = getCurrentPosition();
        if (currentPosition > 0 && currentPosition < getDuration()) {
            this.b.setProgress(currentPosition);
            int iRound = Math.round(currentPosition / 1000.0f);
            long j = iRound % 60;
            long j2 = (iRound / 60) % 60;
            long j3 = (iRound / 3600) % 24;
            if (j3 > 0) {
                this.f.setText(String.format(Locale.US, "%d:%02d:%02d", Long.valueOf(j3), Long.valueOf(j2), Long.valueOf(j)));
            } else {
                this.f.setText(String.format(Locale.US, "%02d:%02d", Long.valueOf(j2), Long.valueOf(j)));
            }
        }
        if (this.G == null || this.q != FullscreenVideoView.State.STARTED) {
            return;
        }
        this.G.a(this.q);
    }

    @Override // android.view.View
    public void setOnTouchListener(View.OnTouchListener onTouchListener) {
        this.g = onTouchListener;
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView, android.media.MediaPlayer.OnCompletionListener
    public void onCompletion(MediaPlayer mediaPlayer) {
        Log.d(F, "onCompletion");
        super.onCompletion(mediaPlayer);
        e();
        l();
        if (this.q != FullscreenVideoView.State.ERROR) {
            f();
        }
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView, android.media.MediaPlayer.OnErrorListener
    public boolean onError(MediaPlayer mediaPlayer, int i, int i2) {
        setFullscreen(false);
        a aVar = this.G;
        if (aVar != null) {
            aVar.a(false);
        }
        boolean zOnError = super.onError(mediaPlayer, i, i2);
        e();
        l();
        a aVar2 = this.G;
        if (aVar2 != null) {
            aVar2.a();
        }
        return zOnError;
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView, android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        super.onDetachedFromWindow();
        if (getCurrentState() == FullscreenVideoView.State.END) {
            Log.d(F, "onDetachedFromWindow END");
            e();
        }
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    protected void g() {
        int duration;
        Log.d(F, "tryToPrepare");
        super.g();
        if (getCurrentState() == FullscreenVideoView.State.PREPARED || getCurrentState() == FullscreenVideoView.State.STARTED) {
            if (this.f != null && this.e != null && (duration = getDuration()) > 0) {
                this.b.setMax(duration);
                this.b.setProgress(0);
                int i = duration / 1000;
                long j = i % 60;
                long j2 = (i / 60) % 60;
                long j3 = (i / 3600) % 24;
                if (j3 > 0) {
                    this.f.setText("00:00:00");
                    this.e.setText(String.format(Locale.US, "%d:%02d:%02d", Long.valueOf(j3), Long.valueOf(j2), Long.valueOf(j)));
                } else {
                    this.f.setText("00:00");
                    this.e.setText(String.format(Locale.US, "%02d:%02d", Long.valueOf(j2), Long.valueOf(j)));
                }
            }
            View view = this.f49a;
            if (view != null) {
                view.setVisibility(8);
            }
        }
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    public void h() {
        Log.d(F, "start");
        if (w()) {
            return;
        }
        super.h();
        d();
        l();
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    public void i() {
        Log.d(F, "pause");
        if (w()) {
            e();
            super.i();
            l();
        }
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    public void j() {
        Log.d(F, "reset");
        super.j();
        e();
        l();
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    public void k() {
        Log.d(F, "stop");
        super.k();
        e();
        l();
    }

    protected void l() {
        Drawable drawable;
        if (this.c == null) {
            return;
        }
        if (getCurrentState() == FullscreenVideoView.State.STARTED) {
            drawable = ContextCompat.getDrawable(this.j, R.drawable.gl_ls_icon_end_pause_normal);
        } else {
            drawable = ContextCompat.getDrawable(this.j, R.drawable.gl_ls_icon_end_play_normal);
        }
        this.c.setBackgroundDrawable(drawable);
    }

    public void m() {
        Log.d(F, "hideControls");
        View view = this.f49a;
        if (view != null) {
            view.setVisibility(4);
        }
    }

    public void n() {
        Log.d(F, "showControls");
        View view = this.f49a;
        if (view != null) {
            view.setVisibility(0);
        }
    }

    @Override // android.view.View.OnTouchListener
    public boolean onTouch(View view, MotionEvent motionEvent) {
        if (motionEvent.getAction() == 0 && this.f49a != null && this.q != FullscreenVideoView.State.IDLE && this.q != FullscreenVideoView.State.INITIALIZED && this.q != FullscreenVideoView.State.PREPARING) {
            if (this.f49a.getVisibility() == 0) {
                m();
            } else {
                n();
            }
        }
        View.OnTouchListener onTouchListener = this.g;
        if (onTouchListener != null) {
            return onTouchListener.onTouch(this, motionEvent);
        }
        return false;
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == R.id.vcv_img_play) {
            if (w()) {
                i();
                return;
            } else {
                h();
                return;
            }
        }
        setFullscreen(!r());
        a aVar = this.G;
        if (aVar != null) {
            aVar.a(r());
        }
    }

    @Override // android.widget.SeekBar.OnSeekBarChangeListener
    public void onProgressChanged(SeekBar seekBar, int i, boolean z) {
        Log.d(F, "onProgressChanged " + i);
    }

    @Override // android.widget.SeekBar.OnSeekBarChangeListener
    public void onStartTrackingTouch(SeekBar seekBar) {
        e();
        Log.d(F, "onStartTrackingTouch");
    }

    @Override // android.widget.SeekBar.OnSeekBarChangeListener
    public void onStopTrackingTouch(SeekBar seekBar) {
        a(seekBar.getProgress());
        Log.d(F, "onStopTrackingTouch");
    }

    @Override // com.github.rtoshiro.view.video.FullscreenVideoView
    protected void a(FullscreenVideoView.State state) {
        super.a(state);
        a aVar = this.G;
        if (aVar != null) {
            aVar.a(state);
        }
    }

    public void setOnFullScreenListener(a aVar) {
        this.G = aVar;
    }
}
