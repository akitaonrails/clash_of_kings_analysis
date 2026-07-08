package com.elex.chatservice.ndk;

import android.graphics.Rect;
import android.util.Log;
import androidx.core.content.FileProvider;
import com.elex.chatservice.admob.AdMobApi;
import com.elex.chatservice.admob.AdMobDot;
import com.elex.chatservice.admob.AdMobManager;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.chatui.chatfloat.ChatFloatManager;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.ImageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.ChatServiceManager;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.chatui.message.MessageClickManager;
import com.elex.chatservice.chatui.video.SplashVideoManager;
import com.elex.chatservice.chatui.video.VideoManager;
import com.elex.chatservice.chatui.video.impl.PlayerGuideVideoInfo;
import com.elex.chatservice.chatui.video.impl.PlayerGuideVideoPlayer;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.CrossServiceChatManager;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.net.PingManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.GooglePlayStore;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.VibratorHelper;
import com.elex.chatservice.util.VideoPlayer;
import com.elex.chatservice.verify.VerifiedManager;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes3.dex */
public class ECGNaviteAdapter {
    private static final String TAG = "ECGNaviteAdapter";

    private static class Instance {
        public static final ECGNaviteAdapter instance = new ECGNaviteAdapter();

        private Instance() {
        }
    }

    public static ECGNaviteAdapter getInstance() {
        return Instance.instance;
    }

    private ECGNaviteAdapter() {
    }

