package com.elex.chatservice.view.danmu;

import android.app.Activity;
import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.text.SpannableStringBuilder;
import android.text.Spanned;
import android.text.TextPaint;
import android.text.style.BackgroundColorSpan;
import android.text.style.ImageSpan;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewTreeObserver;
import android.view.WindowManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import androidx.core.internal.view.SupportMenu;
import com.elex.chatservice.controller.DanmuManager;
import com.elex.chatservice.danmu.R;
import com.elex.chatservice.danmu.controller.DrawHandler;
import com.elex.chatservice.danmu.controller.IDanmakuView;
import com.elex.chatservice.danmu.loader.ILoader;
import com.elex.chatservice.danmu.loader.IllegalDataException;
import com.elex.chatservice.danmu.loader.android.DanmakuLoaderFactory;
import com.elex.chatservice.danmu.model.BaseDanmaku;
import com.elex.chatservice.danmu.model.DanmakuTimer;
import com.elex.chatservice.danmu.model.android.BaseCacheStuffer;
import com.elex.chatservice.danmu.model.android.DanmakuContext;
import com.elex.chatservice.danmu.model.android.Danmakus;
import com.elex.chatservice.danmu.model.android.SpannedCacheStuffer;
import com.elex.chatservice.danmu.parser.BaseDanmakuParser;
import com.elex.chatservice.danmu.parser.android.BiliDanmukuParser;
import com.elex.chatservice.danmu.util.IOUtils;
import com.elex.chatservice.danmu.util.SystemClock;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.DanmuInfo;
import com.elex.chatservice.model.DragonDanmuParser;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ScaleUtil;
import java.io.IOException;
import java.io.InputStream;
import java.net.MalformedURLException;
import java.net.URL;
import java.util.HashMap;
import java.util.Timer;
import java.util.TimerTask;

/* JADX INFO: loaded from: classes3.dex */
public class GameDamuView extends RelativeLayout {
    private static final int sendButtonBaseHeight = 50;
    private static final int sendButtonBaseWidth = 51;
    private Activity activity;
    private boolean adjustSizeCompleted;
    public WindowManager.LayoutParams danmuWindowParams;
    private LinearLayout danmu_bottom_layout;
    private EditText danmu_edittext;
    private DanmuMenuPanel danmu_menu_panel;
    private BaseCacheStuffer.Proxy mCacheStufferAdapter;
    private DanmakuContext mContext;
    private IDanmakuView mDanmakuView;
    private BaseDanmakuParser mParser;
    private Button sendDanmuBtn;
    Timer timer;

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

    private BaseDanmakuParser createParser(InputStream inputStream) {
        if (inputStream == null) {
            return new BaseDanmakuParser() { // from class: com.elex.chatservice.view.danmu.GameDamuView.2
                /* JADX INFO: Access modifiers changed from: protected */
                @Override // com.elex.chatservice.danmu.parser.BaseDanmakuParser
                public Danmakus parse() {
                    return new Danmakus();
                }
            };
        }
        ILoader iLoaderCreate = DanmakuLoaderFactory.create(DanmakuLoaderFactory.TAG_BILI);
        try {
            iLoaderCreate.load(inputStream);
        } catch (IllegalDataException e) {
            e.printStackTrace();
        }
        BiliDanmukuParser biliDanmukuParser = new BiliDanmukuParser();
        biliDanmukuParser.load(iLoaderCreate.getDataSource());
        return biliDanmukuParser;
    }

    private BaseDanmakuParser createParser(IDanmakuView iDanmakuView, Context context) {
        return new DragonDanmuParser(iDanmakuView, context);
    }

    class AsyncAddTask extends TimerTask {
        AsyncAddTask() {
        }

        @Override // java.util.TimerTask, java.lang.Runnable
        public void run() {
            for (int i = 0; i < 20; i++) {
                GameDamuView.this.addDanmaku(true);
                SystemClock.sleep(20L);
            }
        }
    }

