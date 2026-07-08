package com.elex.chatservice.translate;

import android.database.sqlite.SQLiteDatabase;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.AutoTranslateConfig;
import com.elex.chatservice.config.ChatSetting;
import com.elex.chatservice.config.ConfigManager;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.translate.MultiTranslate;
import com.elex.chatservice.translate.Translate;
import com.google.common.base.Ascii;
import com.naver.glink.android.sdk.ChannelCodes;
import java.io.UnsupportedEncodingException;
import java.math.BigInteger;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateHelper {
    private static final String TAG = "TranslateHelper";
    private static boolean sInChat = false;

    public static void setInChat(boolean z) {
        sInChat = z;
    }

    public static boolean isInChatTranslate() {
        if (SwitchManager.isDisable(Constant.CHAT_AUTO_TRANSLATE)) {
            return false;
        }
        return sInChat;
    }

    public static void translate(MsgItem msgItem, Translate.Listener listener) {
        if (msgItem != null) {
            try {
                if (isTranslateEnable(msgItem)) {
                    int i = msgItem.channelType;
                    String str = "";
                    if (msgItem.chatChannel != null) {
                        str = msgItem.chatChannel.channelID;
                    }
                    translate(i, str, msgItem, listener);
                    return;
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "translate err:", e);
                return;
            }
        }
        if (listener != null) {
            listener.onTranslateError(null);
        }
    }

    public static void translate(int i, String str, final MsgItem msgItem, final Translate.Listener listener) {
        try {
            MultiTranslateEntry multiTranslateEntryWrapTranslate = wrapTranslate(i, str, msgItem);
            if (multiTranslateEntryWrapTranslate != null) {
                TranslateManager.getInstance().translate(multiTranslateEntryWrapTranslate, new MultiTranslate.Listener() { // from class: com.elex.chatservice.translate.TranslateHelper.1
                    @Override // com.elex.chatservice.translate.MultiTranslate.Listener
                    public void onTranslateComplete(MultiTranslateEntry multiTranslateEntry, MultiTranslateResult multiTranslateResult) {
                        TranslateResult translateResultOnHandlerTranslateResult = TranslateHelper.onHandlerTranslateResult(msgItem, multiTranslateEntry, multiTranslateResult);
                        Translate.Listener listener2 = listener;
                        if (listener2 != null) {
                            listener2.onTranslateComplete(null, translateResultOnHandlerTranslateResult);
                        }
                    }

                    @Override // com.elex.chatservice.translate.MultiTranslate.Listener
                    public void onTranslateError(MultiTranslateEntry multiTranslateEntry) {
                        Translate.Listener listener2 = listener;
                        if (listener2 != null) {
                            listener2.onTranslateError(null);
                        }
                    }
                });
            } else if (listener != null) {
                listener.onTranslateError(null);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "translate err:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Removed duplicated region for block: B:39:0x009e  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static com.elex.chatservice.translate.TranslateResult onHandlerTranslateResult(com.elex.chatservice.model.MsgItem r7, com.elex.chatservice.translate.MultiTranslateEntry r8, com.elex.chatservice.translate.MultiTranslateResult r9) {
        /*
            java.util.ArrayList r8 = new java.util.ArrayList
            r8.<init>()
            r0 = 0
            java.lang.String r1 = "ecg_message_update_op_disable_android"
            if (r9 == 0) goto Lac
            java.util.List r2 = r9.getData()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            if (r2 != 0) goto L12
            goto Lac
        L12:
            java.util.HashMap r2 = new java.util.HashMap     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            r2.<init>()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.lang.String r3 = r7.getOriginal()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            boolean r4 = android.text.TextUtils.isEmpty(r3)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            if (r4 != 0) goto L24
            r2.put(r3, r7)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
        L24:
            java.util.List r3 = r9.getData()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.util.Iterator r3 = r3.iterator()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
        L2c:
            boolean r4 = r3.hasNext()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            if (r4 == 0) goto L87
            java.lang.Object r4 = r3.next()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            com.elex.chatservice.translate.TranslateData r4 = (com.elex.chatservice.translate.TranslateData) r4     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.lang.String r5 = r4.getTranslateText()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            boolean r5 = android.text.TextUtils.isEmpty(r5)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            if (r5 == 0) goto L43
            goto L2c
        L43:
            java.lang.String r5 = r4.getOriginalText()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            boolean r6 = android.text.TextUtils.isEmpty(r5)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            if (r6 == 0) goto L4e
            goto L2c
        L4e:
            java.lang.Object r5 = r2.get(r5)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            com.elex.chatservice.model.MsgItem r5 = (com.elex.chatservice.model.MsgItem) r5     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            if (r5 != 0) goto L57
            goto L2c
        L57:
            java.lang.String r2 = r4.getOriginalLang()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.lang.String r3 = r9.getTargetLang()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.lang.String r5 = r4.getTranslateText()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            boolean r2 = r7.setTranslate(r2, r3, r5)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            if (r2 == 0) goto L6c
            r8.add(r7)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
        L6c:
            com.elex.chatservice.translate.TranslateResult r7 = new com.elex.chatservice.translate.TranslateResult     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.lang.String r2 = r4.getOriginalLang()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.lang.String r9 = r9.getTargetLang()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            java.lang.String r3 = r4.getTranslateText()     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            r7.<init>(r2, r9, r3)     // Catch: java.lang.Throwable -> L8e java.lang.Exception -> L90
            boolean r9 = com.elex.chatservice.gswitch.SwitchManager.isDisable(r1)
            if (r9 == 0) goto L86
            updateMessageTranslate(r8)
        L86:
            return r7
        L87:
            boolean r7 = com.elex.chatservice.gswitch.SwitchManager.isDisable(r1)
            if (r7 == 0) goto La1
            goto L9e
        L8e:
            r7 = move-exception
            goto La2
        L90:
            r7 = move-exception
            java.lang.String r9 = "TranslateHelper"
            java.lang.String r2 = "onHandlerTranslateResult err:"
            com.elex.chatservice.chatui.log.SDKLog.e(r9, r2, r7)     // Catch: java.lang.Throwable -> L8e
            boolean r7 = com.elex.chatservice.gswitch.SwitchManager.isDisable(r1)
            if (r7 == 0) goto La1
        L9e:
            updateMessageTranslate(r8)
        La1:
            return r0
        La2:
            boolean r9 = com.elex.chatservice.gswitch.SwitchManager.isDisable(r1)
            if (r9 == 0) goto Lab
            updateMessageTranslate(r8)
        Lab:
            throw r7
        Lac:
            boolean r7 = com.elex.chatservice.gswitch.SwitchManager.isDisable(r1)
            if (r7 == 0) goto Lb5
            updateMessageTranslate(r8)
        Lb5:
            return r0
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.translate.TranslateHelper.onHandlerTranslateResult(com.elex.chatservice.model.MsgItem, com.elex.chatservice.translate.MultiTranslateEntry, com.elex.chatservice.translate.MultiTranslateResult):com.elex.chatservice.translate.TranslateResult");
    }

    public static void autoTranslateHistory(int i, String str, MsgItem[] msgItemArr) {
        AutoTranslateConfig autoTranslateConfig;
        List<MsgItem> listWrapAutoTranslate;
        try {
            if (isSupportAutoTranslate(i) && (autoTranslateConfig = ConfigManager.getInstance().getAutoTranslateConfig()) != null && (listWrapAutoTranslate = wrapAutoTranslate(msgItemArr)) != null && !listWrapAutoTranslate.isEmpty()) {
                Collections.sort(listWrapAutoTranslate, new Comparator<MsgItem>() { // from class: com.elex.chatservice.translate.TranslateHelper.2
                    @Override // java.util.Comparator
                    public int compare(MsgItem msgItem, MsgItem msgItem2) {
                        if (msgItem == null) {
                            return msgItem2 == null ? 0 : -1;
                        }
                        if (msgItem2 != null && msgItem.createTime <= msgItem2.createTime) {
                            return msgItem.createTime == msgItem2.createTime ? 0 : -1;
                        }
                        return 1;
                    }
                });
                int historyCount = autoTranslateConfig.getHistoryCount();
                if (listWrapAutoTranslate.size() <= historyCount) {
                    autoTranslate(i, str, listWrapAutoTranslate);
                } else {
                    autoTranslate(i, str, listWrapAutoTranslate.subList(listWrapAutoTranslate.size() - historyCount, listWrapAutoTranslate.size()));
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "translateHistory err:", e);
        }
    }

    public static void autoTranslate(int i, String str, MsgItem[] msgItemArr) {
        if (msgItemArr != null) {
            try {
                autoTranslate(i, str, wrapAutoTranslate(msgItemArr));
            } catch (Exception e) {
                SDKLog.e(TAG, "translate err:", e);
            }
        }
    }

    public static void autoTranslate(int i, String str, final List<MsgItem> list) {
        try {
            if (!isSupportAutoTranslate(i)) {
                SDKLog.d(TAG, "translate is not support multi");
                return;
            }
            List<MultiTranslateEntry> listWrapAutoTranslate = wrapAutoTranslate(i, str, list);
            if (listWrapAutoTranslate != null && !listWrapAutoTranslate.isEmpty()) {
                Iterator<MultiTranslateEntry> it = listWrapAutoTranslate.iterator();
                while (it.hasNext()) {
                    TranslateManager.getInstance().translate(it.next(), new MultiTranslate.Listener() { // from class: com.elex.chatservice.translate.TranslateHelper.3
                        @Override // com.elex.chatservice.translate.MultiTranslate.Listener
                        public void onTranslateError(MultiTranslateEntry multiTranslateEntry) {
                        }

                        @Override // com.elex.chatservice.translate.MultiTranslate.Listener
                        public void onTranslateComplete(MultiTranslateEntry multiTranslateEntry, MultiTranslateResult multiTranslateResult) {
                            TranslateHelper.onHandlerAutoTranslateResult(list, multiTranslateEntry, multiTranslateResult);
                        }
                    });
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "translate err:", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void onHandlerAutoTranslateResult(List<MsgItem> list, MultiTranslateEntry multiTranslateEntry, MultiTranslateResult multiTranslateResult) {
        MsgItem msgItem;
        if (multiTranslateResult != null) {
            try {
                if (multiTranslateResult.getData() == null) {
                    return;
                }
                HashMap map = new HashMap();
                for (MsgItem msgItem2 : list) {
                    String original = msgItem2.getOriginal();
                    if (!TextUtils.isEmpty(original)) {
                        map.put(original, msgItem2);
                    }
                }
                ArrayList arrayList = new ArrayList();
                for (TranslateData translateData : multiTranslateResult.getData()) {
                    if (!TextUtils.isEmpty(translateData.getTranslateText())) {
                        String originalText = translateData.getOriginalText();
                        if (!TextUtils.isEmpty(originalText) && (msgItem = (MsgItem) map.get(originalText)) != null && msgItem.setTranslate(translateData.getOriginalLang(), multiTranslateResult.getTargetLang(), translateData.getTranslateText())) {
                            arrayList.add(msgItem);
                        }
                    }
                }
                if (SwitchManager.isDisable(Constant.CHAT_MESSAGE_UPDATE_DISABLE_OPT)) {
                    updateMessageTranslate(arrayList);
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "onHandlerAutoTranslateResult err:", e);
            }
        }
    }

    private static void updateMessageTranslate(final List<MsgItem> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        DBManager.getInstance().getExecutorService().execute(new Runnable() { // from class: com.elex.chatservice.translate.TranslateHelper.4
            @Override // java.lang.Runnable
            public void run() {
                TranslateHelper.updateMessageTranslateAync(list);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void updateMessageTranslateAync(List<MsgItem> list) {
        SQLiteDatabase sQLiteDatabase = null;
        try {
            try {
                sQLiteDatabase = DBManager.getInstance().getSQLiteDatabase();
                sQLiteDatabase.beginTransaction();
                for (MsgItem msgItem : list) {
                    if (msgItem != null && msgItem.chatChannel != null) {
                        DBManager.getInstance().updateMessage(msgItem, msgItem.chatChannel.getChatTable());
                    }
                }
                sQLiteDatabase.setTransactionSuccessful();
                if (sQLiteDatabase == null) {
                    return;
                }
            } catch (Exception e) {
                SDKLog.e(TAG, "updateTranslateAync:", e);
                if (sQLiteDatabase == null) {
                    return;
                }
            }
            try {
                sQLiteDatabase.endTransaction();
            } catch (Exception unused) {
            }
        } catch (Throwable th) {
            if (sQLiteDatabase != null) {
                try {
                    sQLiteDatabase.endTransaction();
                } catch (Exception unused2) {
                }
            }
            throw th;
        }
    }

    public static int getMaxChatTranslateCount() {
        AutoTranslateConfig autoTranslateConfig = ConfigManager.getInstance().getAutoTranslateConfig();
        if (autoTranslateConfig == null) {
            return 0;
        }
        return autoTranslateConfig.getChatViewCount();
    }

    public static boolean isSupportAutoTranslate(int i) {
        AutoTranslateConfig autoTranslateConfig;
        int[] channelTypeArray;
        if (isGameSupportAutoTranslate() && (autoTranslateConfig = ConfigManager.getInstance().getAutoTranslateConfig()) != null && autoTranslateConfig.getChatViewCount() > 0 && (channelTypeArray = autoTranslateConfig.getChannelTypeArray()) != null) {
            for (int i2 : channelTypeArray) {
                if (i2 == i) {
                    return true;
                }
            }
        }
        return false;
    }

    public static boolean hasTranslated(MsgItem msgItem) {
        return (msgItem == null || msgItem.isSelfMsg() || TextUtils.isEmpty(msgItem.translateMsg) || msgItem.translateMsg.startsWith("{\"code\":{") || !isSameLang(com.elex.chatservice.model.ConfigManager.getInstance().gameLang, msgItem.translatedLang)) ? false : true;
    }

    public static boolean isAutoTranslateEnable(MsgItem msgItem) {
        AutoTranslateConfig autoTranslateConfig;
        int[] postArray;
        if (msgItem == null || msgItem.isSelfMsg() || (autoTranslateConfig = ConfigManager.getInstance().getAutoTranslateConfig()) == null || (postArray = autoTranslateConfig.getPostArray()) == null) {
            return false;
        }
        for (int i : postArray) {
            if (i == msgItem.post || (i == 0 && msgItem.isAllianceAll())) {
                return isGameSupportAutoTranslateLang(msgItem.originalLang) && isValidTranslationFormat(msgItem.getOriginal());
            }
        }
        return false;
    }

    public static boolean isValidTranslationFormat(String str) {
        return (TextUtils.isEmpty(str) || TextUtils.isDigitsOnly(str) || EmojiManager.isOnlyEmojis(str)) ? false : true;
    }

    public static boolean isTranslateEnable(MsgItem msgItem) {
        if (msgItem == null || msgItem.isSelfMsg()) {
            return false;
        }
        ChatSetting chatSetting = ConfigManager.getInstance().getChatSetting();
        if (chatSetting == null || chatSetting.getTranslateMessageTypes() == null) {
            return true;
        }
        for (int i : chatSetting.getTranslateMessageTypes()) {
            if (i == msgItem.post || (i == 0 && msgItem.isAllianceAll())) {
                return isValidTranslationFormat(msgItem.getOriginal());
            }
        }
        return false;
    }

    private static MultiTranslateEntry wrapTranslate(int i, String str, MsgItem msgItem) {
        if (msgItem == null || !isTranslateEnable(msgItem) || hasTranslated(msgItem)) {
            return null;
        }
        ArrayList arrayList = new ArrayList();
        String original = msgItem.getOriginal();
        if (!TextUtils.isEmpty(original)) {
            arrayList.add(original);
        }
        return new MultiTranslateEntry(i, str, arrayList, com.elex.chatservice.model.ConfigManager.getInstance().gameLang, false);
    }

    private static List<MsgItem> wrapAutoTranslate(MsgItem[] msgItemArr) {
        if (msgItemArr == null) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(msgItemArr.length);
        for (MsgItem msgItem : msgItemArr) {
            if (isAutoTranslateEnable(msgItem) && !hasTranslated(msgItem)) {
                arrayList.add(msgItem);
            }
        }
        return arrayList;
    }

    private static List<MultiTranslateEntry> wrapAutoTranslate(int i, String str, List<MsgItem> list) {
        int size = list == null ? 0 : list.size();
        if (size == 0) {
            return null;
        }
        int maxTranslateCount = getMaxTranslateCount();
        int i2 = (size / maxTranslateCount) + 1;
        ArrayList arrayList = new ArrayList(i2);
        for (int i3 = 0; i3 < i2; i3++) {
            ArrayList arrayList2 = new ArrayList(maxTranslateCount);
            for (int i4 = 0; i4 < maxTranslateCount; i4++) {
                int i5 = (i3 * maxTranslateCount) + i4;
                if (i5 < list.size()) {
                    String original = list.get(i5).getOriginal();
                    if (!TextUtils.isEmpty(original)) {
                        arrayList2.add(original);
                    }
                }
            }
            arrayList.add(new MultiTranslateEntry(i, str, arrayList2, com.elex.chatservice.model.ConfigManager.getInstance().gameLang, true));
        }
        return arrayList;
    }

    private static int getMaxTranslateCount() {
        AutoTranslateConfig autoTranslateConfig = ConfigManager.getInstance().getAutoTranslateConfig();
        if (autoTranslateConfig == null) {
            return 0;
        }
        return autoTranslateConfig.getMaxRequestCount();
    }

    private static boolean isGameSupportAutoTranslate() {
        return com.elex.chatservice.model.ConfigManager.autoTranlateEnableBySetting;
    }

    private static boolean isGameSupportAutoTranslateLang(String str) {
        String[] strArrSplit;
        try {
            if (TextUtils.isEmpty(str)) {
                return true;
            }
            String disableLang = TranslateManager.getInstance().getDisableLang();
            if (TextUtils.isEmpty(disableLang) || (strArrSplit = disableLang.split("\\|")) == null) {
                return true;
            }
            for (String str2 : strArrSplit) {
                if (isSameLang(str, str2)) {
                    return false;
                }
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "isGameSupportAutoTranslateLang err:", e);
        }
        return true;
    }

    public static void translate(final String str, final String str2, final String str3) {
        new Handler(Looper.getMainLooper()).post(new Runnable() { // from class: com.elex.chatservice.translate.TranslateHelper.5
            @Override // java.lang.Runnable
            public void run() {
                if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
                    ArrayList arrayList = new ArrayList();
                    arrayList.add(str2);
                    TranslateManager.getInstance().translate(new MultiTranslateEntry(0, "0", arrayList, str3, false), new MultiTranslate.Listener() { // from class: com.elex.chatservice.translate.TranslateHelper.5.1
                        @Override // com.elex.chatservice.translate.MultiTranslate.Listener
                        public void onTranslateError(MultiTranslateEntry multiTranslateEntry) {
                        }

                        @Override // com.elex.chatservice.translate.MultiTranslate.Listener
                        public void onTranslateComplete(MultiTranslateEntry multiTranslateEntry, MultiTranslateResult multiTranslateResult) {
                            if (multiTranslateResult != null) {
                                for (TranslateData translateData : multiTranslateResult.getData()) {
                                    if (translateData != null && translateData.getOriginalText() != null && translateData.getOriginalText().equals(str2)) {
                                        TranslateHelper.notifyTranslateResult(str, str2, translateData.getOriginalLang(), translateData.getTranslateText(), multiTranslateResult.getTargetLang());
                                    }
                                }
                            }
                        }
                    });
                    return;
                }
                TranslateManager.getInstance().translate(new TranslateEntry(str2, "", str3), new Translate.Listener() { // from class: com.elex.chatservice.translate.TranslateHelper.5.2
                    @Override // com.elex.chatservice.translate.Translate.Listener
                    public void onTranslateError(TranslateEntry translateEntry) {
                    }

                    @Override // com.elex.chatservice.translate.Translate.Listener
                    public void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult) {
                        TranslateHelper.notifyTranslateResult(str, translateEntry.getMessage(), translateResult.getOriginalLang(), translateResult.getMessage(), translateResult.getTargetLang());
                    }
                });
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void notifyTranslateResult(String str, String str2, String str3, String str4, String str5) {
        JniController.getInstance().excuteJNIVoidMethod("notifyTranslateResult", new Object[]{str, str2, str3, str4, str5});
    }

    public static boolean isSameGameLang(String str) {
        try {
            if (TextUtils.isEmpty(com.elex.chatservice.model.ConfigManager.getInstance().gameLang)) {
                return false;
            }
            return isSameLang(str, str);
        } catch (Exception unused) {
            return false;
        }
    }

    public static boolean isSameLang(String str, String str2) {
        return (TextUtils.isEmpty(str) || TextUtils.isEmpty(str2) || (!str.equalsIgnoreCase(str2) && !isSameZhLang(str, str2))) ? false : true;
    }

    private static boolean isSameZhLang(String str, String str2) {
        if (!TextUtils.isEmpty(str) && !TextUtils.isEmpty(str2)) {
            if (isZhCN(str) && isZhCN(str2)) {
                return true;
            }
            if (isZhTW(str) && isZhTW(str2)) {
                return true;
            }
        }
        return false;
    }

    private static boolean isZhCN(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return "zh-CN".equalsIgnoreCase(str) || ChannelCodes.CHINESE_SIMPLIFIED.equalsIgnoreCase(str) || "zh-Hans".equalsIgnoreCase(str) || "zh-CHS".equalsIgnoreCase(str);
    }

    private static boolean isZhTW(String str) {
        if (TextUtils.isEmpty(str)) {
            return false;
        }
        return "zh-TW".equalsIgnoreCase(str) || ChannelCodes.CHINESE_TRADITIONAL.equalsIgnoreCase(str) || "zh-Hant".equalsIgnoreCase(str) || "zh-CHT".equalsIgnoreCase(str);
    }

    public static class MD5 {
        public static String getMD5Str(String str) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.reset();
                messageDigest.update(str.getBytes("UTF-8"));
                byte[] bArrDigest = messageDigest.digest();
                StringBuffer stringBuffer = new StringBuffer();
                for (int i = 0; i < bArrDigest.length; i++) {
                    if (Integer.toHexString(bArrDigest[i] & 255).length() == 1) {
                        stringBuffer.append("0").append(Integer.toHexString(bArrDigest[i] & 255));
                    } else {
                        stringBuffer.append(Integer.toHexString(bArrDigest[i] & 255));
                    }
                }
                return stringBuffer.toString();
            } catch (UnsupportedEncodingException e) {
                throw new RuntimeException(e);
            } catch (NoSuchAlgorithmException e2) {
                throw new RuntimeException(e2);
            }
        }

        public static String getMD5Str2(String str) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.reset();
                messageDigest.update(str.getBytes());
                return new BigInteger(1, messageDigest.digest()).toString(16);
            } catch (NoSuchAlgorithmException e) {
                e.printStackTrace();
                return "";
            }
        }

        public static String stringMD5(String str) {
            try {
                MessageDigest messageDigest = MessageDigest.getInstance("MD5");
                messageDigest.update(str.getBytes());
                return byteArrayToHex(messageDigest.digest());
            } catch (NoSuchAlgorithmException unused) {
                return null;
            }
        }

        public static String byteArrayToHex(byte[] bArr) {
            char[] cArr = {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'};
            char[] cArr2 = new char[bArr.length * 2];
            int i = 0;
            for (byte b : bArr) {
                int i2 = i + 1;
                cArr2[i] = cArr[(b >>> 4) & 15];
                i += 2;
                cArr2[i2] = cArr[b & Ascii.SI];
            }
            return new String(cArr2).toLowerCase();
        }
    }
}
