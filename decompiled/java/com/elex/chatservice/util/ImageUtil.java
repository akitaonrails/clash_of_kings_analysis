package com.elex.chatservice.util;

import android.app.Activity;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Rect;
import android.graphics.Shader;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.NinePatchDrawable;
import android.text.TextUtils;
import android.util.DisplayMetrics;
import android.util.Log;
import android.view.View;
import android.widget.ImageView;
import android.widget.ProgressBar;
import android.widget.TextView;
import com.bumptech.glide.Glide;
import com.bumptech.glide.RequestBuilder;
import com.bumptech.glide.load.DataSource;
import com.bumptech.glide.load.engine.DiskCacheStrategy;
import com.bumptech.glide.load.engine.GlideException;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestListener;
import com.bumptech.glide.request.RequestOptions;
import com.bumptech.glide.request.target.SimpleTarget;
import com.bumptech.glide.request.target.Target;
import com.bumptech.glide.request.transition.Transition;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.view.allianceshare.model.AllianceShareImageData;
import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ImageUtil {
    private static final String TAG = "ImageUtil";
    private static Map<String, Drawable> resMap = new HashMap();

    public static String getChatroomHeadPicFile(String str) {
        return str;
    }

    public static int getHeadResId(Context context, String str) {
        return ResUtil.getId(context, "drawable", str);
    }

    public static Drawable getDrawableByResName(Context context, String str) {
        if (resMap == null) {
            resMap = new HashMap();
        }
        try {
            if (!resMap.containsKey(str)) {
                Drawable drawable = context.getResources().getDrawable(getHeadResId(context, str));
                if (drawable != null) {
                    resMap.put(str, drawable);
                }
                return drawable;
            }
            return resMap.get(str);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        } catch (OutOfMemoryError e2) {
            e2.printStackTrace();
            return null;
        }
    }

    public static Drawable getDrawableByBackgroundName(String str) {
        if (resMap == null) {
            resMap = new HashMap();
        }
        try {
            if (resMap.containsKey(str)) {
                return resMap.get(str);
            }
            return null;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        } catch (OutOfMemoryError e2) {
            e2.printStackTrace();
            return null;
        }
    }

    public static void setPredefinedHeadImage(Context context, String str, ImageView imageView, UserInfo userInfo) {
        String str2;
        if (userInfo != null) {
            try {
                SDKLog.d(TAG, "userInfo:" + userInfo.userName + "  headPic:" + userInfo.headPic);
            } catch (Exception e) {
                LogUtil.printException(e);
                return;
            }
        }
        int headResId = getHeadResId(context, str);
        Drawable drawable = headResId > 0 ? context.getResources().getDrawable(headResId) : null;
        if (drawable != null) {
            imageView.setImageDrawable(drawable);
            return;
        }
        Drawable drawable2 = context.getResources().getDrawable(R.drawable.g044);
        if (drawable2 != null) {
            imageView.setImageDrawable(drawable2);
        }
        if (userInfo == null || userInfo.isCustomHeadImage()) {
            return;
        }
        if (userInfo.headPic.endsWith(".png")) {
            str2 = userInfo.headPic;
        } else {
            str2 = userInfo.headPic + ".png";
        }
        setDynamicHeadImage(context, str2, imageView, userInfo.uid);
    }

    public static void setCustomTextBackground(final Context context, String str, final TextView textView, final String str2) {
        try {
            if (textView.getTag() != null && (textView.getTag() instanceof MsgItem)) {
                MsgItem msgItem = (MsgItem) textView.getTag();
                if (CommonMessageHelper.hasBubbleImage(msgItem)) {
                    final String bubbleImage = CommonMessageHelper.getBubbleImage(msgItem);
                    String bubbleName = CommonMessageHelper.getBubbleName(msgItem);
                    if (!TextUtils.isEmpty(bubbleName)) {
                        String commonPicLocalPath = getCommonPicLocalPath(bubbleName);
                        if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
                            if (StringUtils.isNotEmpty(bubbleImage) && StringUtils.isNotEmpty(commonPicLocalPath)) {
                                if (isFileExist(commonPicLocalPath)) {
                                    bubbleImage = commonPicLocalPath;
                                }
                                Glide.with(context).load(bubbleImage).into(new SimpleTarget<Drawable>() { // from class: com.elex.chatservice.util.ImageUtil.1
                                    @Override // com.bumptech.glide.request.target.Target
                                    public /* bridge */ /* synthetic */ void onResourceReady(Object obj, Transition transition) {
                                        onResourceReady((Drawable) obj, (Transition<? super Drawable>) transition);
                                    }

                                    public void onResourceReady(Drawable drawable, Transition<? super Drawable> transition) {
                                        ImageUtil.setBackgroundOnUiThread(context, textView, drawable);
                                    }
                                });
                                return;
                            }
                            return;
                        }
                        getDynamicPic(bubbleImage, commonPicLocalPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.2
                            @Override // com.elex.chatservice.image.ImageLoaderListener
                            public void onImageLoaded(Bitmap bitmap) {
                                Drawable drawableBitmapToDrawble;
                                if (bitmap == null || textView.getTag() == null || !(textView.getTag() instanceof MsgItem)) {
                                    return;
                                }
                                MsgItem msgItem2 = (MsgItem) textView.getTag();
                                String bubbleImage2 = CommonMessageHelper.getBubbleImage(msgItem2);
                                if (CommonMessageHelper.isCommonMessage(msgItem2) && bubbleImage2.equals(bubbleImage) && (drawableBitmapToDrawble = ImageUtil.bitmapToDrawble(bitmap, context)) != null) {
                                    ImageUtil.setBackgroundOnUiThread(context, textView, drawableBitmapToDrawble);
                                }
                            }
                        });
                        return;
                    }
                }
            }
            if (StringUtils.isNotEmpty(str2)) {
                int headResId = getHeadResId(context, str2);
                if (headResId > 0) {
                    setBackground(textView, context.getResources().getDrawable(headResId));
                    return;
                }
                setBackground(textView, context.getResources().getDrawable(getHeadResId(context, str)));
                String str3 = str2 + ".9.png";
                getDynamicPic(ConfigManager.getCDNUrl(str3), getCommonPicLocalPath(str3), new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.3
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        Drawable drawableBitmapToDrawble;
                        if (bitmap == null || textView.getTag() == null || !(textView.getTag() instanceof MsgItem)) {
                            return;
                        }
                        MsgItem msgItem2 = (MsgItem) textView.getTag();
                        int msgItemType = msgItem2.getMsgItemType(context);
                        String customChatBgPressedName = msgItem2.getCustomChatBgPressedName();
                        String customChatBgNormalName = msgItem2.getCustomChatBgNormalName();
                        if (msgItemType == 0 || msgItemType == 6) {
                            if (!((StringUtils.isNotEmpty(customChatBgPressedName) && customChatBgPressedName.equals(str2)) || (StringUtils.isNotEmpty(customChatBgNormalName) && customChatBgNormalName.equals(str2))) || (drawableBitmapToDrawble = ImageUtil.bitmapToDrawble(bitmap, context)) == null) {
                                return;
                            }
                            ImageUtil.setBackgroundOnUiThread(context, textView, drawableBitmapToDrawble);
                        }
                    }
                });
                return;
            }
            setBackground(textView, context.getResources().getDrawable(getHeadResId(context, str)));
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static void setCustomTextNormalBackground(final Context context, String str, final TextView textView, final String str2, String str3, final MsgItem msgItem) {
        try {
            if (textView.getTag() != null && (textView.getTag() instanceof MsgItem)) {
                MsgItem msgItem2 = (MsgItem) textView.getTag();
                if (CommonMessageHelper.hasBubbleImage(msgItem2)) {
                    final String bubbleImage = CommonMessageHelper.getBubbleImage(msgItem2);
                    String bubbleName = CommonMessageHelper.getBubbleName(msgItem2);
                    if (!TextUtils.isEmpty(bubbleName)) {
                        String commonPicLocalPath = getCommonPicLocalPath(bubbleName);
                        if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
                            if (!isFileExist(commonPicLocalPath)) {
                                commonPicLocalPath = bubbleImage;
                            }
                            Glide.with(context).load(commonPicLocalPath).into(new SimpleTarget<Drawable>() { // from class: com.elex.chatservice.util.ImageUtil.4
                                @Override // com.bumptech.glide.request.target.Target
                                public /* bridge */ /* synthetic */ void onResourceReady(Object obj, Transition transition) {
                                    onResourceReady((Drawable) obj, (Transition<? super Drawable>) transition);
                                }

                                public void onResourceReady(Drawable drawable, Transition<? super Drawable> transition) {
                                    if (textView.getTag() == null || !(textView.getTag() instanceof MsgItem)) {
                                        return;
                                    }
                                    MsgItem msgItem3 = (MsgItem) textView.getTag();
                                    String bubbleImage2 = CommonMessageHelper.getBubbleImage(msgItem3);
                                    if (CommonMessageHelper.isCommonMessage(msgItem3) && bubbleImage2.equals(bubbleImage) && drawable != null) {
                                        ImageUtil.setBackgroundOnUiThread(context, textView, drawable);
                                    }
                                }
                            });
                            return;
                        }
                        getDynamicPic(bubbleImage, commonPicLocalPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.5
                            @Override // com.elex.chatservice.image.ImageLoaderListener
                            public void onImageLoaded(Bitmap bitmap) {
                                Drawable drawableBitmapToDrawble;
                                if (bitmap == null || textView.getTag() == null || !(textView.getTag() instanceof MsgItem)) {
                                    return;
                                }
                                MsgItem msgItem3 = (MsgItem) textView.getTag();
                                String bubbleImage2 = CommonMessageHelper.getBubbleImage(msgItem3);
                                if (CommonMessageHelper.isCommonMessage(msgItem3) && bubbleImage2.equals(bubbleImage) && (drawableBitmapToDrawble = ImageUtil.bitmapToDrawble(bitmap, context)) != null) {
                                    ImageUtil.setBackgroundOnUiThread(context, textView, drawableBitmapToDrawble);
                                }
                            }
                        });
                        return;
                    }
                }
            }
            if (StringUtils.isNotEmpty(str2)) {
                int headResId = getHeadResId(context, str2);
                if (headResId > 0) {
                    setBackground(textView, context.getResources().getDrawable(headResId));
                    return;
                }
                setBackground(textView, context.getResources().getDrawable(getHeadResId(context, str)));
                String str4 = str2 + ".9.png";
                String commonPicLocalPath2 = getCommonPicLocalPath(str4);
                String str5 = str3 + ".9.png";
                getCustomTextBg(ConfigManager.getCDNUrl(str4), commonPicLocalPath2, ConfigManager.getCDNUrl(str5), getCommonPicLocalPath(str5), new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.6
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        MsgItem msgItem3;
                        Drawable drawableBitmapToDrawble;
                        if (bitmap != null && textView.getTag() != null && (textView.getTag() instanceof MsgItem) && (msgItem3 = (MsgItem) textView.getTag()) != null && msgItem != null && msgItem3.createTime == msgItem.createTime && StringUtils.isNotEmpty(msgItem3.uid) && StringUtils.isNotEmpty(msgItem.uid) && msgItem3.uid.equals(msgItem.uid) && StringUtils.isNotEmpty(msgItem3.msg) && StringUtils.isNotEmpty(msgItem.msg) && msgItem3.msg.equals(msgItem.msg)) {
                            int msgItemType = msgItem3.getMsgItemType(context);
                            String customChatBgPressedName = msgItem3.getCustomChatBgPressedName();
                            String customChatBgNormalName = msgItem3.getCustomChatBgNormalName();
                            if (msgItemType == 0 || msgItemType == 6) {
                                if (!((StringUtils.isNotEmpty(customChatBgPressedName) && customChatBgPressedName.equals(str2)) || (StringUtils.isNotEmpty(customChatBgNormalName) && customChatBgNormalName.equals(str2))) || (drawableBitmapToDrawble = ImageUtil.bitmapToDrawble(bitmap, context)) == null) {
                                    return;
                                }
                                ImageUtil.setBackgroundOnUiThread(context, textView, drawableBitmapToDrawble);
                            }
                        }
                    }
                });
                return;
            }
            setBackground(textView, context.getResources().getDrawable(getHeadResId(context, str)));
        } catch (Exception e) {
            LogUtil.printException(e);
        } catch (OutOfMemoryError e2) {
            e2.printStackTrace();
        }
    }

    public static Drawable bitmapToDrawble(Bitmap bitmap, Context context) {
        Rect rect = new Rect();
        if (bitmap.getNinePatchChunk() != null) {
            NinePatchUtils.readPaddingFromChunk(bitmap.getNinePatchChunk(), rect);
            return new NinePatchDrawable(context.getResources(), bitmap, bitmap.getNinePatchChunk(), rect, null);
        }
        return new BitmapDrawable(context.getResources(), bitmap);
    }

    public static void setBackground(View view, Drawable drawable) {
        view.setBackground(drawable);
    }

    public static void setBackgroundOnUiThread(Context context, final TextView textView, final Drawable drawable) {
        if (context == null || !(context instanceof Activity)) {
            return;
        }
        ((Activity) context).runOnUiThread(new Runnable() { // from class: com.elex.chatservice.util.ImageUtil.7
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ImageUtil.setBackground(textView, drawable);
                } catch (Exception e) {
                    e.printStackTrace();
                } catch (OutOfMemoryError e2) {
                    e2.printStackTrace();
                }
            }
        });
    }

    public static void setImageOnUiThread(Context context, final ImageView imageView, final Bitmap bitmap) {
        if (context == null || !(context instanceof Activity)) {
            return;
        }
        ((Activity) context).runOnUiThread(new Runnable() { // from class: com.elex.chatservice.util.ImageUtil.8
            @Override // java.lang.Runnable
            public void run() {
                try {
                    imageView.setImageBitmap(bitmap);
                    if (ChatServiceController.getImageDetailFragment() != null) {
                        ChatServiceController.getImageDetailFragment().updateAttacher();
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                } catch (OutOfMemoryError e2) {
                    e2.printStackTrace();
                }
            }
        });
    }

    public static void setCustomHeadImage(final Context context, final ImageView imageView, final UserInfo userInfo) {
        if (userInfo == null || !StringUtils.isNotEmpty(userInfo.uid)) {
            return;
        }
        if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
            if (StringUtils.isNotEmpty(userInfo.getCustomHeadPicUrl()) && StringUtils.isNotEmpty(userInfo.getCustomHeadPic())) {
                if (isFileExist(userInfo.getCustomHeadPic())) {
                    Glide.with(context).load(userInfo.getCustomHeadPic()).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.g044)).into(imageView);
                    return;
                } else {
                    Glide.with(context).load(userInfo.getCustomHeadPicUrl()).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.g044)).into(imageView);
                    return;
                }
            }
            return;
        }
        imageView.setTag(userInfo.uid);
        getDynamicPic(userInfo.getCustomHeadPicUrl(), userInfo.getCustomHeadPic(), new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.9
            @Override // com.elex.chatservice.image.ImageLoaderListener
            public void onImageLoaded(Bitmap bitmap) {
                String str = (String) imageView.getTag();
                if ((!StringUtils.isNotEmpty(str) || str.equals(userInfo.uid)) && bitmap != null) {
                    ImageUtil.setImageOnUiThread(context, imageView, bitmap);
                }
            }
        });
    }

    public static void loadAllianeShareThumbImage(Context context, ImageView imageView, AllianceShareImageData allianceShareImageData, boolean z) {
        imageView.setTag(null);
        if (z) {
            Glide.with(context).load(allianceShareImageData.getServerThumbPath()).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.bg_img).error(R.drawable.bg_img)).into(imageView);
        } else {
            Glide.with(context).load(allianceShareImageData.getServerThumbPath()).apply((BaseRequestOptions<?>) RequestOptions.errorOf(R.drawable.bg_img)).into(imageView);
        }
    }

    public static void loadAllianeShareThumbImage2(Context context, ImageView imageView, AllianceShareImageData allianceShareImageData, boolean z) {
        File file = new File(allianceShareImageData.getLocalPath());
        imageView.setTag(null);
        if (file.exists()) {
            if (z) {
                Glide.with(context).load(file).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.bg_img).error(R.drawable.bg_img)).into(imageView);
                return;
            } else {
                Glide.with(context).load(file).apply((BaseRequestOptions<?>) RequestOptions.errorOf(R.drawable.bg_img)).into(imageView);
                return;
            }
        }
        if (z) {
            Glide.with(context).load(allianceShareImageData.getServerThumbPath()).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.bg_img).error(R.drawable.bg_img)).into(imageView);
        } else {
            Glide.with(context).load(allianceShareImageData.getServerThumbPath()).apply((BaseRequestOptions<?>) RequestOptions.errorOf(R.drawable.bg_img)).into(imageView);
        }
    }

    public static void loadAllianeShareDetailThumbImage(final Activity activity, ImageView imageView, final ImageView imageView2, final ProgressBar progressBar, final AllianceShareImageData allianceShareImageData) {
        SDKLog.d(TAG, "loadAllianeShareDetailThumbImage:" + allianceShareImageData.getServerThumbPath());
        imageView.setTag(null);
        Glide.with(activity).load(allianceShareImageData.getServerThumbPath()).apply((BaseRequestOptions<?>) RequestOptions.diskCacheStrategyOf(DiskCacheStrategy.NONE).error(R.drawable.bg_img)).listener(new RequestListener<Drawable>() { // from class: com.elex.chatservice.util.ImageUtil.10
            @Override // com.bumptech.glide.request.RequestListener
            public boolean onLoadFailed(GlideException glideException, Object obj, Target<Drawable> target, boolean z) {
                return false;
            }

            @Override // com.bumptech.glide.request.RequestListener
            public boolean onResourceReady(Drawable drawable, Object obj, Target<Drawable> target, DataSource dataSource, boolean z) {
                ImageUtil.setAllianeShareImage(activity, imageView2, allianceShareImageData, false);
                activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.util.ImageUtil.10.1
                    @Override // java.lang.Runnable
                    public void run() {
                        if (progressBar != null) {
                            progressBar.setVisibility(0);
                        }
                    }
                });
                return false;
            }
        }).into(imageView);
    }

    public static void loadAllianeShareImage(Context context, ImageView imageView, AllianceShareImageData allianceShareImageData, boolean z) {
        RequestBuilder<Drawable> requestBuilderLoad;
        File file = new File(allianceShareImageData.getLocalPath());
        imageView.setTag(null);
        if (file.exists()) {
            if (z) {
                Glide.with(context).load(file).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.bg_img).error(R.drawable.bg_img).diskCacheStrategy(DiskCacheStrategy.NONE)).into(imageView);
                return;
            } else {
                Glide.with(context).load(file).apply((BaseRequestOptions<?>) RequestOptions.errorOf(R.drawable.bg_img).diskCacheStrategy(DiskCacheStrategy.NONE)).into(imageView);
                return;
            }
        }
        File file2 = new File(allianceShareImageData.getLocalThumbPath());
        if (file2.exists()) {
            requestBuilderLoad = Glide.with(context).load(file2);
        } else {
            requestBuilderLoad = Glide.with(context).load(allianceShareImageData.getServerThumbPath());
        }
        if (z) {
            Glide.with(context).load(allianceShareImageData.getServerPath()).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.bg_img).error(R.drawable.bg_img).diskCacheStrategy(DiskCacheStrategy.ALL)).thumbnail(requestBuilderLoad).into(imageView);
        } else {
            Glide.with(context).load(allianceShareImageData.getServerPath()).apply((BaseRequestOptions<?>) RequestOptions.errorOf(R.drawable.bg_img).diskCacheStrategy(DiskCacheStrategy.ALL)).thumbnail(requestBuilderLoad).into(imageView);
        }
    }

    public static void loadAllianeShareImage(Context context, ImageView imageView, String str, boolean z) {
        File file = new File(str);
        imageView.setTag(null);
        if (z) {
            Glide.with(context).load(file).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.bg_img).error(R.drawable.bg_img).diskCacheStrategy(DiskCacheStrategy.NONE)).into(imageView);
        } else {
            Glide.with(context).load(file).apply((BaseRequestOptions<?>) RequestOptions.errorOf(R.drawable.bg_img).diskCacheStrategy(DiskCacheStrategy.NONE)).into(imageView);
        }
    }

    public static void setAllianeShareImage(final Context context, final ImageView imageView, final AllianceShareImageData allianceShareImageData, boolean z) {
        imageView.setTag(allianceShareImageData.getUrl());
        getAllianceShareImage(z, allianceShareImageData, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.11
            @Override // com.elex.chatservice.image.ImageLoaderListener
            public void onImageLoaded(Bitmap bitmap) {
                String str = (String) imageView.getTag();
                if ((!StringUtils.isNotEmpty(str) || str.equals(allianceShareImageData.getUrl())) && bitmap != null) {
                    if (ChatServiceController.getImageDetailFragment() != null) {
                        ChatServiceController.getImageDetailFragment().onOpenDetailImageSuccessd();
                    }
                    ImageUtil.setImageOnUiThread(context, imageView, bitmap);
                }
            }
        });
    }

    public static void setAllianeShareLocalImage(final Activity activity, final ImageView imageView, ImageView imageView2, ProgressBar progressBar, AllianceShareImageData allianceShareImageData, int i) {
        final String localPath = allianceShareImageData.getLocalPath();
        imageView.setTag(localPath);
        getAllianceShareImage(activity, allianceShareImageData, imageView, i, imageView2, progressBar, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.12
            @Override // com.elex.chatservice.image.ImageLoaderListener
            public void onImageLoaded(Bitmap bitmap) {
                String str = (String) imageView.getTag();
                if ((!StringUtils.isNotEmpty(str) || str.equals(localPath)) && bitmap != null) {
                    if (ChatServiceController.getImageDetailFragment() != null) {
                        ChatServiceController.getImageDetailFragment().onOpenDetailImageSuccessd();
                    }
                    ImageUtil.setImageOnUiThread(activity, imageView, bitmap);
                }
            }
        });
    }

    public static void getAllianceShareImage(final Activity activity, final AllianceShareImageData allianceShareImageData, ImageView imageView, int i, final ImageView imageView2, final ProgressBar progressBar, final ImageLoaderListener imageLoaderListener) {
        String localPath = allianceShareImageData.getLocalPath();
        if (!StringUtils.isNotEmpty(localPath) || imageLoaderListener == null) {
            return;
        }
        if (AsyncImageLoader.getInstance().isCacheExistForKey(localPath)) {
            imageLoaderListener.onImageLoaded(AsyncImageLoader.getInstance().loadBitmapFromCache(localPath));
            return;
        }
        if (activity != null) {
            activity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.util.ImageUtil.13
                @Override // java.lang.Runnable
                public void run() {
                    imageView2.setVisibility(0);
                    progressBar.setVisibility(0);
                    ImageUtil.loadAllianeShareThumbImage(activity, imageView2, allianceShareImageData, true);
                }
            });
        }
        if (isFileExist(localPath)) {
            AsyncImageLoader.getInstance().loadBitmapFromStore(localPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.14
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
        }
    }

    public static void getAllianceShareImage(boolean z, AllianceShareImageData allianceShareImageData, final ImageLoaderListener imageLoaderListener) {
        if (allianceShareImageData == null || imageLoaderListener == null) {
            return;
        }
        String localPath = allianceShareImageData.getLocalPath();
        String localThumbPath = allianceShareImageData.getLocalThumbPath();
        if (AsyncImageLoader.getInstance().isCacheExistForKey(localPath)) {
            imageLoaderListener.onImageLoaded(AsyncImageLoader.getInstance().loadBitmapFromCache(localPath));
            return;
        }
        if (AsyncImageLoader.getInstance().isCacheExistForKey(localThumbPath)) {
            imageLoaderListener.onImageLoaded(AsyncImageLoader.getInstance().loadBitmapFromCache(localThumbPath));
            return;
        }
        if (isFileExist(localPath)) {
            AsyncImageLoader.getInstance().loadBitmapFromStore(localPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.15
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
        } else {
            if (isFileExist(localThumbPath)) {
                AsyncImageLoader.getInstance().loadBitmapFromStore(localThumbPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.16
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        imageLoaderListener.onImageLoaded(bitmap);
                    }
                });
                return;
            }
            if (z) {
                localPath = localThumbPath;
            }
            AsyncImageLoader.getInstance().loadBitmapFromUrl(z ? allianceShareImageData.getServerThumbPath() : allianceShareImageData.getServerPath(), localPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.17
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
        }
    }

    public static String getCommonPicLocalPath(String str) {
        String str2 = DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "common_pic") + "cache_" + HeadPicUtil.MD5.getMD5Str(str);
        if (!str.endsWith(".9.png")) {
            return str2;
        }
        return str2 + ".9.png";
    }

    public static boolean isUpdateImageExist(String str) {
        return isFileExist(getCommonPicLocalPath(str));
    }

    public static void getCustomTextBg(String str, String str2, String str3, String str4, final ImageLoaderListener imageLoaderListener) {
        if (StringUtils.isNotEmpty(str) && StringUtils.isNotEmpty(str2) && imageLoaderListener != null) {
            if (AsyncImageLoader.getInstance().isCacheExistForKey(str2)) {
                imageLoaderListener.onImageLoaded(AsyncImageLoader.getInstance().loadBitmapFromCache(str2));
                return;
            }
            if (isFileExist(str2)) {
                AsyncImageLoader.getInstance().loadBitmapFromStore(str2, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.18
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        imageLoaderListener.onImageLoaded(bitmap);
                    }
                });
                if (isFileExist(str4)) {
                    AsyncImageLoader.getInstance().loadBitmapFromStore(str4, null);
                    return;
                }
                return;
            }
            AsyncImageLoader.getInstance().loadBitmapFromUrl(str, str2, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.19
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
            AsyncImageLoader.getInstance().loadBitmapFromUrl(str3, str4, null);
        }
    }

    public static void getDynamicPic(String str, String str2, final ImageLoaderListener imageLoaderListener) {
        if (StringUtils.isNotEmpty(str) && StringUtils.isNotEmpty(str2) && imageLoaderListener != null) {
            if (AsyncImageLoader.getInstance().isCacheExistForKey(str2)) {
                imageLoaderListener.onImageLoaded(AsyncImageLoader.getInstance().loadBitmapFromCache(str2));
            } else if (isFileExist(str2)) {
                AsyncImageLoader.getInstance().loadBitmapFromStore(str2, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.20
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        imageLoaderListener.onImageLoaded(bitmap);
                    }
                });
            } else {
                AsyncImageLoader.getInstance().loadBitmapFromUrl(str, str2, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.21
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        imageLoaderListener.onImageLoaded(bitmap);
                    }
                });
            }
        }
    }

    public static void getCommonPic(String str, final ImageLoaderListener imageLoaderListener) {
        if (!StringUtils.isNotEmpty(str) || imageLoaderListener == null) {
            return;
        }
        String commonPicLocalPath = getCommonPicLocalPath(str);
        if (AsyncImageLoader.getInstance().isCacheExistForKey(commonPicLocalPath)) {
            imageLoaderListener.onImageLoaded(AsyncImageLoader.getInstance().loadBitmapFromCache(commonPicLocalPath));
        } else if (isPicExist(commonPicLocalPath)) {
            AsyncImageLoader.getInstance().loadBitmapFromStore(commonPicLocalPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.22
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
        } else {
            AsyncImageLoader.getInstance().loadBitmapFromCocos2dx(str, commonPicLocalPath, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.23
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
        }
    }

    public static void getXiaoMiPic(String str, final ImageLoaderListener imageLoaderListener) {
        if (!StringUtils.isNotEmpty(str) || imageLoaderListener == null) {
            return;
        }
        if (AsyncImageLoader.getInstance().isCacheExistForKey(str)) {
            imageLoaderListener.onImageLoaded(AsyncImageLoader.getInstance().loadBitmapFromCache(str));
        } else if (isPicExist(str)) {
            AsyncImageLoader.getInstance().loadBitmapFromStore(str, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.24
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
        } else {
            AsyncImageLoader.getInstance().loadBitmapFromCocos2dx(str, str, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.25
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    imageLoaderListener.onImageLoaded(bitmap);
                }
            });
        }
    }

    public static void setHeadImage(Context context, String str, ImageView imageView, UserInfo userInfo) {
        try {
            setPredefinedHeadImage(context, str, imageView, userInfo);
            if (ConfigManager.enableCustomHeadImg && userInfo != null && userInfo.isCustomHeadImage()) {
                setCustomHeadImage(context, imageView, userInfo);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } catch (OutOfMemoryError e2) {
            e2.printStackTrace();
        }
    }

    public static void setCommonImage(final Context context, final String str, final ImageView imageView) {
        getCommonPic(str, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.26
            @Override // com.elex.chatservice.image.ImageLoaderListener
            public void onImageLoaded(Bitmap bitmap) {
                String str2 = (String) imageView.getTag();
                if ((!StringUtils.isNotEmpty(str2) || str2.equals(str)) && bitmap != null) {
                    ImageUtil.setImageOnUiThread(context, imageView, bitmap);
                }
            }
        });
    }

    public static void setDynamicImage(final Context context, final String str, final ImageView imageView) {
        if (StringUtils.isNotEmpty(str)) {
            int headResId = getHeadResId(context, str);
            if (headResId > 0) {
                Drawable drawable = context.getResources().getDrawable(headResId);
                if (drawable != null) {
                    imageView.setImageDrawable(drawable);
                    return;
                }
                return;
            }
            imageView.setTag(str);
            getDynamicPic(ConfigManager.getCDNUrl(str), getCommonPicLocalPath(str), new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.27
                @Override // com.elex.chatservice.image.ImageLoaderListener
                public void onImageLoaded(Bitmap bitmap) {
                    String str2 = (String) imageView.getTag();
                    if ((!StringUtils.isNotEmpty(str2) || str2.equals(str)) && bitmap != null) {
                        ImageUtil.setImageOnUiThread(context, imageView, bitmap);
                    }
                }
            });
        }
    }

    public static void setEmojImage(Context context, int i, String str, String str2, ImageView imageView, boolean z) {
        if (StringUtils.isNotEmpty(str)) {
            if (i > 0) {
                Glide.with(context).load(Integer.valueOf(i)).into(imageView);
            } else {
                Glide.with(context).load(EmojSubscribeManager.getEmojCDNPath(str, str2, z)).into(imageView);
            }
        }
    }

    public static void setDynamicHeadImage(final Context context, String str, final ImageView imageView, final String str2) {
        imageView.setTag(str2);
        getDynamicPic(ConfigManager.getCDNUrl(str), getCommonPicLocalPath(str), new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.28
            @Override // com.elex.chatservice.image.ImageLoaderListener
            public void onImageLoaded(Bitmap bitmap) {
                String str3 = (String) imageView.getTag();
                if ((!StringUtils.isNotEmpty(str3) || str3.equals(str2)) && bitmap != null) {
                    ImageUtil.setImageOnUiThread(context, imageView, bitmap);
                }
            }
        });
    }

    public static void setXiaomiImage(final Context context, final String str, final ImageView imageView) {
        getXiaoMiPic(str, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.29
            @Override // com.elex.chatservice.image.ImageLoaderListener
            public void onImageLoaded(Bitmap bitmap) {
                String str2 = (String) imageView.getTag();
                if ((!StringUtils.isNotEmpty(str2) || str2.equals(str)) && bitmap != null) {
                    ImageUtil.setImageOnUiThread(context, imageView, bitmap);
                }
            }
        });
    }

    public static void setYRepeatingBG(Activity activity, View view, int i) {
        Drawable repeatingBG = getRepeatingBG(activity, R.drawable.mail_list_bg);
        if (repeatingBG == null) {
            return;
        }
        view.setBackground(repeatingBG);
    }

    public static Drawable getRepeatingBG(Activity activity, int i) {
        try {
            DisplayMetrics displayMetrics = new DisplayMetrics();
            activity.getWindowManager().getDefaultDisplay().getMetrics(displayMetrics);
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inScaled = true;
            Bitmap bitmapDecodeResource = BitmapFactory.decodeResource(activity.getResources(), i, options);
            if (bitmapDecodeResource == null) {
                return null;
            }
            bitmapDecodeResource.setDensity(0);
            Bitmap bitmapCreateScaledBitmap = Bitmap.createScaledBitmap(bitmapDecodeResource, displayMetrics.widthPixels, bitmapDecodeResource.getHeight(), true);
            if (bitmapCreateScaledBitmap == null) {
                return null;
            }
            BitmapDrawable bitmapDrawable = new BitmapDrawable(activity.getResources(), bitmapCreateScaledBitmap);
            bitmapDrawable.setTileModeY(Shader.TileMode.REPEAT);
            return bitmapDrawable;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        } catch (OutOfMemoryError e2) {
            e2.printStackTrace();
            return null;
        }
    }

    public static boolean isPicExist(String str) {
        if (StringUtils.isEmpty(str)) {
            return false;
        }
        try {
            if (new File(str).exists()) {
                return true;
            }
            if (!str.endsWith(".png") && !str.endsWith(".jpg")) {
                if (new File(str + ".png").exists()) {
                    return true;
                }
                if (new File(str + ".jpg").exists()) {
                    return true;
                }
            } else if (new File(str).exists()) {
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public static boolean isFileExist(String str) {
        if (StringUtils.isEmpty(str)) {
            return false;
        }
        try {
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new File(str).exists();
    }

    public static int calculateInSampleSize(BitmapFactory.Options options, int i, int i2) {
        int i3 = options.outHeight;
        int i4 = options.outWidth;
        if (i3 <= i2 && i4 <= i) {
            return 1;
        }
        if (i4 > i3) {
            return Math.round(i3 / i2);
        }
        return Math.round(i4 / i);
    }

    public static Bitmap decodeSampledBitmapFromFile(byte[] bArr, int i, int i2) {
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inJustDecodeBounds = true;
        BitmapFactory.decodeByteArray(bArr, 0, bArr.length, options);
        options.inSampleSize = calculateInSampleSize(options, i, i2);
        options.inJustDecodeBounds = false;
        return BitmapFactory.decodeByteArray(bArr, 0, bArr.length, options);
    }

    private static File saveImage(String str, String str2, BitmapFactory.Options options) {
        try {
            Bitmap bitmapDecodeFile = BitmapFactory.decodeFile(str, options);
            if (bitmapDecodeFile == null) {
                return null;
            }
            SDKLog.d(TAG, "compressImage compressFileName:" + str2);
            File file = new File(str2);
            try {
                if (!file.exists()) {
                    file.createNewFile();
                }
                FileOutputStream fileOutputStream = new FileOutputStream(file);
                bitmapDecodeFile.compress(Bitmap.CompressFormat.JPEG, 75, fileOutputStream);
                fileOutputStream.close();
            } catch (IOException e) {
                if (file.exists()) {
                    file.delete();
                }
                e.printStackTrace();
            }
            if (!bitmapDecodeFile.isRecycled()) {
                bitmapDecodeFile.recycle();
            }
            return file;
        } catch (Exception e2) {
            e2.printStackTrace();
            return null;
        } catch (OutOfMemoryError e3) {
            e3.printStackTrace();
            return null;
        }
    }

    public static File compressImage(String str, String str2) {
        File fileSaveImage;
        try {
            BitmapFactory.Options options = new BitmapFactory.Options();
            options.inJustDecodeBounds = true;
            BitmapFactory.decodeFile(str, options);
            int i = options.outHeight;
            int i2 = options.outWidth;
            if (i * i2 >= 1572864) {
                double dSqrt = Math.sqrt(r4 / 1572864.0f);
                options.outHeight = (int) (((double) i) / dSqrt);
                options.outWidth = (int) (((double) i2) / dSqrt);
                options.inSampleSize = (int) (dSqrt + 0.5d);
                options.inJustDecodeBounds = false;
                fileSaveImage = saveImage(str, str2, options);
            } else {
                options.inJustDecodeBounds = false;
                fileSaveImage = saveImage(str, str2, null);
            }
            return fileSaveImage;
        } catch (OutOfMemoryError e) {
            e.printStackTrace();
            return null;
        }
    }

    public static void setChannelImage(Context context, ChatChannel chatChannel, ImageView imageView) {
        if (context == null || imageView == null) {
            return;
        }
        GradientDrawable gradientDrawable = (GradientDrawable) imageView.getBackground();
        if (gradientDrawable != null) {
            gradientDrawable.setColor(-587202560);
        }
        if (chatChannel == null) {
            imageView.setImageDrawable(null);
            return;
        }
        if (chatChannel.channelType == 2) {
            String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
            if (StringUtils.isEmpty(actualUidFromChannelId)) {
                return;
            }
            UserManager.checkUser(actualUidFromChannelId, "", 0);
            UserInfo user = UserManager.getInstance().getUser(actualUidFromChannelId);
            if (user != null) {
                setHeadImage(context, user.headPic, imageView, user);
                return;
            }
            return;
        }
        if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            setChatRoomIcon(context, chatChannel, imageView);
        } else if (ChannelUtils.isRandomChat(chatChannel.channelType)) {
            setRandomChatRoomIcon(context, chatChannel, imageView);
        } else {
            imageView.setImageDrawable(null);
        }
    }

    public static void setRandomChatRoomIcon(Context context, ChatChannel chatChannel, ImageView imageView) {
        if (chatChannel != null) {
            if (chatChannel.randomChatMode == 1) {
                String str = ConfigManager.getInstance().gameLang;
                if (StringUtils.isEmpty(str)) {
                    str = "en";
                }
                String langImage = LanguageManager.getLangImage(str);
                if (SwitchManager.isDisable(Constant.CHAT_SHOW_USER_FLAGS)) {
                    langImage = "cok_default_flag";
                }
                int headResId = getHeadResId(context, langImage);
                Drawable drawable = headResId > 0 ? context.getResources().getDrawable(headResId) : null;
                if (drawable != null) {
                    imageView.setImageDrawable(drawable);
                    return;
                } else {
                    imageView.setImageDrawable(context.getResources().getDrawable(R.drawable.mail_pic_flag_31));
                    return;
                }
            }
            imageView.setImageDrawable(context.getResources().getDrawable(R.drawable.random_global));
        }
    }

    public static void setChatRoomIcon(final Context context, final ChatChannel chatChannel, final ImageView imageView) {
        if (chatChannel == null || chatChannel.memberUidArray == null || chatChannel.memberUidArray.size() == 0) {
            imageView.setImageDrawable(context.getResources().getDrawable(R.drawable.mail_pic_flag_31));
            return;
        }
        String str = getChatroomHeadPicPath(context) + getChatroomHeadPicFile(chatChannel.channelID);
        if (!chatChannel.isMemberUidChanged) {
            if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
                if (!StringUtils.isNotEmpty(chatChannel.channelID) || chatChannel.channelID.equals(chatChannel.channelID)) {
                    Log.d(TAG, "Glide load image");
                    Glide.with(context).load(str).into(imageView);
                    return;
                }
                return;
            }
            if (AsyncImageLoader.getInstance().isCacheExistForKey(str)) {
                imageView.setImageBitmap(AsyncImageLoader.getInstance().loadBitmapFromCache(str));
                return;
            } else {
                if (isChatroomHeadPicExist(context, chatChannel.channelID)) {
                    imageView.setTag(chatChannel.channelID);
                    AsyncImageLoader.getInstance().loadBitmapFromStore(str, new ImageLoaderListener() { // from class: com.elex.chatservice.util.ImageUtil.30
                        @Override // com.elex.chatservice.image.ImageLoaderListener
                        public void onImageLoaded(Bitmap bitmap) {
                            String str2 = (String) imageView.getTag();
                            if ((!StringUtils.isNotEmpty(str2) || str2.equals(chatChannel.channelID)) && bitmap != null) {
                                ImageUtil.setImageOnUiThread(context, imageView, bitmap);
                            }
                        }
                    });
                    return;
                }
                return;
            }
        }
        chatChannel.refreshChatRoomChannelImage();
    }

    public static String getChatroomHeadPicPath(Context context) {
        if (context == null) {
            return null;
        }
        return DBHelper.getHeadDirectoryPath(context) + "chatroom/";
    }

    public static String getOldChatroomHeadPicFile(String str) {
        return str + ".png";
    }

    public static boolean isChatroomHeadPicExist(Context context, String str) {
        try {
            File file = new File(getChatroomHeadPicPath(context) + getOldChatroomHeadPicFile(str));
            if (file.exists()) {
                file.delete();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        StringBuilder sb = new StringBuilder();
        sb.append(getChatroomHeadPicPath(context));
        sb.append(getChatroomHeadPicFile(str));
        return new File(sb.toString()).exists();
    }
}
