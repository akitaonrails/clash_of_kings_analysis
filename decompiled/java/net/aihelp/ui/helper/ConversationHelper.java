package net.aihelp.ui.helper;

import android.text.TextUtils;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import net.aihelp.common.CustomConfig;
import net.aihelp.data.model.cs.ChatHistoryEntity;
import net.aihelp.data.model.cs.ConversationMsg;
import net.aihelp.data.model.cs.ElvaBotMsg;
import net.aihelp.utils.TLog;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes6.dex */
public class ConversationHelper {
    private static final String REGEX_IMAGE = "(http:|https:)(//)((?!\").)*?.(PNG|png|JPG|jpg|JPEG|jpeg)";
    private static final String REGEX_RICH_TEXT = "(http:|https:)(//)\\S*?((?=\\s+http)|\\.(PNG|png|JPG|jpg|JPEG|jpeg))|(http:|https:)(//)((?!\").)*";
    private static final String REGEX_VIDEO = "(http:|https:)(//)((?!\").)*?.(mp4|MP4)";
    private static int sFakeTimeStamp = 10;

    public static ConversationMsg getSupportReplyMsg(String str) {
        ConversationMsg conversationMsg = new ConversationMsg();
        int i = 1;
        conversationMsg.setMessageFromServer(true);
        conversationMsg.setMsgStatus(1003);
        try {
            JSONObject jSONObject = new JSONObject(str);
            if (jSONObject.has(RtspHeaders.Values.TIME)) {
                conversationMsg.setTimeStamp(jSONObject.optLong(RtspHeaders.Values.TIME));
            }
            if (jSONObject.has("msg")) {
                String strOptString = jSONObject.optString("msg");
                conversationMsg.setMsgContent(strOptString);
                if (Pattern.compile(REGEX_IMAGE).matcher(strOptString).matches()) {
                    i = 8;
                } else if (Pattern.compile(REGEX_RICH_TEXT).matcher(strOptString).find()) {
                    i = 10;
                }
                conversationMsg.setMsgType(i);
            }
            if (jSONObject.has("nickname")) {
                conversationMsg.setNickname(jSONObject.optString("nickname"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return conversationMsg;
    }

    public static ConversationMsg getUserTextMsg(boolean z, String str) {
        ConversationMsg conversationMsg = new ConversationMsg();
        conversationMsg.setMsgType(z ? 3 : 2);
        conversationMsg.setMsgStatus(z ? 1003 : 1001);
        conversationMsg.setMsgContent(str);
        return conversationMsg;
    }

    private static List<ChatHistoryEntity> getChatTimeStampList(JSONObject jSONObject) {
        ArrayList arrayList = new ArrayList();
        Pattern patternCompile = Pattern.compile("[0-9]*");
        Iterator<String> itKeys = jSONObject.keys();
        while (itKeys.hasNext()) {
            String next = itKeys.next();
            if (CustomConfig.CustomerService.isMessageTimestampVisible && "chatTimestamp".equals(next)) {
                prepareHistoryTimeStamp(arrayList, jSONObject.optString("chatTimestamp"));
            } else {
                String[] strArrSplit = next.split("\\|");
                if (patternCompile.matcher(strArrSplit[0]).matches()) {
                    ChatHistoryEntity chatHistoryEntity = new ChatHistoryEntity();
                    chatHistoryEntity.setTimeStamp(Long.parseLong(strArrSplit[0]));
                    if (strArrSplit.length == 2) {
                        chatHistoryEntity.setMsgType(1);
                        chatHistoryEntity.setSupportName(strArrSplit[1]);
                        prepareSupportNickname(jSONObject, chatHistoryEntity);
                    } else {
                        chatHistoryEntity.setMsgType(2);
                        chatHistoryEntity.setSupportName("");
                    }
                    arrayList.add(chatHistoryEntity);
                }
            }
        }
        Collections.sort(arrayList);
        return arrayList;
    }

    private static void prepareHistoryTimeStamp(ArrayList<ChatHistoryEntity> arrayList, String str) {
        if (TextUtils.isEmpty(str)) {
            return;
        }
        for (String str2 : str.split(",")) {
            if (Pattern.compile("[0-9]*").matcher(str2).matches()) {
                ChatHistoryEntity chatHistoryEntity = new ChatHistoryEntity();
                chatHistoryEntity.setMsgType(3);
                chatHistoryEntity.setTimeStamp(Long.parseLong(str2) - 1);
                arrayList.add(chatHistoryEntity);
            }
        }
    }

    private static void prepareSupportNickname(JSONObject jSONObject, ChatHistoryEntity chatHistoryEntity) {
        if (jSONObject.has("assigneeinfo")) {
            try {
                JSONArray jSONArray = new JSONArray(jSONObject.optString("assigneeinfo"));
                if (jSONArray.length() > 0) {
                    for (int i = 0; i < jSONArray.length(); i++) {
                        JSONObject jSONObject2 = jSONArray.getJSONObject(i);
                        if (chatHistoryEntity.getSupportName().equals(jSONObject2.optString("username"))) {
                            chatHistoryEntity.setSupportNickname(jSONObject2.optString("nickname"));
                            return;
                        }
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private static String getConversationJSONObjectKey(ChatHistoryEntity chatHistoryEntity) {
        String strValueOf = String.valueOf(chatHistoryEntity.getTimeStamp());
        if (TextUtils.isEmpty(chatHistoryEntity.getSupportName())) {
            return strValueOf;
        }
        return strValueOf + AESEncryptionHelper.SEPARATOR + chatHistoryEntity.getSupportName();
    }

    /* JADX WARN: Removed duplicated region for block: B:34:0x00d3  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.util.List<net.aihelp.data.model.cs.ConversationMsg> getSupportMsgAfterLogin(net.aihelp.data.model.cs.ChatHistoryEntity r11, java.lang.String r12) {
        /*
            Method dump skipped, instruction units count: 215
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.ui.helper.ConversationHelper.getSupportMsgAfterLogin(net.aihelp.data.model.cs.ChatHistoryEntity, java.lang.String):java.util.List");
    }

    public static List<ConversationMsg> getUserFormMsgList(String str) {
        ArrayList arrayList = new ArrayList();
        Matcher matcher = Pattern.compile(REGEX_IMAGE).matcher(str);
        String strReplace = str;
        while (matcher.find()) {
            strReplace = strReplace.replace(matcher.group(), "");
        }
        Matcher matcher2 = Pattern.compile(REGEX_VIDEO).matcher(strReplace);
        while (matcher2.find()) {
            strReplace = strReplace.replace(matcher2.group(), "");
        }
        ConversationMsg conversationMsg = new ConversationMsg();
        conversationMsg.setMsgType(2);
        conversationMsg.setMsgStatus(1003);
        conversationMsg.setMsgContent(strReplace.replace(";", ""));
        arrayList.add(conversationMsg);
        replaceMediaUrls(str, arrayList, conversationMsg);
        return arrayList;
    }

    private static void replaceMediaUrls(String str, ArrayList<ConversationMsg> arrayList, ConversationMsg conversationMsg) {
        for (String str2 : str.split(";")) {
            Matcher matcher = Pattern.compile(REGEX_IMAGE).matcher(str2.trim());
            while (matcher.find()) {
                String strGroup = matcher.group();
                ConversationMsg conversationMsg2 = new ConversationMsg();
                long timeStamp = conversationMsg.getTimeStamp();
                int i = sFakeTimeStamp;
                sFakeTimeStamp = i + 1;
                conversationMsg2.setTimeStamp(timeStamp + ((long) i));
                conversationMsg2.setMessageFromServer(true);
                conversationMsg2.setMsgType(6);
                conversationMsg2.setMsgStatus(1003);
                conversationMsg2.setMsgContent(strGroup);
                arrayList.add(conversationMsg2);
                str = str.replace(strGroup, "");
            }
            Matcher matcher2 = Pattern.compile(REGEX_VIDEO).matcher(str);
            while (matcher2.find()) {
                String strGroup2 = matcher2.group();
                ConversationMsg conversationMsg3 = new ConversationMsg();
                long timeStamp2 = conversationMsg.getTimeStamp();
                int i2 = sFakeTimeStamp;
                sFakeTimeStamp = i2 + 1;
                conversationMsg3.setTimeStamp(timeStamp2 + ((long) i2));
                conversationMsg3.setMessageFromServer(true);
                conversationMsg3.setMsgType(7);
                conversationMsg3.setMsgStatus(1003);
                conversationMsg3.setMsgContent(strGroup2);
                arrayList.add(conversationMsg3);
                str = str.replace(strGroup2, "");
            }
        }
    }

    public static List<ConversationMsg> getRetrievedMsgList(JSONObject jSONObject) {
        ArrayList arrayList = new ArrayList();
        if (jSONObject != null) {
            try {
                if (jSONObject.length() > 0) {
                    for (ChatHistoryEntity chatHistoryEntity : getChatTimeStampList(jSONObject)) {
                        arrayList.addAll(getSupportMsgAfterLogin(chatHistoryEntity, jSONObject.optString(getConversationJSONObjectKey(chatHistoryEntity))));
                    }
                }
            } catch (Exception e) {
                TLog.e("getRetrievedMsgList, Exception " + e.toString());
            }
        }
        return arrayList;
    }

    public static ElvaBotMsg getDefaultMsg() {
        return ElvaBotHelper.getDefaultReply();
    }

    public static ElvaBotMsg getBotReply(String str) {
        return ElvaBotHelper.getLocalReply(str);
    }

    public static long getWithdrawTimeStamp(String str) {
        try {
            JSONObject jSONObject = new JSONObject(str);
            if (jSONObject.has("withdrawkey")) {
                return jSONObject.getLong("withdrawkey");
            }
            return 0L;
        } catch (Exception e) {
            e.printStackTrace();
            return 0L;
        }
    }
}
