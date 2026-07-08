package com.elex.chatservice.danmu.view;

import android.app.Activity;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.os.Bundle;
import android.text.SpannableStringBuilder;
import android.text.Spanned;
import android.text.TextPaint;
import android.text.style.BackgroundColorSpan;
import android.text.style.ImageSpan;
import android.util.Log;
import android.view.View;
import android.widget.Button;
import androidx.core.internal.view.SupportMenu;
import com.elex.chatservice.danmu.R;
import com.elex.chatservice.danmu.controller.DrawHandler;
import com.elex.chatservice.danmu.controller.IDanmakuView;
import com.elex.chatservice.danmu.loader.ILoader;
import com.elex.chatservice.danmu.loader.IllegalDataException;
import com.elex.chatservice.danmu.loader.android.DanmakuLoaderFactory;
import com.elex.chatservice.danmu.model.BaseDanmaku;
import com.elex.chatservice.danmu.model.DanmakuTimer;
import com.elex.chatservice.danmu.model.IDanmakus;
import com.elex.chatservice.danmu.model.android.BaseCacheStuffer;
import com.elex.chatservice.danmu.model.android.DanmakuContext;
import com.elex.chatservice.danmu.model.android.Danmakus;
import com.elex.chatservice.danmu.model.android.SpannedCacheStuffer;
import com.elex.chatservice.danmu.parser.BaseDanmakuParser;
import com.elex.chatservice.danmu.parser.android.BiliDanmukuParser;
import com.elex.chatservice.danmu.util.IOUtils;
import com.elex.chatservice.danmu.util.SystemClock;
import java.io.IOException;
import java.io.InputStream;
import java.net.MalformedURLException;
import java.net.URL;
import java.util.HashMap;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: loaded from: classes3.dex */
public class DanmuActivity extends Activity implements View.OnClickListener {
    private Button mBtnHideDanmaku;
    private Button mBtnPauseDanmaku;
    private Button mBtnResumeDanmaku;
    private Button mBtnRotate;
    private Button mBtnSendDanmaku;
    private Button mBtnSendDanmakuTextAndImage;
    private Button mBtnSendDanmakus;
    private Button mBtnShowDanmaku;
    private DanmakuContext mContext;
    private IDanmakuView mDanmakuView;
    private View mMediaController;
    private BaseDanmakuParser mParser;
    private BaseCacheStuffer.Proxy mCacheStufferAdapter = new BaseCacheStuffer.Proxy() { // from class: com.elex.chatservice.danmu.view.DanmuActivity.1
        private Drawable mDrawable;

        @Override // com.elex.chatservice.danmu.model.android.BaseCacheStuffer.Proxy
        public void releaseResource(BaseDanmaku baseDanmaku) {
        }

        /* JADX WARN: Type inference failed for: r2v3, types: [com.elex.chatservice.danmu.view.DanmuActivity$1$1] */
        @Override // com.elex.chatservice.danmu.model.android.BaseCacheStuffer.Proxy
        public void prepareDrawing(final BaseDanmaku baseDanmaku, boolean z) {
            if (baseDanmaku.text instanceof Spanned) {
                new Thread() { // from class: com.elex.chatservice.danmu.view.DanmuActivity.1.1
                    @Override // java.lang.Thread, java.lang.Runnable
                    public void run() {
                        Drawable drawableCreateFromStream = AnonymousClass1.this.mDrawable;
                        if (drawableCreateFromStream == null) {
                            InputStream inputStream = null;
                            try {
                                try {
                                    inputStream = new URL("https://www.bilibili.com/favicon.ico").openConnection().getInputStream();
                                    drawableCreateFromStream = BitmapDrawable.createFromStream(inputStream, "bitmap");
                                    AnonymousClass1.this.mDrawable = drawableCreateFromStream;
                                } catch (MalformedURLException e) {
                                    e.printStackTrace();
                                } catch (IOException e2) {
                                    e2.printStackTrace();
                                }
                            } finally {
                                IOUtils.closeQuietly(inputStream);
                            }
                        }
                        if (drawableCreateFromStream != null) {
                            drawableCreateFromStream.setBounds(0, 0, 100, 100);
                            baseDanmaku.text = DanmuActivity.this.createSpannable(drawableCreateFromStream);
                            if (DanmuActivity.this.mDanmakuView != null) {
                                DanmuActivity.this.mDanmakuView.invalidateDanmaku(baseDanmaku, false);
                            }
                        }
                    }
                }.start();
            }
        }
    };
    Timer timer = new Timer();

