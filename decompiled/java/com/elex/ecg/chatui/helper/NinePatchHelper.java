package com.elex.ecg.chatui.helper;

import android.R;
import android.content.Context;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.NinePatchDrawable;
import android.graphics.drawable.StateListDrawable;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.view.View;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.bumptech.glide.request.target.ViewTarget;
import com.bumptech.glide.request.transition.Transition;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ConfigManager;
import com.elex.ecg.chatui.manager.ChatManager;
import com.elex.ecg.chatui.ninepatch.StreamNinePatchDecoder;
import java.io.InputStream;

/* JADX INFO: loaded from: classes3.dex */
public class NinePatchHelper {
    private static final String TAG = "NinePatchHelper";
    private final Handler mMainHandler;

    private static class Instance {
        public static NinePatchHelper instance = new NinePatchHelper();

        private Instance() {
        }
    }

    public static NinePatchHelper getInstance() {
        return Instance.instance;
    }

    private NinePatchHelper() {
        Context applicationContext = UIManager.getContext().getApplicationContext();
        Glide.get(applicationContext).getRegistry().append(InputStream.class, NinePatchDrawable.class, new StreamNinePatchDecoder(applicationContext));
        this.mMainHandler = new Handler(Looper.getMainLooper());
    }

    public void loadBubbleBackground(View view, String str, String str2, int i) {
        try {
            Context context = ChatManager.getContext();
            if (!setBackgroundFromResource(context, view, str, str)) {
                if (SwitchManager.isEnable(Constant.CHAT_MESSAGE_BUBBLE_OPT)) {
                    loadBackgroundDrawableFromUrl(context, view, str2, null, i);
                } else {
                    loadBackgroundFromUrl(context, view, str2, str2, i);
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "loadBubbleBackground", e);
        }
    }

    public void loadBackground(View view, String str, String str2, int i) {
        try {
            Context context = ChatManager.getContext();
            if (!setBackgroundFromResource(context, view, str, str2)) {
                String url = getUrl(str);
                String url2 = getUrl(str2);
                if (SwitchManager.isEnable(Constant.CHAT_MESSAGE_BUBBLE_OPT)) {
                    loadBackgroundDrawableFromUrl(context, view, url, url2, i);
                } else {
                    loadBackgroundFromUrl(context, view, url, url2, i);
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "loadBackground", e);
        }
    }

    private boolean setBackgroundFromResource(Context context, View view, String str, String str2) {
        int drawableResIdByName = getDrawableResIdByName(context, str);
        int drawableResIdByName2 = getDrawableResIdByName(context, str2);
        if (drawableResIdByName > 0 && drawableResIdByName2 > 0) {
            Drawable drawable = context.getResources().getDrawable(drawableResIdByName);
            Drawable drawable2 = context.getResources().getDrawable(drawableResIdByName2);
            if (drawable != null && drawable2 != null) {
                StateListDrawable stateListDrawable = new StateListDrawable();
                stateListDrawable.addState(new int[]{R.attr.state_pressed}, drawable2);
                stateListDrawable.addState(new int[0], drawable);
                view.setBackground(stateListDrawable);
                return true;
            }
        }
        return false;
    }

    private void loadBackgroundDrawableFromUrl(final Context context, View view, String str, final String str2, int i) {
        if (view == null) {
            return;
        }
        Glide.with(context).as(NinePatchDrawable.class).apply((BaseRequestOptions<?>) RequestOptions.errorOf(i)).load(str).into(new ViewTarget<View, NinePatchDrawable>(view) { // from class: com.elex.ecg.chatui.helper.NinePatchHelper.1
            @Override // com.bumptech.glide.request.target.Target
            public /* bridge */ /* synthetic */ void onResourceReady(Object obj, Transition transition) {
                onResourceReady((NinePatchDrawable) obj, (Transition<? super NinePatchDrawable>) transition);
            }

            @Override // com.bumptech.glide.request.target.ViewTarget, com.bumptech.glide.request.target.BaseTarget, com.bumptech.glide.request.target.Target
            public void onLoadStarted(Drawable drawable) {
                super.onLoadStarted(drawable);
                this.view.setBackgroundDrawable(null);
            }

            @Override // com.bumptech.glide.request.target.BaseTarget, com.bumptech.glide.request.target.Target
            public void onLoadFailed(Drawable drawable) {
                this.view.setBackgroundDrawable(drawable);
            }

            public void onResourceReady(final NinePatchDrawable ninePatchDrawable, Transition<? super NinePatchDrawable> transition) {
                this.view.setBackgroundDrawable(ninePatchDrawable);
                NinePatchHelper.this.mMainHandler.post(new Runnable() { // from class: com.elex.ecg.chatui.helper.NinePatchHelper.1.1
                    @Override // java.lang.Runnable
                    public void run() {
                        if (TextUtils.isEmpty(str2)) {
                            return;
                        }
                        NinePatchHelper.this.loadPressedBackgroundDrawableFromUrl(context, AnonymousClass1.this.view, ninePatchDrawable, str2);
                    }
                });
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void loadPressedBackgroundDrawableFromUrl(Context context, View view, final NinePatchDrawable ninePatchDrawable, String str) {
        Glide.with(context).as(NinePatchDrawable.class).load(str).into(new ViewTarget<View, NinePatchDrawable>(view) { // from class: com.elex.ecg.chatui.helper.NinePatchHelper.2
            @Override // com.bumptech.glide.request.target.BaseTarget, com.bumptech.glide.request.target.Target
            public void onLoadFailed(Drawable drawable) {
            }

            @Override // com.bumptech.glide.request.target.Target
            public /* bridge */ /* synthetic */ void onResourceReady(Object obj, Transition transition) {
                onResourceReady((NinePatchDrawable) obj, (Transition<? super NinePatchDrawable>) transition);
            }

            @Override // com.bumptech.glide.request.target.ViewTarget, com.bumptech.glide.request.target.BaseTarget, com.bumptech.glide.request.target.Target
            public void onLoadStarted(Drawable drawable) {
                super.onLoadStarted(drawable);
            }

            public void onResourceReady(NinePatchDrawable ninePatchDrawable2, Transition<? super NinePatchDrawable> transition) {
                if (ninePatchDrawable2 == null) {
                    return;
                }
                StateListDrawable stateListDrawable = new StateListDrawable();
                stateListDrawable.addState(new int[]{R.attr.state_pressed}, ninePatchDrawable2);
                stateListDrawable.addState(new int[0], ninePatchDrawable);
                this.view.setBackgroundDrawable(stateListDrawable);
            }
        });
    }

    private void loadBackgroundFromUrl(Context context, View view, String str, String str2, int i) {
        clearViewTag(view);
        loadNinePatch(context, view, str, i, false);
        loadNinePatch(context, view, str2, i, true);
    }

    private static void clearViewTag(View view) {
        if (view != null) {
            view.setTag(com.elex.ecg.chatui.lib.R.id.tag_nine_patch, null);
            view.setTag(com.elex.ecg.chatui.lib.R.id.tag_nine_patch_pressed, null);
            view.setTag(com.elex.ecg.chatui.lib.R.id.tag_background_drawable, null);
        }
    }

    private static void loadNinePatch(Context context, View view, final String str, int i, final boolean z) {
        if (view == null || TextUtils.isEmpty(str)) {
            return;
        }
        setNinePatchUrl(view, str, z);
        Glide.with(context).as(NinePatchDrawable.class).apply((BaseRequestOptions<?>) RequestOptions.errorOf(i)).load(str).into(new ViewTarget<View, NinePatchDrawable>(view) { // from class: com.elex.ecg.chatui.helper.NinePatchHelper.3
            @Override // com.bumptech.glide.request.target.Target
            public /* bridge */ /* synthetic */ void onResourceReady(Object obj, Transition transition) {
                onResourceReady((NinePatchDrawable) obj, (Transition<? super NinePatchDrawable>) transition);
            }

            @Override // com.bumptech.glide.request.target.ViewTarget, com.bumptech.glide.request.target.BaseTarget, com.bumptech.glide.request.target.Target
            public void onLoadStarted(Drawable drawable) {
                super.onLoadStarted(drawable);
                setBackground(null);
            }

            @Override // com.bumptech.glide.request.target.BaseTarget, com.bumptech.glide.request.target.Target
            public void onLoadFailed(Drawable drawable) {
                setBackground(drawable);
            }

            public void onResourceReady(NinePatchDrawable ninePatchDrawable, Transition<? super NinePatchDrawable> transition) {
                setBackground(ninePatchDrawable);
            }

            private void setBackground(Drawable drawable) {
                NinePatchHelper.setBackgroundDrawable(this.view, drawable, str, z);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void setBackgroundDrawable(View view, Drawable drawable, String str, boolean z) {
        if (str.equals(getNinePatchUrl(view, z))) {
            view.setBackground(getStateListDrawable(view, drawable, z));
        }
    }

    private static Drawable getStateListDrawable(View view, Drawable drawable, boolean z) {
        Drawable ninePatchDrawable = getNinePatchDrawable(view);
        if (ninePatchDrawable == null) {
            view.setTag(com.elex.ecg.chatui.lib.R.id.tag_background_drawable, drawable);
            return drawable;
        }
        StateListDrawable stateListDrawable = new StateListDrawable();
        if (z) {
            stateListDrawable.addState(new int[]{R.attr.state_pressed}, drawable);
            stateListDrawable.addState(new int[0], ninePatchDrawable);
        } else {
            stateListDrawable.addState(new int[]{R.attr.state_pressed}, ninePatchDrawable);
            stateListDrawable.addState(new int[0], drawable);
        }
        view.setTag(com.elex.ecg.chatui.lib.R.id.tag_background_drawable, null);
        return stateListDrawable;
    }

    private static Drawable getNinePatchDrawable(View view) {
        Object tag = view.getTag(com.elex.ecg.chatui.lib.R.id.tag_background_drawable);
        if (tag == null || !(tag instanceof Drawable)) {
            return null;
        }
        return (Drawable) tag;
    }

    private static void setNinePatchUrl(View view, String str, boolean z) {
        if (z) {
            view.setTag(com.elex.ecg.chatui.lib.R.id.tag_nine_patch_pressed, str);
        } else {
            view.setTag(com.elex.ecg.chatui.lib.R.id.tag_nine_patch, str);
        }
    }

    private static String getNinePatchUrl(View view, boolean z) {
        Object tag;
        if (z) {
            tag = view.getTag(com.elex.ecg.chatui.lib.R.id.tag_nine_patch_pressed);
        } else {
            tag = view.getTag(com.elex.ecg.chatui.lib.R.id.tag_nine_patch);
        }
        if (tag == null || !(tag instanceof String)) {
            return null;
        }
        return (String) tag;
    }

    private static String getUrl(String str) {
        return ConfigManager.getCDNUrl(str + ".9.png");
    }

    private static int getDrawableResIdByName(Context context, String str) {
        if (TextUtils.isEmpty(str)) {
            return -1;
        }
        return context.getResources().getIdentifier(str, "drawable", context.getPackageName());
    }
}
