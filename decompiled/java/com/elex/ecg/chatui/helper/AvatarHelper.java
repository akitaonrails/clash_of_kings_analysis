package com.elex.ecg.chatui.helper;

import android.app.Activity;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.drawable.AnimationDrawable;
import android.graphics.drawable.Drawable;
import android.text.TextUtils;
import android.util.Log;
import com.bumptech.glide.Glide;
import com.bumptech.glide.request.BaseRequestOptions;
import com.bumptech.glide.request.RequestOptions;
import com.bumptech.glide.request.target.SimpleTarget;
import com.bumptech.glide.request.transition.Transition;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.util.ImageUtil;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.data.model.IGroup;
import com.elex.ecg.chatui.data.model.IMessage;
import com.elex.ecg.chatui.widget.AvatarView;
import com.parse.ParseException;
import java.io.File;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AvatarHelper {
    private static final String TAG = "AvatarHelper";

    public static String getChatroomHeadPicFile(String str) {
        return str;
    }

    public static void showPlayer(IMessage iMessage) {
        try {
            if (!ChatArgHelper.checkMessage(iMessage)) {
                throw new IllegalArgumentException("Message arg error!");
            }
            MsgItem msgItem = (MsgItem) iMessage.getMessage();
            GameAction.showPlayer(msgItem.uid, msgItem.getName());
        } catch (Exception e) {
            Log.e(TAG, "showPlayer", e);
        }
    }

    public static void setAvatar(AvatarView avatarView, IConversation iConversation) {
        try {
            if (!ChatArgHelper.checkConversation(iConversation)) {
                throw new IllegalArgumentException("Conversation arg error!");
            }
            avatarView.resetPrivilege();
            setAvatar(avatarView, (ChatChannel) iConversation.getConversation());
        } catch (Exception e) {
            Log.e(TAG, "setAvatar", e);
            avatarView.resetDefaultAvatar();
        }
    }

    public static void setAvatar(AvatarView avatarView, IGroup iGroup) {
        try {
            if (!ChatArgHelper.checkGroup(iGroup)) {
                throw new IllegalArgumentException("Group arg error!");
            }
            avatarView.resetPrivilege();
            setAvatar(avatarView, (ChatChannel) iGroup.getGroup());
        } catch (Exception e) {
            Log.e(TAG, "setAvatar", e);
            avatarView.resetDefaultAvatar();
        }
    }

    public static void setAvatar(AvatarView avatarView, IMessage iMessage) {
        try {
            if (!ChatArgHelper.checkMessage(iMessage)) {
                throw new IllegalArgumentException("Message arg error!");
            }
            MsgItem msgItem = (MsgItem) iMessage.getMessage();
            avatarView.setPrivilege(msgItem.isKingMsg(), getModResourceId(msgItem.getGmod()));
            setAvatar(avatarView, (UserInfo) iMessage.getSender().getFriend());
        } catch (Exception e) {
            Log.e(TAG, "setAvatar", e);
            avatarView.resetDefaultAvatar();
        }
    }

    public static void setAvatar(AvatarView avatarView, IFriend iFriend) {
        try {
            if (!ChatArgHelper.checkFriend(iFriend)) {
                throw new IllegalArgumentException("Friend arg error!");
            }
            avatarView.resetPrivilege();
            setAvatar(avatarView, (UserInfo) iFriend.getFriend());
        } catch (Exception e) {
            Log.e(TAG, "setAvatar", e);
            avatarView.resetDefaultAvatar();
        }
    }

    public static void setAvatarWithKickState(AvatarView avatarView, IFriend iFriend, int i) {
        try {
            if (!ChatArgHelper.checkFriend(iFriend)) {
                throw new IllegalArgumentException("Friend arg error!");
            }
            avatarView.resetPrivilege();
            if (iFriend != null && UserManager.getInstance().getCurrentUserId().equals(iFriend.getFriendId())) {
                i = 0;
            }
            setAvatar(avatarView, (UserInfo) iFriend.getFriend());
            setAvatarKickView(avatarView, i);
        } catch (Exception e) {
            Log.e(TAG, "setAvatar", e);
            avatarView.resetDefaultAvatar();
        }
    }

    private static void setAvatarKickView(AvatarView avatarView, int i) {
        avatarView.setKickUserView(i != 0);
    }

    private static void setAvatar(final AvatarView avatarView, final ChatChannel chatChannel) {
        UserInfo user;
        if (chatChannel.channelType == 3) {
            if (chatChannel.memberUidArray == null || chatChannel.memberUidArray.isEmpty()) {
                avatarView.setAvatarResource(R.drawable.mail_pic_flag_31);
                return;
            }
            if (chatChannel.chatRoomBitmap != null) {
                avatarView.setAvatarBitmap(chatChannel.chatRoomBitmap);
                return;
            }
            String str = getChatroomHeadPicPath(avatarView.getContext()) + getChatroomHeadPicFile(chatChannel.channelID);
            if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
                Glide.with(avatarView).load(str).apply((BaseRequestOptions<?>) RequestOptions.placeholderOf(R.drawable.g044)).into(avatarView.getAvatarView());
                return;
            }
            if (AsyncImageLoader.getInstance().isCacheExistForKey(str)) {
                avatarView.setAvatarBitmap(AsyncImageLoader.getInstance().loadBitmapFromCache(str));
                return;
            } else {
                if (isChatroomHeadPicExist(avatarView.getContext(), chatChannel.channelID)) {
                    avatarView.setAvatarResource(R.drawable.mail_pic_flag_31);
                    avatarView.getAvatarView().setTag(chatChannel.channelID);
                    AsyncImageLoader.getInstance().loadBitmapFromStore(str, new ImageLoaderListener() { // from class: com.elex.ecg.chatui.helper.AvatarHelper.1
                        @Override // com.elex.chatservice.image.ImageLoaderListener
                        public void onImageLoaded(Bitmap bitmap) {
                            try {
                                if (avatarView.getAvatarView().getTag() == null || !(avatarView.getAvatarView().getTag() instanceof String)) {
                                    return;
                                }
                                String str2 = (String) avatarView.getAvatarView().getTag();
                                if ((!StringUtils.isNotEmpty(str2) || str2.equals(chatChannel.channelID)) && bitmap != null) {
                                    AvatarHelper.runOnUIThread(avatarView.getContext(), avatarView, bitmap);
                                }
                            } catch (Exception e) {
                                e.printStackTrace();
                            }
                        }
                    });
                    return;
                }
                avatarView.setAvatarResource(R.drawable.mail_pic_flag_31);
                return;
            }
        }
        if (chatChannel.channelType == 2) {
            user = chatChannel.channelShowUserInfo;
        } else {
            user = chatChannel.showItem != null ? chatChannel.showItem.getUser() : null;
        }
        if (user == null || TextUtils.isEmpty(user.headPic)) {
            avatarView.setDefaultAvatar();
        } else {
            setAvatar(avatarView, user);
        }
    }

    private static void setAvatar(final AvatarView avatarView, final UserInfo userInfo) {
        if (userInfo == null || avatarView == null) {
            return;
        }
        avatarView.setDefaultAvatar();
        avatarView.setCurrentUserId(userInfo.uid);
        ImageUtil.setHeadImage(avatarView.getContext(), userInfo.headPic, avatarView.getAvatarView(), userInfo);
        if (SwitchUtils.lordFrameShow) {
            if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
                final AnimationDrawable animationDrawable = new AnimationDrawable();
                for (int i = 1; i <= userInfo.frameCount; i++) {
                    Glide.with(avatarView.getContext()).load(HeadPicUtil.getFramePath((String) JniController.getInstance().excuteJNIMethod("getNativeFrameFolder", null), userInfo.framePicName, i)).into(new SimpleTarget<Drawable>() { // from class: com.elex.ecg.chatui.helper.AvatarHelper.2
                        @Override // com.bumptech.glide.request.target.Target
                        public /* bridge */ /* synthetic */ void onResourceReady(Object obj, Transition transition) {
                            onResourceReady((Drawable) obj, (Transition<? super Drawable>) transition);
                        }

                        public void onResourceReady(Drawable drawable, Transition<? super Drawable> transition) {
                            animationDrawable.addFrame(drawable, ParseException.INVALID_EMAIL_ADDRESS);
                            if (animationDrawable.getNumberOfFrames() == userInfo.frameCount) {
                                avatarView.setFrameDrawable(animationDrawable);
                                avatarView.startFrameAnimation();
                            }
                        }
                    });
                }
                return;
            }
            avatarView.setFrameDrawable(HeadPicUtil.getHeadFrameDrawable(userInfo.framePicName, userInfo.frameCount));
            avatarView.startFrameAnimation();
            return;
        }
        avatarView.setFrameDrawable(null);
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
        } catch (Exception unused) {
        }
        StringBuilder sb = new StringBuilder();
        sb.append(getChatroomHeadPicPath(context));
        sb.append(getChatroomHeadPicFile(str));
        return new File(sb.toString()).exists();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void runOnUIThread(Context context, final AvatarView avatarView, final Bitmap bitmap) {
        if (context != null) {
            try {
                if (context instanceof Activity) {
                    Activity activity = (Activity) context;
                    if (activity.isFinishing()) {
                        return;
                    }
                    activity.runOnUiThread(new Runnable() { // from class: com.elex.ecg.chatui.helper.AvatarHelper.3
                        @Override // java.lang.Runnable
                        public void run() {
                            avatarView.setAvatarBitmap(bitmap);
                        }
                    });
                }
            } catch (Exception unused) {
            }
        }
    }

    private static int getModResourceId(int i) {
        if (i != 2) {
            if (i == 3) {
                if (SwitchManager.isEnable(Constant.CHAT_SHOW_GM)) {
                    return R.drawable.cs_gmod_headback;
                }
                return -1;
            }
            if (i != 4 && i != 5) {
                return -1;
            }
        }
        return R.drawable.mod;
    }
}