    public static void playVideo(String str, float f, float f2, float f3, float f4) {
        StringBuilder sb = new StringBuilder("playVideo url:");
        sb.append(str == null ? "" : str);
        sb.append(", x:");
        sb.append(f);
        sb.append(", y:");
        sb.append(f2);
        sb.append(", w:");
        sb.append(f3);
        sb.append(", h:");
        sb.append(f4);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, sb.toString());
        VideoPlayer.playVideo(str, f, f2, f3, f4);
    }

    public static void stopVideo() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        VideoPlayer.stopVideo();
    }

    public static void setFormatMessageDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ECGNativeSwitch.sFormatMessageDisable = z;
    }

    public static void setTimeLineDisable(boolean z, boolean z2) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "cropDisable", Boolean.valueOf(z), "translateDisable", Boolean.valueOf(z2));
        ECGNativeSwitch.sTimeLineCropDisable = z;
        ECGNativeSwitch.sTimeLineTranslateDisable = z2;
    }

    public static void setCommentOptDisable(boolean z) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "disable", Boolean.valueOf(z));
        ECGNativeSwitch.sTimeLineCommentOptDisable = z;
    }

    public static void setScreenShotEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ECGNativeSwitch.sScreenShotEnable = z;
    }

    public static void setEnvelopeMessageEnable(boolean z) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "enable", Boolean.valueOf(z));
        ECGNativeSwitch.sEnvelopeMessageEnable = z;
    }

    public static boolean jumpAppStoreToComment() {
        return GooglePlayStore.jumpAppStoreToComment();
    }

    public static void showComplaintView() {
        GooglePlayStore.showComplaintDialog();
    }

    public static void singleChatSendMessageToUser(String str, String str2, String str3) {
        WebSocketManager.getInstance().singleChatSendMessageToUser(str, str2, str3);
    }

    public static void initSwitch(Object obj) {
        ChatServiceManager.initChatService(obj);
    }

    public static void feedbackWithType(int i) {
        VibratorHelper.feedbackWithType(i);
    }

    public static void translate(String str, String str2, String str3) {
        TranslateHelper.translate(str, str2, str3);
    }

    public static void changePushStatus(int i, int i2) {
        if (i == 8) {
            ConfigManager.getInstance().getUserSetting().setAlliancePush(i2 != 0);
        }
    }

    public static void createJoinServiceGroupChat(String str, String str2, String str3) {
        CrossServiceChatManager.getInstance().createGroup(str2, str, str3);
    }

    public static void joinApplyJoinServiceGroupChat(String str, String str2) {
        CrossServiceChatManager.getInstance().joinGroup(str2, str);
    }

    public static void notifyUserSettingSwitchChange(String str, boolean z) {
        SDKLog.d(TAG, "switchKey:" + str + "switchStatus:" + z);
        SwitchManager.setNativeSwitch(str, z);
        if (Constant.CHAT_UI_SETTING.equals(str) || Constant.CHAT_NEW_SETTING.equals(str)) {
            ChatUIManager.getInstance().setChatUI(z);
        }
    }

    public static void initConfigGoogleMobileAds(String str) {
        SDKLog.d(TAG, "initConfigGoogleMobileAds");
        AdMobManager.getInstance().initAdMob(str);
    }

    public static boolean isCanPlayGoogleAds() {
        boolean zIsCanShowAdMob = AdMobManager.getInstance().isCanShowAdMob();
        SDKLog.d(TAG, "isCanShowAdMob:" + zIsCanShowAdMob);
        return zIsCanShowAdMob;
    }

    public static void playGoogleAdvertise() {
        AdMobManager.getInstance().showAdMob(UIManager.getGameActivity(), new AdMobApi.OnPlayListener() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.1
            @Override // com.elex.chatservice.admob.AdMobApi.OnPlayListener
            public void onPlayResult(String str, final boolean z, int i) {
                ECGReflectAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.1.1
                    @Override // java.lang.Runnable
                    public void run() {
                        if (z) {
                            ECGNativeJniAdapter.rewardUserAfterPlayAdvertise();
                        }
                        ECGNativeJniAdapter.playInsideRewerdVideoFinishCallBack(z ? 1 : 0, 1);
                    }
                });
            }
        });
    }

    public static void initAdMob(String str) {
        final long jCurrentTimeMillis = System.currentTimeMillis();
        AdMobDot.adMobInit(str);
        AdMobManager.getInstance().initAdMob(str, new AdMobApi.OnLoadListener() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.2
            @Override // com.elex.chatservice.admob.AdMobApi.OnLoadListener
            public void onLoadResult(final String str2, boolean z, int i) {
                SDKLog.d(ECGNaviteAdapter.TAG, "onLoadResult unitId:" + str2 + ", result:" + z + ", errorCode:" + i);
                if (z) {
                    ECGReflectAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.2.1
                        @Override // java.lang.Runnable
                        public void run() {
                            ECGNativeJniAdapter.onAdMobLoadFinish(str2);
                        }
                    });
                }
                AdMobDot.adMobIniResult(str2, z, System.currentTimeMillis() - jCurrentTimeMillis, i);
            }
        });
    }

    public static boolean isCanShowAdMob(String str) {
        boolean zIsCanShowAdMob = AdMobManager.getInstance().isCanShowAdMob(str);
        SDKLog.d(TAG, "isCanShowAdMob:" + zIsCanShowAdMob + ", unitId:" + str);
        return zIsCanShowAdMob;
    }

    public static void showAdMob(String str) {
        AdMobDot.adMobPlay(str);
        AdMobManager.getInstance().showAdMob(UIManager.getGameActivity(), str, new AdMobApi.OnPlayListener() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.3
            @Override // com.elex.chatservice.admob.AdMobApi.OnPlayListener
            public void onPlayResult(final String str2, final boolean z, int i) {
                ECGReflectAdapter.runOnGLThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.3.1
                    @Override // java.lang.Runnable
                    public void run() {
                        ECGNativeJniAdapter.onAdMobPlayFinish(str2, z ? 1 : 0, 1);
                    }
                });
                AdMobDot.adMobPlayResult(str2, z, i);
            }
        });
    }

    public static void initIPPingResponse(String str) {
        PingManager.getInstance().queryPingList(str);
    }

    public static void stopIPPingResponse() {
        PingManager.getInstance().stopPing();
    }

    public static void showRealNameAuthView(final boolean z) {
        if (VideoManager.getInstance().getSplashManager().isSplashPlayed()) {
            VideoManager.getInstance().getSplashManager().addSplashFinishListener(new SplashVideoManager.Listener() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.4
                @Override // com.elex.chatservice.chatui.video.SplashVideoManager.Listener
                public void onSplashFinish() {
                    VerifiedManager.showVerifiedDialog(z);
                }
            });
        } else {
            VerifiedManager.showVerifiedDialog(z);
        }
    }

    public static void closeRealNameAuthView() {
        VerifiedManager.closeVerifiedDialog();
    }

    public static boolean isCanOpenChat() {
        boolean z = ChatServiceManager.hasInitChatService() && ChatUIManager.getInstance().hasInitChatUI();
        SDKLog.d(TAG, "isCanOpenChat result:" + z);
        SDKLog.d(TAG, "isInSkyOrHolyLandBattleRoom result:" + ChatServiceController.getInstance().isInSkyOrHolyLandBattleRoom());
        return z && ChatServiceController.getInstance().isInSkyOrHolyLandBattleRoom();
    }

    public static boolean doNotPlaylaunchVideoSwitch() {
        return !VideoManager.getInstance().getSplashManager().isSplashEnable();
    }

    public static void playInsideRewardVideo(String str) {
        VideoManager.getInstance().getAdMobManger().playAdMobVideo(str);
    }

    public static void sendMessageCommonMethod(String str) {
        CommonMessageHelper.sendCommonMessage(str);
    }

    public static String getRecentContactListData(int i) {
        String recentContactListData = ChannelUtils.getRecentContactListData(i);
        SDKLog.d(TAG, "getRecentContactListData count: " + i + ", result: " + recentContactListData);
        return recentContactListData;
    }

    public static void notifyPayResult(String str) {
        SDKLog.d(TAG, "notifyPayResult resultJson: " + str);
        RedPackageManager.getInstance().notifyPayResult(str);
    }

    public static void notifNativeShowPrompt(String str, boolean z) {
        NativeDialogHelper.showDialog(str, true);
    }

    public static void notifRedPacketReceiveDetailData(int i, String str) {
        SDKLog.d(TAG, "REDPACKAGE notifRedPacketReceiveDetailData");
        RedPackageManager.getInstance().notifyRedPackageDetail(i, str);
    }

    public static void saveImageToPhotoAlbum(String str) {
        ImageHelper.insertImage(ChatServiceController.hostActivity, str, new ImageHelper.Listener() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.5
            @Override // com.elex.chatservice.chatui.helper.ImageHelper.Listener
            public void onResult(boolean z) {
                ECGNativeJniWrapper.saveImageToPhotoAlbumResult(z);
            }
        });
    }

    public static void notifyClickGameShareMessageResult(String str, boolean z, String str2) {
        MessageClickManager.getInstance().onHandlerGameWaitClickResult(str, z, str2);
    }

    public static void openSmallWindowChatView(String str, float f, float f2, float f3, float f4) {
        StringBuilder sb = new StringBuilder("openSmallWindowChatView teamId:");
        sb.append(str == null ? "" : str);
        sb.append(", x:");
        sb.append(f);
        sb.append(", y:");
        sb.append(f2);
        sb.append(", w:");
        sb.append(f3);
        sb.append(", h:");
        sb.append(f4);
        SDKLog.d(TAG, sb.toString());
        if (ChatServiceController.hostActivity == null || ChatServiceController.hostActivity.isFinishing()) {
            return;
        }
        ChatFloatManager.getInstance().showChatFloat(ChatServiceController.hostActivity, str, f, f2, f3, f4);
    }

    public static void closeSmallWindowChatView() {
        SDKLog.d(TAG, "closeSmallWindowChatView");
        if (ChatServiceController.hostActivity == null || ChatServiceController.hostActivity.isFinishing()) {
            return;
        }
        ChatFloatManager.getInstance().hideChatFloat(ChatServiceController.hostActivity);
    }

    public static void setNotifyKnightTeamLatestMessage(boolean z) {
        SDKLog.d(TAG, "setNotifyKnightTeamLatestMessage:" + z);
        ChatFloatManager.getInstance().setNotifyKnightTeamLatestMessage(z);
    }

    public static void beRejectedAlliance() {
        SDKLog.d(TAG, "beRejectedAlliance");
        ServiceInterface.resetPlayerIsInAlliance(true);
    }

    public static void buglyLog(int i, String str, String str2) {
        try {
            SDKLog.d(TAG, "buglyLog level:" + i + ", tag:" + str + ", log:" + str2);
            Class.forName("org.hcg.IF.crash.CrashReportManager").getMethod("buglyLog", Integer.TYPE, String.class, String.class).invoke(null, Integer.valueOf(i), str, str2);
        } catch (Exception unused) {
        }
    }

    public static void handleCampIdChange(String str) {
        ServiceInterface.joinSaCamp(str);
    }

    public static void setSectForceInfo(String str, long j) {
        ServiceInterface.joinSectForce(str, j);
    }

    public static void accessBattlefieldChatServer(int i, int i2, int i3, String str) {
        SDKLog.d(TAG, "accessBattlefieldChatServer:accessType:" + i + " battleType:" + i2 + " campId:" + i3 + " battleId:" + str);
        ServiceInterface.setBattleInfo(i, i2, i3, str);
    }

    public static void showForceNoticeMessage(String str) {
        ServiceInterface.pendIngShowFloatNotice(1001, str);
    }

    public static void playNewPlayerGuideVideo(String str, float f, float f2, float f3, float f4) {
        StringBuilder sb = new StringBuilder("playVideo url:");
        sb.append(str == null ? "" : str);
        sb.append(", x:");
        sb.append(f);
        sb.append(", y:");
        sb.append(f2);
        sb.append(", w:");
        sb.append(f3);
        sb.append(", h:");
        sb.append(f4);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, sb.toString());
        Log.i(TAG, "play Guide Video");
        if (SwitchManager.isEnable(Constant.PLAYER_GUIDE_SWITCH_ANDROID)) {
            ECGNativeJniWrapper.playNewPlayerGuideVideoFinish(PlayerGuideVideoPlayer.PGVideoCode.SWITCHOFF.code);
            return;
        }
        File file = new File(ChatServiceController.hostActivity.getCacheDir(), "player_guide_video");
        if (!file.exists()) {
            file.mkdirs();
        }
        String str2 = file.getAbsolutePath() + "/" + new File(str).getName();
        Deposit(file.getAbsolutePath(), str);
        final PlayerGuideVideoInfo playerGuideVideoInfo = new PlayerGuideVideoInfo(FileProvider.getUriForFile(ChatServiceController.hostActivity, ChatServiceController.hostActivity.getPackageName() + ".fileprovider", new File(str2)), new Rect((int) f, (int) f2, (int) f3, (int) f4), str2);
        if (ChatServiceController.hostActivity != null) {
            ChatServiceController.hostActivity.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.ndk.ECGNaviteAdapter.6
                @Override // java.lang.Runnable
                public void run() {
                    PlayerGuideVideoPlayer playerGuideVideoPlayer = new PlayerGuideVideoPlayer();
                    VideoManager.getInstance().setPlayerGuideVideoPlayer(playerGuideVideoPlayer);
                    playerGuideVideoPlayer.showVideo(ChatServiceController.hostActivity, playerGuideVideoInfo);
                    playerGuideVideoPlayer.playVideo();
                }
            });
        } else {
            SDKLog.e(TAG, "playNewPlayerGuideVideo:Activity is null");
            ECGNativeJniWrapper.playNewPlayerGuideVideoFinish(PlayerGuideVideoPlayer.PGVideoCode.UNKNOW.code);
        }
    }

    public static void joinOrLeaveOBWatchBattleChatChannel(String str, boolean z, boolean z2) {
        Log.d(TAG, String.format("call joinOrLeaveOBWatchBattleChatChannel from cpp,params:roomId:%s", str));
        Log.d(TAG, "isTestEnv:" + z + "\n isLeave:" + z2);
        if (z) {
            str = "test_" + str;
        }
        if (z2) {
            ServiceInterface.leaveOBChannel(str);
        } else {
            ServiceInterface.joinOBChannel(str);
        }
    }

    private static Boolean Deposit(String str, String str2) {
        try {
            File file = new File(str + "/" + str2.substring(str2.lastIndexOf("/")));
            String strSubstring = str2.substring(str2.startsWith("/assets") ? 8 : str2.startsWith("assets") ? 7 : 0);
            Log.d(TAG, "playNewPlayerGuideVideo：Assets file name:" + strSubstring);
            if (file.exists()) {
                Log.i(TAG, "file already exits");
            } else {
                InputStream inputStreamOpen = ChatServiceController.hostActivity.getApplication().getAssets().open(strSubstring);
                File file2 = new File(str);
                if (!file2.exists()) {
                    file2.mkdirs();
                }
                FileOutputStream fileOutputStream = new FileOutputStream(file);
                byte[] bArr = new byte[1024];
                while (true) {
                    int i = inputStreamOpen.read(bArr);
                    if (i <= 0) {
                        break;
                    }
                    fileOutputStream.write(bArr, 0, i);
                }
                fileOutputStream.flush();
                fileOutputStream.close();
                inputStreamOpen.close();
            }
            return true;
        } catch (IOException e) {
            Log.e(TAG, "playNewPlayerGuideVideo:Video is not found\n" + e.getMessage());
            if (e instanceof FileNotFoundException) {
                SDKLog.e(TAG, "playNewPlayerGuideVideo:Video is not found");
                ECGNativeJniWrapper.playNewPlayerGuideVideoFinish(PlayerGuideVideoPlayer.PGVideoCode.VIDEO_NOT_FOUND.code);
            }
            return false;
        }
    }
}