    public void addDanmu(DanmuInfo danmuInfo) {
        BaseDanmaku baseDanmakuCreateDanmaku;
        IDanmakuView iDanmakuView;
        if (this.mDanmakuView == null || (baseDanmakuCreateDanmaku = this.mContext.mDanmakuFactory.createDanmaku(1)) == null || danmuInfo == null || (iDanmakuView = this.mDanmakuView) == null) {
            return;
        }
        baseDanmakuCreateDanmaku.setTime(iDanmakuView.getCurrentTime() + 1000);
        baseDanmakuCreateDanmaku.textSize = ScaleUtil.sp2px(this.activity, 18.0f);
        baseDanmakuCreateDanmaku.textColor = danmuInfo.getColor();
        baseDanmakuCreateDanmaku.text = danmuInfo.getText();
        baseDanmakuCreateDanmaku.priority = (byte) 1;
        baseDanmakuCreateDanmaku.padding = ScaleUtil.dip2px(this.activity, 5.0f);
        baseDanmakuCreateDanmaku.isLive = true;
        if (danmuInfo.isSelf()) {
            baseDanmakuCreateDanmaku.borderColor = -16711936;
        }
        this.mDanmakuView.addDanmaku(baseDanmakuCreateDanmaku);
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

    private void findViews() {
        DanmuMenuPanel danmuMenuPanel = (DanmuMenuPanel) findViewById(com.elex.chatservice.R.id.danmu_menu_panel);
        this.danmu_menu_panel = danmuMenuPanel;
        danmuMenuPanel.initDanmuMenu(this.activity);
        LinearLayout linearLayout = (LinearLayout) findViewById(com.elex.chatservice.R.id.danmu_bottom_layout);
        this.danmu_bottom_layout = linearLayout;
        linearLayout.setVisibility(8);
        this.sendDanmuBtn = (Button) findViewById(com.elex.chatservice.R.id.sendDanmuBtn);
        this.danmu_edittext = (EditText) findViewById(com.elex.chatservice.R.id.danmu_edittext);
        this.sendDanmuBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.danmu.GameDamuView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                WebSocketManager.getInstance().sendDanmuMsg(GameDamuView.this.danmu_edittext.getText().toString(), DanmuManager.danmuFgColorIndex, TimeManager.getInstance().getCurrentLocalTime());
                GameDamuView.this.danmu_edittext.setText("");
            }
        });
        setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.danmu.GameDamuView.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                DanmuManager.getInstance().hideDanmuInput();
            }
        });
        HashMap map = new HashMap();
        map.put(1, 10);
        HashMap map2 = new HashMap();
        map2.put(1, true);
        map2.put(5, true);
        this.mDanmakuView = (IDanmakuView) findViewById(com.elex.chatservice.R.id.sv_danmaku);
        if (this.mContext == null) {
            this.mContext = DanmakuContext.create();
        }
        this.mContext.setDanmakuStyle(2, 3.0f).setDuplicateMergingEnabled(false).setScrollSpeedFactor(1.2f).setScaleTextSize(1.2f).setCacheStuffer(new SpannedCacheStuffer(), this.mCacheStufferAdapter).setMaximumLines(map).preventOverlapping(map2);
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView != null) {
            this.mParser = createParser(iDanmakuView, this.activity);
            this.mDanmakuView.setCallback(new DrawHandler.Callback() { // from class: com.elex.chatservice.view.danmu.GameDamuView.5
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
                    GameDamuView.this.mDanmakuView.start();
                }
            });
            this.mDanmakuView.setDrawingThreadType(1);
            this.mDanmakuView.prepare(this.mParser, this.mContext);
            this.mDanmakuView.showFPS(false);
            this.mDanmakuView.enableDanmakuDrawingCache(false);
        }
    }

    public void showSoftKeyBoard() {
        this.danmu_bottom_layout.setVisibility(0);
        if (this.danmuWindowParams != null) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
            this.danmuWindowParams.flags = 32;
        }
    }

    public void hideSoftKeyboard() {
        this.danmu_bottom_layout.setVisibility(8);
        if (this.danmuWindowParams != null) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
            this.danmuWindowParams.flags = 56;
        }
    }

    public GameDamuView(Activity activity) {
        super(activity);
        this.adjustSizeCompleted = false;
        this.mCacheStufferAdapter = new BaseCacheStuffer.Proxy() { // from class: com.elex.chatservice.view.danmu.GameDamuView.1
            private Drawable mDrawable;

            @Override // com.elex.chatservice.danmu.model.android.BaseCacheStuffer.Proxy
            public void releaseResource(BaseDanmaku baseDanmaku) {
            }

            /* JADX WARN: Type inference failed for: r2v3, types: [com.elex.chatservice.view.danmu.GameDamuView$1$1] */
            @Override // com.elex.chatservice.danmu.model.android.BaseCacheStuffer.Proxy
            public void prepareDrawing(final BaseDanmaku baseDanmaku, boolean z) {
                if (baseDanmaku.text instanceof Spanned) {
                    new Thread() { // from class: com.elex.chatservice.view.danmu.GameDamuView.1.1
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
                                baseDanmaku.text = GameDamuView.this.createSpannable(drawableCreateFromStream);
                                if (GameDamuView.this.mDanmakuView != null) {
                                    GameDamuView.this.mDanmakuView.invalidateDanmaku(baseDanmaku, false);
                                }
                            }
                        }
                    }.start();
                }
            }
        };
        this.timer = new Timer();
        this.activity = activity;
        initView();
    }

    public GameDamuView(Activity activity, DanmakuContext danmakuContext) {
        super(activity);
        this.adjustSizeCompleted = false;
        this.mCacheStufferAdapter = new BaseCacheStuffer.Proxy() { // from class: com.elex.chatservice.view.danmu.GameDamuView.1
            private Drawable mDrawable;

            @Override // com.elex.chatservice.danmu.model.android.BaseCacheStuffer.Proxy
            public void releaseResource(BaseDanmaku baseDanmaku) {
            }

            /* JADX WARN: Type inference failed for: r2v3, types: [com.elex.chatservice.view.danmu.GameDamuView$1$1] */
            @Override // com.elex.chatservice.danmu.model.android.BaseCacheStuffer.Proxy
            public void prepareDrawing(final BaseDanmaku baseDanmaku, boolean z) {
                if (baseDanmaku.text instanceof Spanned) {
                    new Thread() { // from class: com.elex.chatservice.view.danmu.GameDamuView.1.1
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
                                baseDanmaku.text = GameDamuView.this.createSpannable(drawableCreateFromStream);
                                if (GameDamuView.this.mDanmakuView != null) {
                                    GameDamuView.this.mDanmakuView.invalidateDanmaku(baseDanmaku, false);
                                }
                            }
                        }
                    }.start();
                }
            }
        };
        this.timer = new Timer();
        this.activity = activity;
        this.mContext = danmakuContext;
        initView();
    }

    private void initView() {
        LayoutInflater.from(this.activity).inflate(com.elex.chatservice.R.layout.game_danmu_view, this);
        WindowManager.LayoutParams layoutParams = new WindowManager.LayoutParams();
        this.danmuWindowParams = layoutParams;
        layoutParams.type = 1000;
        this.danmuWindowParams.format = 1;
        this.danmuWindowParams.y = ScaleUtil.dip2px(this.activity, 20.0f);
        this.danmuWindowParams.flags = 56;
        this.danmuWindowParams.width = -1;
        this.danmuWindowParams.height = -1;
        this.danmuWindowParams.softInputMode = 18;
        findViews();
        getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.danmu.GameDamuView.6
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                GameDamuView.this.adjustHeight();
            }
        });
    }

    public double getScreenCorrectionFactor() {
        return getResources().getDisplayMetrics().densityDpi >= 480 ? 0.8d : 1.0d;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void adjustHeight() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (!ConfigManager.getInstance().scaleFontandUI) {
            if (this.sendDanmuBtn.getWidth() == 0 || this.adjustSizeCompleted) {
                return;
            }
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.adjustSizeCompleted || this.sendDanmuBtn.getWidth() == 0 || ConfigManager.scaleRatioButton <= 0.0d) {
            return;
        }
        RelativeLayout.LayoutParams layoutParams = (RelativeLayout.LayoutParams) this.sendDanmuBtn.getLayoutParams();
        layoutParams.width = (int) (ConfigManager.scaleRatioButton * 51.0d);
        layoutParams.height = (int) (ConfigManager.scaleRatioButton * 50.0d);
        this.sendDanmuBtn.setLayoutParams(layoutParams);
        RelativeLayout.LayoutParams layoutParams2 = (RelativeLayout.LayoutParams) this.danmu_edittext.getLayoutParams();
        layoutParams2.height = (int) (ConfigManager.scaleRatioButton * 50.0d);
        this.danmu_edittext.setLayoutParams(layoutParams2);
        ScaleUtil.adjustTextSize(this.danmu_edittext, ConfigManager.scaleRatio);
        this.adjustSizeCompleted = true;
    }

    public void hideDanmu() {
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView != null) {
            iDanmakuView.hide();
        }
    }

    public void showDanmu() {
        IDanmakuView iDanmakuView = this.mDanmakuView;
        if (iDanmakuView != null) {
            iDanmakuView.show();
        }
    }
}