    private static class BackgroundCacheStuffer extends SpannedCacheStuffer {
        final Paint paint = new Paint();

        @Override // com.elex.chatservice.danmu.model.android.SpannedCacheStuffer, com.elex.chatservice.danmu.model.android.SimpleTextCacheStuffer
        public void drawStroke(BaseDanmaku baseDanmaku, String str, Canvas canvas, float f, float f2, Paint paint) {
        }

        private BackgroundCacheStuffer() {
        }

        @Override // com.elex.chatservice.danmu.model.android.SpannedCacheStuffer, com.elex.chatservice.danmu.model.android.SimpleTextCacheStuffer, com.elex.chatservice.danmu.model.android.BaseCacheStuffer
        public void measure(BaseDanmaku baseDanmaku, TextPaint textPaint, boolean z) {
            baseDanmaku.padding = 10;
            super.measure(baseDanmaku, textPaint, z);
        }

        @Override // com.elex.chatservice.danmu.model.android.SimpleTextCacheStuffer
        public void drawBackground(BaseDanmaku baseDanmaku, Canvas canvas, float f, float f2) {
            this.paint.setColor(-2128269157);
            canvas.drawRect(f + 2.0f, f2 + 2.0f, (f + baseDanmaku.paintWidth) - 2.0f, (f2 + baseDanmaku.paintHeight) - 2.0f, this.paint);
        }
    }

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.danmu_activity);
        findViews();
    }

    private BaseDanmakuParser createParser(InputStream inputStream) {
        if (inputStream == null) {
            return new BaseDanmakuParser() { // from class: com.elex.chatservice.danmu.view.DanmuActivity.2
                /* JADX INFO: Access modifiers changed from: protected */
                @Override // com.elex.chatservice.danmu.parser.BaseDanmakuParser
                public Danmakus parse() {
                    return new Danmakus();
                }
            };
        }
        ILoader iLoaderCreate = DanmakuLoaderFactory.create(DanmakuLoaderFactory.TAG_BILI);
        if (iLoaderCreate != null) {
            try {
                iLoaderCreate.load(inputStream);
            } catch (IllegalDataException e) {
                e.printStackTrace();
            }
        }
        BiliDanmukuParser biliDanmukuParser = new BiliDanmukuParser();
        biliDanmukuParser.load(iLoaderCreate.getDataSource());
        return biliDanmukuParser;
    }

    private void findViews() {
        this.mMediaController = findViewById(R.id.media_controller);
        this.mBtnRotate = (Button) findViewById(R.id.rotate);
        this.mBtnHideDanmaku = (Button) findViewById(R.id.btn_hide);
        this.mBtnShowDanmaku = (Button) findViewById(R.id.btn_show);
        this.mBtnPauseDanmaku = (Button) findViewById(R.id.btn_pause);
        this.mBtnResumeDanmaku = (Button) findViewById(R.id.btn_resume);
        this.mBtnSendDanmaku = (Button) findViewById(R.id.btn_send);
        this.mBtnSendDanmakuTextAndImage = (Button) findViewById(R.id.btn_send_image_text);
        this.mBtnSendDanmakus = (Button) findViewById(R.id.btn_send_danmakus);
        this.mBtnRotate.setOnClickListener(this);
        this.mBtnHideDanmaku.setOnClickListener(this);
        this.mMediaController.setOnClickListener(this);
        this.mBtnShowDanmaku.setOnClickListener(this);
        this.mBtnPauseDanmaku.setOnClickListener(this);
        this.mBtnResumeDanmaku.setOnClickListener(this);
        this.mBtnSendDanmaku.setOnClickListener(this);
        this.mBtnSendDanmakuTextAndImage.setOnClickListener(this);
        this.mBtnSendDanmakus.setOnClickListener(this);
        HashMap map = new HashMap();
        map.put(1, 5);
        HashMap map2 = new HashMap();
        map2.put(1, true);
        map2.put(5, true);
        this.mDanmakuView = (IDanmakuView) findViewById(R.id.sv_danmaku);
        DanmakuContext danmakuContextCreate = DanmakuContext.create();
        this.mContext = danmakuContextCreate;
        danmakuContextCreate.setDanmakuStyle(2, 3.0f).setDuplicateMergingEnabled(false).setScrollSpeedFactor(1.2f).setScaleTextSize(1.2f).setCacheStuffer(new SpannedCacheStuffer(), this.mCacheStufferAdapter).setMaximumLines(map).preventOverlapping(map2);
        if (this.mDanmakuView != null) {
            this.mParser = createParser(getResources().openRawResource(R.raw.comments));
            this.mDanmakuView.setCallback(new DrawHandler.Callback() { // from class: com.elex.chatservice.danmu.view.DanmuActivity.3
                @Override // com.elex.chatservice.danmu.controller.DrawHandler.Callback
                public void danmakuShown(BaseDanmaku baseDanmaku) {
                }

                @Override // com.elex.chatservice.danmu.controller.DrawHandler.Callback
                public void drawingFinished() {
                }

                @Override // com.elex.chatservice.danmu.controller.DrawHandler.Callback
                public void updateTimer(DanmakuTimer danmakuTimer) {
                }

                @Override // com.elex.chatservice.danmu.controller.DrawHandler.Callback
                public void prepared() {
                    DanmuActivity.this.mDanmakuView.start();
                }
            });
            this.mDanmakuView.setOnDanmakuClickListener(new IDanmakuView.OnDanmakuClickListener() { // from class: com.elex.chatservice.danmu.view.DanmuActivity.4
                @Override // com.elex.chatservice.danmu.controller.IDanmakuView.OnDanmakuClickListener
                public boolean onDanmakuClick(IDanmakus iDanmakus) {
                    Log.d("DFM", "onDanmakuClick: danmakus size:" + iDanmakus.size());
                    BaseDanmaku baseDanmakuLast = iDanmakus.last();
                    if (baseDanmakuLast == null) {
                        return false;
                    }
                    Log.d("DFM", "onDanmakuClick: text of latest danmaku:" + ((Object) baseDanmakuLast.text));
                    return true;
                }

                @Override // com.elex.chatservice.danmu.controller.IDanmakuView.OnDanmakuClickListener
                public boolean onViewClick(IDanmakuView iDanmakuView) {
                    DanmuActivity.this.mMediaController.setVisibility(0);
                    return false;
                }
            });
            this.mDanmakuView.prepare(this.mParser, this.mContext);
            this.mDanmakuView.showFPS(true);
            this.mDanmakuView.enableDanmakuDrawingCache(true);
        }
    }

    @Override // android.app.Activity
    protected void onPause() {
        super.onPause();
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView == null || !iDanmakuView.isPrepared()) {
            return;
        }
        this.mDanmakuView.pause();
    }

    @Override // android.app.Activity
    protected void onResume() {
        super.onResume();
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView != null && iDanmakuView.isPrepared() && this.mDanmakuView.isPaused()) {
            this.mDanmakuView.resume();
        }
    }

    @Override // android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView != null) {
            iDanmakuView.release();
            this.mDanmakuView = null;
        }
    }

    @Override // android.app.Activity
    public void onBackPressed() {
        super.onBackPressed();
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView != null) {
            iDanmakuView.release();
            this.mDanmakuView = null;
        }
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        View view2 = this.mMediaController;
        if (view == view2) {
            view2.setVisibility(8);
        }
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView == null || !iDanmakuView.isPrepared()) {
            return;
        }
        if (view == this.mBtnRotate) {
            setRequestedOrientation(getRequestedOrientation() != 0 ? 0 : 1);
            return;
        }
        if (view == this.mBtnHideDanmaku) {
            this.mDanmakuView.hide();
            return;
        }
        if (view == this.mBtnShowDanmaku) {
            this.mDanmakuView.show();
            return;
        }
        if (view == this.mBtnPauseDanmaku) {
            this.mDanmakuView.pause();
            return;
        }
        if (view == this.mBtnResumeDanmaku) {
            this.mDanmakuView.resume();
            return;
        }
        if (view == this.mBtnSendDanmaku) {
            addDanmaku(false);
            return;
        }
        if (view == this.mBtnSendDanmakuTextAndImage) {
            addDanmaKuShowTextAndImage(false);
            return;
        }
        Button button = this.mBtnSendDanmakus;
        if (view == button) {
            Boolean bool = (Boolean) button.getTag();
            this.timer.cancel();
            if (bool == null || !bool.booleanValue()) {
                this.mBtnSendDanmakus.setText(R.string.cancel_sending_danmakus);
                Timer timer = new Timer();
                this.timer = timer;
                timer.schedule(new AsyncAddTask(), 0L, 1000L);
                this.mBtnSendDanmakus.setTag(true);
                return;
            }
            this.mBtnSendDanmakus.setText(R.string.send_danmakus);
            this.mBtnSendDanmakus.setTag(false);
        }
    }

    class AsyncAddTask extends TimerTask {
        AsyncAddTask() {
        }

        @Override // java.util.TimerTask, java.lang.Runnable
        public void run() {
            for (int i = 0; i < 20; i++) {
                DanmuActivity.this.addDanmaku(true);
                SystemClock.sleep(20L);
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void addDanmaku(boolean z) {
        BaseDanmaku baseDanmakuCreateDanmaku = this.mContext.mDanmakuFactory.createDanmaku(1);
        if (baseDanmakuCreateDanmaku == null || this.mDanmakuView == null) {
            return;
        }
        baseDanmakuCreateDanmaku.text = "这是一条弹幕" + System.nanoTime();
        baseDanmakuCreateDanmaku.padding = 5;
        baseDanmakuCreateDanmaku.priority = (byte) 0;
        baseDanmakuCreateDanmaku.isLive = z;
        baseDanmakuCreateDanmaku.setTime(this.mDanmakuView.getCurrentTime() + 1200);
        baseDanmakuCreateDanmaku.textSize = (this.mParser.getDisplayer().getDensity() - 0.6f) * 25.0f;
        baseDanmakuCreateDanmaku.textColor = SupportMenu.CATEGORY_MASK;
        baseDanmakuCreateDanmaku.textShadowColor = -1;
        baseDanmakuCreateDanmaku.borderColor = -16711936;
        this.mDanmakuView.addDanmaku(baseDanmakuCreateDanmaku);
    }

    private void addDanmaKuShowTextAndImage(boolean z) {
        BaseDanmaku baseDanmakuCreateDanmaku = this.mContext.mDanmakuFactory.createDanmaku(1);
        Drawable drawable = getResources().getDrawable(R.drawable.ic_launcher);
        drawable.setBounds(0, 0, 100, 100);
        baseDanmakuCreateDanmaku.text = createSpannable(drawable);
        baseDanmakuCreateDanmaku.padding = 5;
        baseDanmakuCreateDanmaku.priority = (byte) 1;
        baseDanmakuCreateDanmaku.isLive = z;
        baseDanmakuCreateDanmaku.setTime(this.mDanmakuView.getCurrentTime() + 1200);
        baseDanmakuCreateDanmaku.textSize = (this.mParser.getDisplayer().getDensity() - 0.6f) * 25.0f;
        baseDanmakuCreateDanmaku.textColor = SupportMenu.CATEGORY_MASK;
        baseDanmakuCreateDanmaku.textShadowColor = 0;
        baseDanmakuCreateDanmaku.underlineColor = -16711936;
        this.mDanmakuView.addDanmaku(baseDanmakuCreateDanmaku);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public SpannableStringBuilder createSpannable(Drawable drawable) {
        SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder("bitmap");
        spannableStringBuilder.setSpan(new ImageSpan(drawable), 0, 6, 17);
        spannableStringBuilder.append((CharSequence) "图文混排");
        spannableStringBuilder.setSpan(new BackgroundColorSpan(Color.parseColor("#8A2233B1")), 0, spannableStringBuilder.length(), 18);
        return spannableStringBuilder;
    }
}
