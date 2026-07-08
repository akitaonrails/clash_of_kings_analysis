package org.cocos2dx.lib;

import android.content.Context;
import android.opengl.GLSurfaceView;
import android.os.Handler;
import android.os.Looper;
import android.os.Message;
import android.util.AttributeSet;
import android.util.Log;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.inputmethod.InputMethodManager;
import android.widget.FrameLayout;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import java.lang.ref.WeakReference;

/* JADX INFO: loaded from: classes7.dex */
public class Cocos2dxGLSurfaceView extends GLSurfaceView {
    private static final int HANDLER_CLOSE_IME_KEYBOARD = 3;
    private static final int HANDLER_OPEN_IME_KEYBOARD = 2;
    private static final String TAG = "Cocos2dxGLSurfaceView";
    private static Cocos2dxGLSurfaceView mCocos2dxGLSurfaceView;
    private static Cocos2dxTextInputWraper sCocos2dxTextInputWraper;
    private static Handler sHandler;
    private Cocos2dxEditText mCocos2dxEditText;
    private Cocos2dxRenderer mCocos2dxRenderer;

    public Cocos2dxGLSurfaceView(Context context) {
        super(context);
        initView();
    }

    public Cocos2dxGLSurfaceView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        initView();
    }

    protected void initView() {
        setEGLContextClientVersion(2);
        setFocusableInTouchMode(true);
        setPreserveEGLContextOnPause(true);
        mCocos2dxGLSurfaceView = this;
        sCocos2dxTextInputWraper = new Cocos2dxTextInputWraper(this);
        sHandler = new Cocos2dxHandler(Looper.getMainLooper(), this);
    }

    private static class Cocos2dxHandler extends Handler {
        private final WeakReference<Cocos2dxGLSurfaceView> outer;

        public Cocos2dxHandler(Looper looper, Cocos2dxGLSurfaceView cocos2dxGLSurfaceView) {
            super(looper);
            this.outer = new WeakReference<>(cocos2dxGLSurfaceView);
        }

        @Override // android.os.Handler
        public void handleMessage(Message message) {
            Cocos2dxGLSurfaceView cocos2dxGLSurfaceView = this.outer.get();
            if (cocos2dxGLSurfaceView == null) {
                return;
            }
            int i = message.what;
            if (i != 2) {
                if (i == 3 && cocos2dxGLSurfaceView.mCocos2dxEditText != null) {
                    cocos2dxGLSurfaceView.mCocos2dxEditText.removeTextChangedListener(Cocos2dxGLSurfaceView.sCocos2dxTextInputWraper);
                    ((InputMethodManager) Cocos2dxGLSurfaceView.mCocos2dxGLSurfaceView.getContext().getSystemService("input_method")).hideSoftInputFromWindow(cocos2dxGLSurfaceView.mCocos2dxEditText.getWindowToken(), 0);
                    cocos2dxGLSurfaceView.requestFocus();
                    Log.d("GLSurfaceView", "HideSoftInput");
                    return;
                }
                return;
            }
            if (cocos2dxGLSurfaceView.mCocos2dxEditText == null || !cocos2dxGLSurfaceView.mCocos2dxEditText.requestFocus()) {
                return;
            }
            cocos2dxGLSurfaceView.mCocos2dxEditText.removeTextChangedListener(Cocos2dxGLSurfaceView.sCocos2dxTextInputWraper);
            cocos2dxGLSurfaceView.mCocos2dxEditText.setText("");
            String str = (String) message.obj;
            cocos2dxGLSurfaceView.mCocos2dxEditText.append(str);
            Cocos2dxGLSurfaceView.sCocos2dxTextInputWraper.setOriginText(str);
            cocos2dxGLSurfaceView.mCocos2dxEditText.addTextChangedListener(Cocos2dxGLSurfaceView.sCocos2dxTextInputWraper);
            ((InputMethodManager) Cocos2dxGLSurfaceView.mCocos2dxGLSurfaceView.getContext().getSystemService("input_method")).showSoftInput(cocos2dxGLSurfaceView.mCocos2dxEditText, 0);
            Log.d("GLSurfaceView", "showSoftInput");
        }
    }

    public static Cocos2dxGLSurfaceView getInstance() {
        return mCocos2dxGLSurfaceView;
    }

    public static void queueAccelerometer(final float f, final float f2, final float f3, final long j) {
        mCocos2dxGLSurfaceView.queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                Cocos2dxAccelerometer.onSensorChanged(f, f2, f3, j);
            }
        });
    }

    public void setCocos2dxRenderer(Cocos2dxRenderer cocos2dxRenderer) {
        this.mCocos2dxRenderer = cocos2dxRenderer;
        setRenderer(cocos2dxRenderer);
    }

    private String getContentText() {
        return this.mCocos2dxRenderer.getContentText();
    }

    public Cocos2dxEditText getCocos2dxEditText() {
        return this.mCocos2dxEditText;
    }

    public void setCocos2dxEditText(Cocos2dxEditText cocos2dxEditText) {
        Cocos2dxTextInputWraper cocos2dxTextInputWraper;
        this.mCocos2dxEditText = cocos2dxEditText;
        if (cocos2dxEditText == null || (cocos2dxTextInputWraper = sCocos2dxTextInputWraper) == null) {
            return;
        }
        cocos2dxEditText.setOnEditorActionListener(cocos2dxTextInputWraper);
        this.mCocos2dxEditText.setCocos2dxGLSurfaceView(this);
        requestFocus();
    }

    @Override // android.opengl.GLSurfaceView
    public void onResume() {
        super.onResume();
        setRenderMode(1);
        queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda4
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2535lambda$onResume$1$orgcocos2dxlibCocos2dxGLSurfaceView();
            }
        });
    }

    /* JADX INFO: renamed from: lambda$onResume$1$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2535lambda$onResume$1$orgcocos2dxlibCocos2dxGLSurfaceView() {
        System.out.println("onResume ChatServiceController.isNativeShowing = " + ChatServiceController.isNativeShowing);
        if (!ChatServiceController.isNativeShowing) {
            this.mCocos2dxRenderer.handleOnResume();
            System.out.println("ChatServiceController.isNativeShowing = 00000");
        }
        if (ChatServiceController.isNativeShowing) {
            ChatServiceController.isNativeShowing = false;
            ChatServiceController.setCurrentActivity(null);
            if (ChatServiceController.getCurrentChannelType() == 1 && UserManager.getInstance().getCurrentUser() != null && UserManager.getInstance().getCurrentUser().allianceId.equals("")) {
                ChatServiceController.setCurrentChannelType(0);
            }
            JniController.getInstance().excuteJNIVoidMethod("onResume", new Object[]{Integer.valueOf(ChatServiceController.getCurrentChannelType())});
            if (MyActionBarActivity.isReturnFromScreenLock) {
                MyActionBarActivity.isReturnFromScreenLock = false;
                handle2dxResume();
            } else {
                this.mCocos2dxRenderer.startAnimation();
            }
        }
    }

    public void handle2dxResume() {
        System.out.println("Cocos2dxGLSurfaceView handle2dxResume()");
        this.mCocos2dxRenderer.handleOnResume();
    }

    public void handle2dxPause() {
        System.out.println("Cocos2dxGLSurfaceView handle2dxPause()");
        this.mCocos2dxRenderer.handleOnPause();
    }

    @Override // android.opengl.GLSurfaceView
    public void onPause() {
        queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda3
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2534lambda$onPause$2$orgcocos2dxlibCocos2dxGLSurfaceView();
            }
        });
        setRenderMode(0);
    }

    /* JADX INFO: renamed from: lambda$onPause$2$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2534lambda$onPause$2$orgcocos2dxlibCocos2dxGLSurfaceView() {
        System.out.println("ChatServiceController.isNativeShowing = " + ChatServiceController.isNativeShowing);
        if (ChatServiceController.isNativeShowing) {
            this.mCocos2dxRenderer.stopAnimation();
        } else {
            this.mCocos2dxRenderer.handleOnPause();
        }
    }

    @Override // android.view.View
    public boolean onTouchEvent(MotionEvent motionEvent) {
        int pointerCount = motionEvent.getPointerCount();
        final int[] iArr = new int[pointerCount];
        final float[] fArr = new float[pointerCount];
        final float[] fArr2 = new float[pointerCount];
        for (int i = 0; i < pointerCount; i++) {
            iArr[i] = motionEvent.getPointerId(i);
            fArr[i] = motionEvent.getX(i);
            fArr2[i] = motionEvent.getY(i);
        }
        int action = motionEvent.getAction() & 255;
        if (action == 0) {
            final int pointerId = motionEvent.getPointerId(0);
            final float f = fArr[0];
            final float f2 = fArr2[0];
            queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda8
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m2537lambda$onTouchEvent$4$orgcocos2dxlibCocos2dxGLSurfaceView(pointerId, f, f2);
                }
            });
        } else if (action == 1) {
            final int pointerId2 = motionEvent.getPointerId(0);
            final float f3 = fArr[0];
            final float f4 = fArr2[0];
            queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda11
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m2540lambda$onTouchEvent$7$orgcocos2dxlibCocos2dxGLSurfaceView(pointerId2, f3, f4);
                }
            });
        } else if (action == 2) {
            queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda9
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m2538lambda$onTouchEvent$5$orgcocos2dxlibCocos2dxGLSurfaceView(iArr, fArr, fArr2);
                }
            });
        } else if (action == 3) {
            queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda1
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m2541lambda$onTouchEvent$8$orgcocos2dxlibCocos2dxGLSurfaceView(iArr, fArr, fArr2);
                }
            });
        } else if (action == 5) {
            int action2 = motionEvent.getAction() >> 8;
            final int pointerId3 = motionEvent.getPointerId(action2);
            final float x = motionEvent.getX(action2);
            final float y = motionEvent.getY(action2);
            queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda7
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m2536lambda$onTouchEvent$3$orgcocos2dxlibCocos2dxGLSurfaceView(pointerId3, x, y);
                }
            });
        } else if (action == 6) {
            int action3 = motionEvent.getAction() >> 8;
            final int pointerId4 = motionEvent.getPointerId(action3);
            final float x2 = motionEvent.getX(action3);
            final float y2 = motionEvent.getY(action3);
            queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda10
                @Override // java.lang.Runnable
                public final void run() {
                    this.f$0.m2539lambda$onTouchEvent$6$orgcocos2dxlibCocos2dxGLSurfaceView(pointerId4, x2, y2);
                }
            });
        }
        return true;
    }

    /* JADX INFO: renamed from: lambda$onTouchEvent$3$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2536lambda$onTouchEvent$3$orgcocos2dxlibCocos2dxGLSurfaceView(int i, float f, float f2) {
        this.mCocos2dxRenderer.handleActionDown(i, f, f2);
    }

    /* JADX INFO: renamed from: lambda$onTouchEvent$4$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2537lambda$onTouchEvent$4$orgcocos2dxlibCocos2dxGLSurfaceView(int i, float f, float f2) {
        this.mCocos2dxRenderer.handleActionDown(i, f, f2);
    }

    /* JADX INFO: renamed from: lambda$onTouchEvent$5$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2538lambda$onTouchEvent$5$orgcocos2dxlibCocos2dxGLSurfaceView(int[] iArr, float[] fArr, float[] fArr2) {
        this.mCocos2dxRenderer.handleActionMove(iArr, fArr, fArr2);
    }

    /* JADX INFO: renamed from: lambda$onTouchEvent$6$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2539lambda$onTouchEvent$6$orgcocos2dxlibCocos2dxGLSurfaceView(int i, float f, float f2) {
        this.mCocos2dxRenderer.handleActionUp(i, f, f2);
    }

    /* JADX INFO: renamed from: lambda$onTouchEvent$7$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2540lambda$onTouchEvent$7$orgcocos2dxlibCocos2dxGLSurfaceView(int i, float f, float f2) {
        this.mCocos2dxRenderer.handleActionUp(i, f, f2);
    }

    /* JADX INFO: renamed from: lambda$onTouchEvent$8$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2541lambda$onTouchEvent$8$orgcocos2dxlibCocos2dxGLSurfaceView(int[] iArr, float[] fArr, float[] fArr2) {
        this.mCocos2dxRenderer.handleActionCancel(iArr, fArr, fArr2);
    }

    @Override // android.view.View
    protected void onSizeChanged(int i, int i2, int i3, int i4) {
        if (isInEditMode()) {
            return;
        }
        if (i3 == 0 || i4 == 0) {
            this.mCocos2dxRenderer.setScreenWidthAndHeight(i, i2);
            setLayoutParams(new FrameLayout.LayoutParams(i, i2));
        }
    }

    public void setPortraitMode(boolean z) {
        if (isInEditMode()) {
            return;
        }
        int iMin = Math.min(this.mCocos2dxRenderer.getScreenWidth(), this.mCocos2dxRenderer.getScreenHeight());
        int iMax = Math.max(this.mCocos2dxRenderer.getScreenWidth(), this.mCocos2dxRenderer.getScreenHeight());
        int i = z ? iMin : iMax;
        if (z) {
            iMin = iMax;
        }
        this.mCocos2dxRenderer.setScreenWidthAndHeight(i, iMin);
        setLayoutParams(new FrameLayout.LayoutParams(i, iMin));
    }

    /* JADX INFO: renamed from: lambda$onKeyDown$9$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2533lambda$onKeyDown$9$orgcocos2dxlibCocos2dxGLSurfaceView(int i) {
        this.mCocos2dxRenderer.handleKeyDown(i);
    }

    @Override // android.view.View, android.view.KeyEvent.Callback
    public boolean onKeyDown(final int i, KeyEvent keyEvent) {
        if (i == 4) {
            Cocos2dxVideoHelper.mVideoHandler.sendEmptyMessage(1000);
        } else if (i != 66 && i != 82 && i != 85) {
            switch (i) {
                case 19:
                case 20:
                case 21:
                case 22:
                case 23:
                    break;
                default:
                    return super.onKeyDown(i, keyEvent);
            }
        }
        queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda5
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2533lambda$onKeyDown$9$orgcocos2dxlibCocos2dxGLSurfaceView(i);
            }
        });
        return true;
    }

    public static void openIMEKeyboard() {
        Message message = new Message();
        message.what = 2;
        message.obj = mCocos2dxGLSurfaceView.getContentText();
        sHandler.sendMessage(message);
    }

    public static void closeIMEKeyboard() {
        Message message = new Message();
        message.what = 3;
        sHandler.sendMessage(message);
    }

    public void insertText(final String str) {
        queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda6
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2532lambda$insertText$10$orgcocos2dxlibCocos2dxGLSurfaceView(str);
            }
        });
    }

    /* JADX INFO: renamed from: lambda$insertText$10$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2532lambda$insertText$10$orgcocos2dxlibCocos2dxGLSurfaceView(String str) {
        this.mCocos2dxRenderer.handleInsertText(str);
    }

    public void deleteBackward() {
        queueEvent(new Runnable() { // from class: org.cocos2dx.lib.Cocos2dxGLSurfaceView$$ExternalSyntheticLambda2
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m2531lambda$deleteBackward$11$orgcocos2dxlibCocos2dxGLSurfaceView();
            }
        });
    }

    /* JADX INFO: renamed from: lambda$deleteBackward$11$org-cocos2dx-lib-Cocos2dxGLSurfaceView, reason: not valid java name */
    /* synthetic */ void m2531lambda$deleteBackward$11$orgcocos2dxlibCocos2dxGLSurfaceView() {
        this.mCocos2dxRenderer.handleDeleteBackward();
    }

    private static void dumpMotionEvent(MotionEvent motionEvent) {
        StringBuilder sb = new StringBuilder("event ACTION_");
        int action = motionEvent.getAction();
        int i = action & 255;
        sb.append(new String[]{"DOWN", "UP", "MOVE", "CANCEL", "OUTSIDE", "POINTER_DOWN", "POINTER_UP", "7?", "8?", "9?"}[i]);
        if (i == 5 || i == 6) {
            sb.append("(pid ");
            sb.append(action >> 8);
            sb.append(")");
        }
        sb.append("[");
        int i2 = 0;
        while (i2 < motionEvent.getPointerCount()) {
            sb.append("#");
            sb.append(i2);
            sb.append("(pid ");
            sb.append(motionEvent.getPointerId(i2));
            sb.append(")=");
            sb.append((int) motionEvent.getX(i2));
            sb.append(",");
            sb.append((int) motionEvent.getY(i2));
            i2++;
            if (i2 < motionEvent.getPointerCount()) {
                sb.append(";");
            }
        }
        sb.append("]");
        Log.d(TAG, sb.toString());
    }
}
