package com.elex.chatservice.model;

import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Message;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.asm.Opcodes;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.TranslateListener;
import com.elex.chatservice.util.TranslateNewParams;
import com.elex.chatservice.util.TranslatedByLuaResult;
import com.google.android.gms.location.places.Place;
import com.naver.glink.android.sdk.ChannelCodes;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Timer;
import java.util.TimerTask;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.apache.commons.lang3.StringUtils;
import org.apache.http.message.BasicNameValuePair;
import org.apache.http.params.BasicHttpParams;
import org.apache.http.params.HttpConnectionParams;
import org.slf4j.Marker;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateManager {
    private static final String NEW_SERVER_TRANSLATE_AGENT_URL = "https://lx3.cok.elexapp.ccgslb.net/newTranslate1.php";
    private static final String NEW_SERVER_TRANSLATE_URL = "https://translate.elexapp.com/newTranslate1.php";
    private static final String SERVER_TRANSLATE_URL = "https://translate.elexapp.com/translate2.php";
    private static final String TAG = "TranslateManager";
    private static final String TRANSLATE_DEVELOP_URL = "https://translate.elexapp.com/feedback";
    private static TranslateManager _instance = null;
    public static boolean client_translate_company_new = false;
    public static boolean google_server_available = false;
    public static boolean isTranslatedByLuaStart = false;
    public static boolean isUIShow = false;
    public static boolean translateByAgentEnable = false;
    private ExecutorService executorService;
    private List<MsgItem> translateQueue = null;
    private Map<String, List<MsgItem>> translateQueueLua = null;
    private Timer timer = null;
    private TimerTask timerTask = null;
    private long tranlateStartTime = 0;
    private boolean isTranlating = false;
    public String disableLang = "";
    private boolean canTranslateByAgent = true;

    public static TranslateManager getInstance() {
        if (_instance == null) {
            synchronized (TranslateManager.class) {
                if (_instance == null) {
                    _instance = new TranslateManager();
                }
            }
        }
        return _instance;
    }

    private TranslateManager() {
        this.executorService = null;
        this.executorService = Executors.newFixedThreadPool(2, ThreadFactoryUtils.threadFactory(TAG));
        reset();
    }

    public void reset() {
        stopTimer();
        this.translateQueue = new ArrayList();
        this.translateQueueLua = new HashMap();
    }

    public static boolean isNeedTranslateChar(String str) {
        char c;
        if (StringUtils.isNotEmpty(str) && StringUtils.isNumeric(str)) {
            return false;
        }
        char[] charArray = str.toCharArray();
        return charArray.length != 1 || (c = charArray[0]) < 0 || c > 255;
    }

    public static boolean isLangSameAsTargetLang(String str) {
        return StringUtils.isNotEmpty(str) && StringUtils.isNotEmpty(ConfigManager.getInstance().gameLang) && (ConfigManager.getInstance().gameLang.equals(str) || isSameZhLang(str, ConfigManager.getInstance().gameLang));
    }

    public static boolean isSameZhLang(String str, String str2) {
        if (!StringUtils.isNotEmpty(str) || !StringUtils.isNotEmpty(str2)) {
            return false;
        }
        if (isZh_CN(str) && isZh_CN(str2)) {
            return true;
        }
        return isZh_TW(str) && isZh_TW(str2);
    }

    public static boolean isZh_CN(String str) {
        return (StringUtils.isNotEmpty(str) && str.equals("zh-CN")) || str.equals(ChannelCodes.CHINESE_SIMPLIFIED) || str.equals("zh-Hans") || str.equals("zh-CHS");
    }

    public static boolean isZh_TW(String str) {
        return (StringUtils.isNotEmpty(str) && str.equals("zh-TW")) || str.equals(ChannelCodes.CHINESE_TRADITIONAL) || str.equals("zh-Hant") || str.equals("zh-CHT");
    }

    public void enterTranlateQueue(MsgItem msgItem) {
        if (ConfigManager.isAutoTranslateEnable() && msgItem != null) {
            try {
                if (msgItem.isNewMsg || StringUtils.isEmpty(msgItem.msg) || msgItem.canNotShowTranslateQuickActionMenu() || msgItem.isTranslateMsgValid()) {
                    return;
                }
                List<MsgItem> list = this.translateQueue;
                if (list != null && !list.contains(msgItem)) {
                    this.translateQueue.add(msgItem);
                }
                Map<String, List<MsgItem>> map = this.translateQueueLua;
                if (map != null) {
                    if (map.containsKey(msgItem.msg)) {
                        List<MsgItem> list2 = this.translateQueueLua.get(msgItem.msg);
                        if (list2 != null && !list2.contains(msgItem)) {
                            list2.add(msgItem);
                        } else if (list2 == null) {
                            ArrayList arrayList = new ArrayList();
                            arrayList.add(msgItem);
                            this.translateQueueLua.put(msgItem.msg, arrayList);
                        }
                    } else {
                        ArrayList arrayList2 = new ArrayList();
                        arrayList2.add(msgItem);
                        this.translateQueueLua.put(msgItem.msg, arrayList2);
                    }
                }
                if (this.timer == null) {
                    createTimer();
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
    }

    private boolean canTranslateByLua() {
        if (isTranslatedByLuaStart && isUIShow) {
            return true;
        }
        boolean zBooleanValue = ((Boolean) JniController.getInstance().excuteJNIMethod("canTransalteByLua", null)).booleanValue();
        isTranslatedByLuaStart = zBooleanValue;
        return zBooleanValue;
    }

    public void handleTranslateResult(TranslatedByLuaResult translatedByLuaResult) {
        ChatChannel channel;
        List<MsgItem> list = this.translateQueueLua.get(translatedByLuaResult.getOriginalMsg());
        if (list == null || list.size() <= 0) {
            return;
        }
        for (int i = 0; i < list.size(); i++) {
            MsgItem msgItem = list.get(i);
            if (msgItem != null) {
                msgItem.translateMsg = translatedByLuaResult.getTranslatedMsg();
                msgItem.originalLang = translatedByLuaResult.getOriginalLang();
                msgItem.translatedLang = ConfigManager.getInstance().gameLang;
                if (msgItem.hasTranslated()) {
                    msgItem.hasTranslated = true;
                } else {
                    msgItem.hasTranslated = false;
                }
                if ((msgItem.channelType == 2 || msgItem.channelType == 3 || msgItem.channelType == 11) && msgItem.chatChannel != null) {
                    channel = ChannelManager.getInstance().getChannel(msgItem.channelType, msgItem.chatChannel.channelID);
                } else {
                    channel = (msgItem.channelType == 0 || msgItem.channelType == 1 || msgItem.channelType == 7) ? ChannelManager.getInstance().getChannel(msgItem.channelType) : null;
                }
                if (channel != null) {
                    DBManager.getInstance().updateMessage(msgItem, channel.getChatTable());
                }
            }
        }
        this.translateQueueLua.remove(translatedByLuaResult.getOriginalMsg());
        this.isTranlating = false;
    }

    public boolean isInTranslateQueue(String str) {
        Map<String, List<MsgItem>> map = this.translateQueueLua;
        return map != null && map.containsKey(str);
    }

    private void createTimer() {
        if (ConfigManager.autoTranlateMode <= 0) {
            return;
        }
        this.timer = new Timer(ThreadFactoryUtils.timerName(TAG));
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.model.TranslateManager.1
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                String strTranslateNew;
                ChatChannel channel;
                if ((System.currentTimeMillis() - TranslateManager.this.tranlateStartTime >= 5000 || !TranslateManager.this.isTranlating) && ConfigManager.isAutoTranslateEnable() && !TranslateManager.this.translateQueue.isEmpty()) {
                    MsgItem msgItem = (MsgItem) TranslateManager.this.translateQueue.get(0);
                    if (msgItem != null) {
                        TranslateManager.this.tranlateStartTime = System.currentTimeMillis();
                        TranslateManager.this.isTranlating = true;
                        try {
                            String str = msgItem.msg;
                            String str2 = msgItem.msg;
                            boolean zNeedTranslatePreProcess = msgItem.needTranslatePreProcess();
                            if (zNeedTranslatePreProcess) {
                                msgItem.getProcessedMsg();
                            }
                            if (TranslateManager.client_translate_company_new) {
                                strTranslateNew = TranslateManager.this.translateByServer(msgItem.msg, msgItem.getLang());
                            } else {
                                strTranslateNew = TranslateManager.this.translateNew(msgItem.msg, msgItem.getLang());
                            }
                            TranslateNewParams translateNewParams = (TranslateNewParams) JSON.parseObject(strTranslateNew, TranslateNewParams.class);
                            String translateMsg = translateNewParams.getTranslateMsg();
                            String originalLang = translateNewParams.getOriginalLang();
                            if (StringUtils.isNotEmpty(translateMsg) && !translateMsg.startsWith("{\"code\":{")) {
                                msgItem.translateMsg = translateMsg;
                                if (zNeedTranslatePreProcess) {
                                    msgItem.postProcessTranslateMsg();
                                }
                                msgItem.originalLang = originalLang;
                                msgItem.translatedLang = ConfigManager.getInstance().gameLang;
                                if (msgItem.hasTranslated()) {
                                    msgItem.hasTranslated = true;
                                } else {
                                    msgItem.hasTranslated = false;
                                }
                                if ((msgItem.channelType == 2 || msgItem.channelType == 3 || msgItem.channelType == 11) && msgItem.chatChannel != null) {
                                    channel = ChannelManager.getInstance().getChannel(msgItem.channelType, msgItem.chatChannel.channelID);
                                } else {
                                    channel = (msgItem.channelType == 0 || msgItem.channelType == 1 || msgItem.channelType == 7) ? ChannelManager.getInstance().getChannel(msgItem.channelType) : null;
                                }
                                if (channel != null) {
                                    DBManager.getInstance().updateMessage(msgItem, channel.getChatTable());
                                }
                                TranslateManager.this.translateQueue.remove(msgItem);
                                TranslateManager.this.isTranlating = false;
                            }
                        } catch (Exception unused) {
                            TranslateManager.this.translateQueue.remove(msgItem);
                        }
                    }
                    if (TranslateManager.this.translateQueue.isEmpty()) {
                        TranslateManager.this.stopTimer();
                    }
                }
            }
        };
        this.timerTask = timerTask;
        this.timer.schedule(timerTask, 0L, 100L);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void stopTimer() {
        try {
            TimerTask timerTask = this.timerTask;
            if (timerTask != null) {
                timerTask.cancel();
                this.timerTask = null;
            }
            Timer timer = this.timer;
            if (timer != null) {
                timer.cancel();
                this.timer.purge();
                this.timer = null;
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    class TransalteDevelopRunnable implements Runnable {
        private MsgItem msgItem;

        public TransalteDevelopRunnable(MsgItem msgItem) {
            this.msgItem = msgItem;
        }

        @Override // java.lang.Runnable
        public void run() {
            MsgItem msgItem = this.msgItem;
            if (msgItem != null && StringUtils.isNotEmpty(msgItem.msg) && StringUtils.isNotEmpty(this.msgItem.translateMsg) && StringUtils.isNotEmpty(this.msgItem.originalLang)) {
                TranslateManager.this.translateDevelop(this.msgItem.msg, this.msgItem.translateMsg, this.msgItem.originalLang);
            }
        }
    }

    class TranslateRunnable implements Runnable {
        private Handler handler;
        private MsgItem msgItem;

        public TranslateRunnable(MsgItem msgItem, Handler handler) {
            this.msgItem = msgItem;
            this.handler = handler;
        }

        @Override // java.lang.Runnable
        public void run() {
            MsgItem msgItem;
            boolean zNeedTranslatePreProcess;
            String translateMsg;
            String originalLang;
            try {
                try {
                    String str = this.msgItem.msg;
                    String str2 = this.msgItem.msg;
                    zNeedTranslatePreProcess = this.msgItem.needTranslatePreProcess();
                    if (zNeedTranslatePreProcess) {
                        this.msgItem.getProcessedMsg();
                    }
                    TranslateNewParams translateNewParams = (TranslateNewParams) JSON.parseObject(TranslateManager.client_translate_company_new ? TranslateManager.this.translateByServer(this.msgItem.msg, this.msgItem.getLang()) : TranslateManager.this.translateNew(this.msgItem.msg, this.msgItem.getLang()), TranslateNewParams.class);
                    translateMsg = translateNewParams.getTranslateMsg();
                    originalLang = translateNewParams.getOriginalLang();
                } catch (Exception e) {
                    SDKLog.e("TranslateRunnable", "run err:" + e);
                    msgItem = this.msgItem;
                    if (msgItem == null) {
                        return;
                    }
                }
                if (!StringUtils.isEmpty(translateMsg) && !translateMsg.startsWith("{\"code\":{")) {
                    if (this.msgItem.isTranlateDisable() || this.msgItem.isOriginalSameAsTargetLang()) {
                        this.msgItem.hasTranslated = false;
                    } else {
                        this.msgItem.hasTranslated = true;
                    }
                    this.msgItem.translateMsg = translateMsg;
                    if (zNeedTranslatePreProcess) {
                        this.msgItem.postProcessTranslateMsg();
                    }
                    this.msgItem.originalLang = originalLang;
                    this.msgItem.translatedLang = ConfigManager.getInstance().gameLang;
                    ChatChannel channel = ((this.msgItem.channelType == 2 || this.msgItem.channelType == 3 || this.msgItem.channelType == 11) && this.msgItem.chatChannel != null) ? ChannelManager.getInstance().getChannel(this.msgItem.channelType, this.msgItem.chatChannel.channelID) : (this.msgItem.channelType == 0 || this.msgItem.channelType == 1 || this.msgItem.channelType == 7) ? ChannelManager.getInstance().getChannel(this.msgItem.channelType) : null;
                    if (channel != null) {
                        DBManager.getInstance().updateMessage(this.msgItem, channel.getChatTable());
                    }
                    if (this.handler != null) {
                        this.msgItem.hasTranslated = true;
                        this.msgItem.isTranslatedByForce = true;
                        this.msgItem.hasTranslatedByForce = true;
                        Message message = new Message();
                        Bundle bundle = new Bundle();
                        bundle.putString("translateMsg", this.msgItem.translateMsg);
                        message.setData(bundle);
                        this.handler.sendMessage(message);
                    }
                    msgItem = this.msgItem;
                    if (msgItem == null) {
                        return;
                    }
                    msgItem.isTranslating = false;
                    return;
                }
                if (this.handler != null) {
                    Message message2 = new Message();
                    Bundle bundle2 = new Bundle();
                    bundle2.putString("translateMsg", "");
                    message2.setData(bundle2);
                    this.handler.sendMessage(message2);
                }
                MsgItem msgItem2 = this.msgItem;
                if (msgItem2 != null) {
                    msgItem2.isTranslating = false;
                }
            } catch (Throwable th) {
                MsgItem msgItem3 = this.msgItem;
                if (msgItem3 != null) {
                    msgItem3.isTranslating = false;
                }
                throw th;
            }
        }
    }

    public String translateDevelop(String str, String str2, String str3) {
        try {
            BasicHttpParams basicHttpParams = new BasicHttpParams();
            HttpConnectionParams.setConnectionTimeout(basicHttpParams, 20000);
            HttpConnectionParams.setSoTimeout(basicHttpParams, 20000);
            ArrayList arrayList = new ArrayList();
            BasicNameValuePair basicNameValuePair = new BasicNameValuePair("sc", str);
            String translateLang = getInstance().getTranslateLang(str3);
            BasicNameValuePair basicNameValuePair2 = new BasicNameValuePair("sf", translateLang);
            String translateLang2 = getInstance().getTranslateLang(ConfigManager.getInstance().gameLang);
            BasicNameValuePair basicNameValuePair3 = new BasicNameValuePair("tf", translateLang2);
            BasicNameValuePair basicNameValuePair4 = new BasicNameValuePair("tc", str2);
            String string = Long.toString(System.currentTimeMillis());
            BasicNameValuePair basicNameValuePair5 = new BasicNameValuePair("t", string);
            String mD5Str = HeadPicUtil.MD5.getMD5Str(translateLang + translateLang2 + string + "feedback@cok");
            BasicNameValuePair basicNameValuePair6 = new BasicNameValuePair("sig", mD5Str);
            arrayList.add(basicNameValuePair);
            arrayList.add(basicNameValuePair2);
            arrayList.add(basicNameValuePair3);
            arrayList.add(basicNameValuePair4);
            arrayList.add(basicNameValuePair5);
            arrayList.add(basicNameValuePair6);
            Response responseExecute = HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().url(new Uri.Builder().encodedPath(TRANSLATE_DEVELOP_URL).appendQueryParameter("sc", str).appendQueryParameter("sf", translateLang).appendQueryParameter("tf", translateLang2).appendQueryParameter("ch", "cok").appendQueryParameter("t", string).appendQueryParameter("sig", mD5Str).toString()).post(RequestBody.create(HttpManager.JSON, "")).build()).execute();
            if (!responseExecute.isSuccessful()) {
                return "";
            }
            return responseExecute.body().string();
        } catch (Exception e) {
            e.printStackTrace();
            return str;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:12:0x0038  */
    /* JADX WARN: Removed duplicated region for block: B:32:0x013c  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public java.lang.String translateByServer(java.lang.String r22, java.lang.String r23) {
        /*
            Method dump skipped, instruction units count: 322
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.TranslateManager.translateByServer(java.lang.String, java.lang.String):java.lang.String");
    }

    public String translateNew(String str, String str2) {
        try {
            BasicHttpParams basicHttpParams = new BasicHttpParams();
            HttpConnectionParams.setConnectionTimeout(basicHttpParams, 20000);
            HttpConnectionParams.setSoTimeout(basicHttpParams, 20000);
            ArrayList arrayList = new ArrayList();
            BasicNameValuePair basicNameValuePair = new BasicNameValuePair("sc", str);
            String translateLang = getInstance().getTranslateLang(str2);
            BasicNameValuePair basicNameValuePair2 = new BasicNameValuePair("sf", translateLang);
            String str3 = "[\"" + getInstance().getTranslateLang(ConfigManager.getInstance().gameLang) + "\"]";
            BasicNameValuePair basicNameValuePair3 = new BasicNameValuePair("tf", str3);
            BasicNameValuePair basicNameValuePair4 = new BasicNameValuePair("ch", "cok");
            String string = Long.toString(System.currentTimeMillis());
            BasicNameValuePair basicNameValuePair5 = new BasicNameValuePair("t", string);
            String mD5Str = HeadPicUtil.MD5.getMD5Str(str + translateLang + str3 + "cok" + string + "jv89#klnme_*@");
            BasicNameValuePair basicNameValuePair6 = new BasicNameValuePair("sig", mD5Str);
            arrayList.add(basicNameValuePair);
            arrayList.add(basicNameValuePair2);
            arrayList.add(basicNameValuePair3);
            arrayList.add(basicNameValuePair4);
            arrayList.add(basicNameValuePair5);
            arrayList.add(basicNameValuePair6);
            Response responseExecute = HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().url(new Uri.Builder().encodedPath(SERVER_TRANSLATE_URL).appendQueryParameter("sc", str).appendQueryParameter("sf", translateLang).appendQueryParameter("tf", str3).appendQueryParameter("ch", "cok").appendQueryParameter("t", string).appendQueryParameter("sig", mD5Str).toString()).post(RequestBody.create(HttpManager.JSON, "")).build()).execute();
            return responseExecute.isSuccessful() ? responseExecute.body().string() : "";
        } catch (Exception e) {
            e.printStackTrace();
            return str;
        }
    }

    public void loadTranslation(MsgItem msgItem, final TranslateListener translateListener) {
        if (msgItem == null || StringUtils.isEmpty(msgItem.msg) || msgItem.canNotShowTranslateQuickActionMenu() || msgItem.isTranslateMsgValid()) {
            if (msgItem != null) {
                msgItem.isTranslating = false;
            }
            if (translateListener != null) {
                translateListener.onTranslateFinish("");
                return;
            }
            return;
        }
        Handler handler = translateListener != null ? new Handler() { // from class: com.elex.chatservice.model.TranslateManager.2
            @Override // android.os.Handler
            public void handleMessage(Message message) {
                try {
                    super.handleMessage(message);
                    String string = message.getData().getString("translateMsg");
                    TranslateListener translateListener2 = translateListener;
                    if (translateListener2 != null) {
                        translateListener2.onTranslateFinish(string);
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        } : null;
        ExecutorService executorService = this.executorService;
        if (executorService != null) {
            executorService.execute(new TranslateRunnable(msgItem, handler));
        }
    }

    public void submitTranslateDevelop(MsgItem msgItem) {
        ExecutorService executorService;
        if (ChatServiceController.translateDevelopEnable && (executorService = this.executorService) != null) {
            executorService.execute(new TransalteDevelopRunnable(msgItem));
        }
    }

    public String getTranslateLang(String str) {
        if (isZh_CN(str)) {
            return "zh-Hans";
        }
        return isZh_TW(str) ? "zh-Hant" : str;
    }

    public String getTranslateLangForGoogle(String str) {
        if (isZh_CN(str)) {
            return "zh-CN";
        }
        return isZh_TW(str) ? "zh-TW" : str;
    }

    public String generateToken(String str, String str2, String str3) {
        int i;
        int i2;
        int i3;
        int length = str3.length();
        long[] jArr = new long[length * 3];
        int i4 = 0;
        int i5 = 0;
        while (i4 < length) {
            int iCodePointAt = str3.codePointAt(i4);
            if (128 > iCodePointAt) {
                jArr[i5] = iCodePointAt;
                i5++;
            } else {
                if (2048 > iCodePointAt) {
                    i2 = i5 + 1;
                    jArr[i5] = (iCodePointAt >> 6) | Opcodes.CHECKCAST;
                } else {
                    if (55296 == (iCodePointAt & 64512) && (i3 = i4 + 1) < length && 56320 == (64512 & str3.codePointAt(i3))) {
                        iCodePointAt = (str3.codePointAt(i3) & Place.TYPE_SUBLOCALITY_LEVEL_1) + ((iCodePointAt & Place.TYPE_SUBLOCALITY_LEVEL_1) << 10) + 65536;
                        int i6 = i5 + 1;
                        jArr[i5] = (iCodePointAt >> 18) | 240;
                        i = i5 + 2;
                        jArr[i6] = ((iCodePointAt >> 12) & 63) | 128;
                        i4 = i3;
                    } else {
                        int i7 = i5 + 1;
                        jArr[i5] = (iCodePointAt >> 12) | 224;
                        i = i5 + 2;
                        jArr[i7] = ((iCodePointAt >> 6) & 63) | 128;
                    }
                    i2 = i;
                }
                i5 = i2 + 1;
                jArr[i2] = (iCodePointAt & 63) | 128;
            }
            i4++;
        }
        long jProcessToken = 406398;
        for (int i8 = 0; i8 < i5; i8++) {
            jProcessToken = processToken(jProcessToken + jArr[i8], "+-a^+6");
        }
        long jProcessToken2 = processToken(jProcessToken, "+-3^+b+-f") ^ 2087938574;
        if (0 > jProcessToken2) {
            jProcessToken2 = (int) ((jProcessToken2 & 2147483647L) + 2147483648L);
        }
        long jPow = jProcessToken2 % ((long) ((int) Math.pow(10.0d, 6.0d)));
        return jPow + InstructionFileId.DOT + (jPow ^ 406398);
    }

    private long processToken(long j, String str) {
        int i = 0;
        while (i < str.length() - 2) {
            int i2 = i + 2;
            int i3 = i + 3;
            String strSubstring = str.substring(i2, i3);
            long jCodePointAt = StringUtils.isNumeric(strSubstring) ? Integer.parseInt(strSubstring) : 0L;
            if (strSubstring.compareTo("a") >= 0) {
                jCodePointAt = strSubstring.codePointAt(0) - 87;
            }
            long jShr32 = shr32(j, jCodePointAt);
            int i4 = i + 1;
            if (!str.substring(i4, i2).equals(Marker.ANY_NON_NULL_MARKER)) {
                jShr32 = j << ((int) jCodePointAt);
            }
            j = str.substring(i, i4).equals(Marker.ANY_NON_NULL_MARKER) ? (j + jShr32) & 4294967295L : j ^ jShr32;
            i = i3;
        }
        return j;
    }

    private long shr32(long j, long j2) {
        if (j2 <= 0) {
            return j;
        }
        if (j2 >= 32) {
            return 0L;
        }
        String binaryString = Long.toBinaryString(j);
        int length = binaryString.length();
        if (length > 32) {
            binaryString = binaryString.substring(length - 32, 32);
        } else if (length < 32) {
            binaryString = formatStr(32 - length, binaryString);
        }
        return Long.valueOf(binaryString.substring(0, 32 - ((int) j2)), 2).longValue();
    }

    private String formatStr(int i, String str) {
        StringBuilder sb = new StringBuilder();
        for (int i2 = 0; i2 < i; i2++) {
            sb.append("0");
        }
        sb.append(str);
        return sb.toString();
    }
}
