package com.elex.chatservice.config;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ChatSetting {
    private static final String TAG = "ChatSetting";
    static JSONObject messageShowObj;
    private int allianceSystemTip;
    private int allianceTabTip;
    private int battleCampChatTip;
    private int battleChatTip;
    private int countrySystemTip;
    private int countryTabTip;
    private int modMessageTip;
    private int normalGroupChatTip;
    private int saCampTip;
    private int sectForceTip;
    private int singleChatTip;
    private int strangerMessageBoxTip;
    private int[] countryNormalMessageTypes = new int[0];
    private int[] countrySystemMessageTypes = new int[0];
    private int countrySystemMessageCount = 100;
    private int[] allianceNormalMessageTypes = new int[0];
    private int[] allianceSystemMessageTypes = new int[0];
    private int allianceSystemMessageCount = 100;
    private int[] singleNormalMessageTypes = new int[0];
    private int[] groupNormalMessageTypes = new int[0];
    private int[] knightTeamMessageTypes = new int[0];
    private int voiceCountDown = 10;
    private int voiceMaxDuration = 60;
    private int[] translateMessageTypes = new int[0];
    private int[] launchGroupChannelTypes = new int[0];
    private int messageWaitGameTime = 5;
    private Map<String, int[]> normalMessageTypesMap = new HashMap();
    private Map<String, int[]> systemMessageTypesMap = new HashMap();
    private Map<String, Integer> enableSendAudioMap = new HashMap();
    private Map<String, Integer> knightIconShowMap = new HashMap();
    private int[] banAuthority = new int[0];
    private int deleteOldChatDataTriggerCount = 0;
    private int deleteOldChatDataKeepCount = 0;
    private String topNoticeDialog = "";
    private String topNoticeFaq = "";
    private boolean topNoticeSwitch = false;

    public void copy(ChatSetting chatSetting) {
        this.countryNormalMessageTypes = chatSetting.countryNormalMessageTypes;
        this.countrySystemMessageTypes = chatSetting.countrySystemMessageTypes;
        this.countrySystemMessageCount = chatSetting.countrySystemMessageCount;
        this.allianceNormalMessageTypes = chatSetting.allianceNormalMessageTypes;
        this.allianceSystemMessageTypes = chatSetting.allianceSystemMessageTypes;
        this.allianceSystemMessageCount = chatSetting.allianceSystemMessageCount;
        this.singleNormalMessageTypes = chatSetting.singleNormalMessageTypes;
        this.groupNormalMessageTypes = chatSetting.groupNormalMessageTypes;
        this.knightTeamMessageTypes = chatSetting.knightTeamMessageTypes;
        this.voiceCountDown = chatSetting.voiceCountDown;
        this.voiceMaxDuration = chatSetting.voiceMaxDuration;
        this.countryTabTip = chatSetting.countryTabTip;
        this.allianceTabTip = chatSetting.allianceTabTip;
        this.countrySystemTip = chatSetting.countrySystemTip;
        this.allianceSystemTip = chatSetting.allianceSystemTip;
        this.saCampTip = chatSetting.saCampTip;
        this.sectForceTip = chatSetting.sectForceTip;
        this.strangerMessageBoxTip = chatSetting.strangerMessageBoxTip;
        this.modMessageTip = chatSetting.modMessageTip;
        this.normalGroupChatTip = chatSetting.normalGroupChatTip;
        this.singleChatTip = chatSetting.singleChatTip;
        this.translateMessageTypes = chatSetting.translateMessageTypes;
        this.launchGroupChannelTypes = chatSetting.launchGroupChannelTypes;
        this.messageWaitGameTime = chatSetting.messageWaitGameTime;
        this.normalMessageTypesMap = chatSetting.normalMessageTypesMap;
        this.systemMessageTypesMap = chatSetting.systemMessageTypesMap;
        this.enableSendAudioMap = chatSetting.enableSendAudioMap;
        this.knightIconShowMap = chatSetting.knightIconShowMap;
        this.banAuthority = chatSetting.banAuthority;
        this.deleteOldChatDataTriggerCount = chatSetting.deleteOldChatDataTriggerCount;
        this.deleteOldChatDataKeepCount = chatSetting.deleteOldChatDataKeepCount;
        this.topNoticeDialog = chatSetting.topNoticeDialog;
        this.topNoticeFaq = chatSetting.topNoticeFaq;
        this.topNoticeSwitch = chatSetting.topNoticeSwitch;
    }

    public int getCountrySystemMessageCount() {
        return this.countrySystemMessageCount;
    }

    public void setCountrySystemMessageCount(int i) {
        this.countrySystemMessageCount = i;
    }

    public int[] getCountryNormalMessageTypes() {
        return this.countryNormalMessageTypes;
    }

    public void setCountryNormalMessageTypes(int[] iArr) {
        this.countryNormalMessageTypes = iArr;
    }

    public int[] getNormalMessageTypesByChannelType(int i) {
        if (SwitchManager.isEnable(Constant.CHAT_BASE_CONFIG_NEW)) {
            return this.normalMessageTypesMap.get(String.valueOf(i));
        }
        return getCountryNormalMessageTypes();
    }

    public void setNormalMessageTypesByChannelType(String str, int[] iArr) {
        this.normalMessageTypesMap.put(str, iArr);
    }

    public int[] getCountrySystemMessageTypes() {
        return this.countrySystemMessageTypes;
    }

    public void setCountrySystemMessageTypes(int[] iArr) {
        this.countrySystemMessageTypes = iArr;
    }

    public int[] getSystemMessageTypesByChannelType(int i) {
        return this.systemMessageTypesMap.get(String.valueOf(i));
    }

    public void setSystemMessageTypesByChannelType(String str, int[] iArr) {
        this.systemMessageTypesMap.put(str, iArr);
    }

    public int getCountryTabTip() {
        return this.countryTabTip;
    }

    public void setCountryTabTip(int i) {
        this.countryTabTip = i;
    }

    public int getAllianceSystemMessageCount() {
        return this.allianceSystemMessageCount;
    }

    public void setAllianceSystemMessageCount(int i) {
        this.allianceSystemMessageCount = i;
    }

    public int[] getAllianceNormalMessageTypes() {
        return this.allianceNormalMessageTypes;
    }

    public void setAllianceNormalMessageTypes(int[] iArr) {
        this.allianceNormalMessageTypes = iArr;
    }

    public int[] getAllianceSystemMessageTypes() {
        return this.allianceSystemMessageTypes;
    }

    public void setAllianceSystemMessageTypes(int[] iArr) {
        this.allianceSystemMessageTypes = iArr;
    }

    public int getAllianceTabTip() {
        return this.allianceTabTip;
    }

    public void setAllianceTabTip(int i) {
        this.allianceTabTip = i;
    }

    public int[] getSingleNormalMessageTypes() {
        return this.singleNormalMessageTypes;
    }

    public void setSingleNormalMessageTypes(int[] iArr) {
        this.singleNormalMessageTypes = iArr;
    }

    public int[] getGroupNormalMessageTypes() {
        return this.groupNormalMessageTypes;
    }

    public void setGroupNormalMessageTypes(int[] iArr) {
        this.groupNormalMessageTypes = iArr;
    }

    public int getVoiceCountDown() {
        return this.voiceCountDown;
    }

    public void setVoiceCountDown(int i) {
        this.voiceCountDown = i;
    }

    public int getVoiceMaxDuration() {
        return this.voiceMaxDuration;
    }

    public void setVoiceMaxDuration(int i) {
        this.voiceMaxDuration = i;
    }

    public int getCountrySystemTip() {
        return this.countrySystemTip;
    }

    public void setCountrySystemTip(int i) {
        this.countrySystemTip = i;
    }

    public int getAllianceSystemTip() {
        return this.allianceSystemTip;
    }

    public void setAllianceSystemTip(int i) {
        this.allianceSystemTip = i;
    }

    public int getSaCampTip() {
        return this.saCampTip;
    }

    public void setSaCampTip(int i) {
        this.saCampTip = i;
    }

    public int getSectForceTip() {
        return this.sectForceTip;
    }

    public int getBattleChatTipByBattleType(int i) {
        if (i == -1) {
            return 0;
        }
        String str = String.format("battle_tab_tip_%s", Integer.valueOf(i));
        JSONObject jSONObject = messageShowObj;
        if (jSONObject != null && jSONObject.has(str)) {
            try {
                return messageShowObj.getInt(str);
            } catch (JSONException unused) {
            }
        }
        return 0;
    }

    public int getBattleCampChatTipByBattleType(int i) {
        if (i == -1) {
            return 0;
        }
        String str = String.format("camp_tab_tip_%s", Integer.valueOf(i));
        JSONObject jSONObject = messageShowObj;
        if (jSONObject != null && jSONObject.has(str)) {
            try {
                return messageShowObj.getInt(str);
            } catch (JSONException unused) {
            }
        }
        return 0;
    }

    public void setSectForceTip(int i) {
        this.sectForceTip = i;
    }

    public int getStrangerMessageBoxTip() {
        return this.strangerMessageBoxTip;
    }

    public void setStrangerMessageBoxTip(int i) {
        this.strangerMessageBoxTip = i;
    }

    public int getModMessageTip() {
        return this.modMessageTip;
    }

    public void setModMessageTip(int i) {
        this.modMessageTip = i;
    }

    public int getNormalGroupChatTip() {
        return this.normalGroupChatTip;
    }

    public void setNormalGroupChatTip(int i) {
        this.normalGroupChatTip = i;
    }

    public int getSingleChatTip() {
        return this.singleChatTip;
    }

    public void setSingleChatTip(int i) {
        this.singleChatTip = i;
    }

    public int[] getTranslateMessageTypes() {
        return this.translateMessageTypes;
    }

    public void setTranslateMessageTypes(int[] iArr) {
        this.translateMessageTypes = iArr;
    }

    public int[] getLaunchGroupChannelTypes() {
        return this.launchGroupChannelTypes;
    }

    public void setLaunchGroupChannelTypes(int[] iArr) {
        this.launchGroupChannelTypes = iArr;
    }

    public int getMessageWaitGameTime() {
        return this.messageWaitGameTime;
    }

    public void setMessageWaitGameTime(int i) {
        this.messageWaitGameTime = i;
    }

    public int[] getKnightTeamMessageTypes() {
        return this.knightTeamMessageTypes;
    }

    public void setKnightTeamMessageTypes(int[] iArr) {
        this.knightTeamMessageTypes = iArr;
    }

    public int getEnableSendAudio(String str) {
        if (this.enableSendAudioMap.containsKey(str)) {
            return this.enableSendAudioMap.get(str).intValue();
        }
        return 0;
    }

    public void setEnableSendAudio(String str, Integer num) {
        this.enableSendAudioMap.put(str, num);
    }

    public int getKnightShowIconMap(String str) {
        if (this.knightIconShowMap.containsKey(str)) {
            return this.knightIconShowMap.get(str).intValue();
        }
        return 0;
    }

    public void setKnightIconShowMap(String str, Integer num) {
        this.knightIconShowMap.put(str, num);
    }

    public int getDeleteOldChatDataTriggerCount() {
        return this.deleteOldChatDataTriggerCount;
    }

    public void setDeleteOldChatDataTeleteOldChatDataTriggerCount(int i) {
        this.deleteOldChatDataTriggerCount = i;
    }

    public int getDeleteOldChatDataKeepCount() {
        return this.deleteOldChatDataKeepCount;
    }

    public void setDeleteOldChatDataKeepCount(int i) {
        this.deleteOldChatDataKeepCount = i;
    }

    public int[] getBanAuthority() {
        return this.banAuthority;
    }

    public void setBanAuthority(int[] iArr) {
        this.banAuthority = iArr;
    }

    public String getTopNoticeDialog() {
        return this.topNoticeDialog;
    }

    public void setTopNoticeDialog(String str) {
        this.topNoticeDialog = str;
    }

    public String getTopNoticeFaq() {
        return this.topNoticeFaq;
    }

    public void setTopNoticeFaq(String str) {
        this.topNoticeFaq = str;
    }

    public boolean isTopNoticeOpen() {
        return this.topNoticeSwitch;
    }

    public void setTopNoticeSwitch(boolean z) {
        this.topNoticeSwitch = z;
    }

    public static ChatSetting parse(JSONObject jSONObject) {
        String str;
        String str2;
        String str3;
        JSONArray jSONArray;
        JSONArray jSONArrayOptJSONArray;
        JSONArray jSONArrayOptJSONArray2;
        ChatSetting chatSetting = new ChatSetting();
        try {
            if (jSONObject.has("messageShow")) {
                JSONObject jSONObject2 = jSONObject.getJSONObject("messageShow");
                messageShowObj = jSONObject2;
                chatSetting.setAllianceSystemMessageCount(jSONObject2.getInt("allianceSystemMessageCount"));
                chatSetting.setCountrySystemMessageCount(jSONObject2.getInt("countrySystemMessageCount"));
                JSONArray jSONArray2 = jSONObject2.getJSONArray("countryNormalMessageTypes");
                if (jSONArray2 != null) {
                    str2 = "enableSendAudio";
                    int[] iArr = new int[jSONArray2.length()];
                    str = "normalMessageTypes";
                    str3 = "systemMessageTypes";
                    for (int i = 0; i < jSONArray2.length(); i++) {
                        iArr[i] = jSONArray2.getInt(i);
                    }
                    chatSetting.setCountryNormalMessageTypes(iArr);
                } else {
                    str = "normalMessageTypes";
                    str2 = "enableSendAudio";
                    str3 = "systemMessageTypes";
                }
                JSONArray jSONArray3 = jSONObject2.getJSONArray("countrySystemMessageTypes");
                if (jSONArray3 != null) {
                    int[] iArr2 = new int[jSONArray3.length()];
                    for (int i2 = 0; i2 < jSONArray3.length(); i2++) {
                        iArr2[i2] = jSONArray3.getInt(i2);
                    }
                    chatSetting.setCountrySystemMessageTypes(iArr2);
                }
                if (jSONObject2.has("country_tab_tip")) {
                    chatSetting.setCountryTabTip(jSONObject2.getInt("country_tab_tip"));
                }
                if (jSONObject2.has("country_system_tip")) {
                    chatSetting.setCountrySystemTip(jSONObject2.getInt("country_system_tip"));
                }
                JSONArray jSONArray4 = jSONObject2.getJSONArray("allianceNormalMessageTypes");
                if (jSONArray4 != null) {
                    int[] iArr3 = new int[jSONArray4.length()];
                    for (int i3 = 0; i3 < jSONArray4.length(); i3++) {
                        iArr3[i3] = jSONArray4.getInt(i3);
                    }
                    chatSetting.setAllianceNormalMessageTypes(iArr3);
                }
                JSONArray jSONArray5 = jSONObject2.getJSONArray("allianceSystemMessageTypes");
                if (jSONArray5 != null) {
                    int[] iArr4 = new int[jSONArray5.length()];
                    for (int i4 = 0; i4 < jSONArray5.length(); i4++) {
                        iArr4[i4] = jSONArray5.getInt(i4);
                    }
                    chatSetting.setAllianceSystemMessageTypes(iArr4);
                }
                if (jSONObject2.has("alliance_tab_tip")) {
                    chatSetting.setAllianceTabTip(jSONObject2.getInt("alliance_tab_tip"));
                }
                if (jSONObject2.has("alliance_system_tip")) {
                    chatSetting.setAllianceSystemTip(jSONObject2.getInt("alliance_system_tip"));
                }
                if (jSONObject2.has("camp_tab_tip")) {
                    chatSetting.setSaCampTip(jSONObject2.getInt("camp_tab_tip"));
                }
                if (jSONObject2.has("force_tab_tip")) {
                    chatSetting.setSectForceTip(jSONObject2.getInt("force_tab_tip"));
                }
                JSONArray jSONArray6 = jSONObject2.getJSONArray("singleNormalMessageTypes");
                if (jSONArray6 != null) {
                    int[] iArr5 = new int[jSONArray6.length()];
                    for (int i5 = 0; i5 < jSONArray6.length(); i5++) {
                        iArr5[i5] = jSONArray6.getInt(i5);
                    }
                    chatSetting.setSingleNormalMessageTypes(iArr5);
                }
                if (jSONObject2.has("single_chat_tip")) {
                    chatSetting.setSingleChatTip(jSONObject2.getInt("single_chat_tip"));
                }
                if (jSONObject2.has("mod_new_message_tip")) {
                    chatSetting.setModMessageTip(jSONObject2.getInt("mod_new_message_tip"));
                }
                if (jSONObject2.has("stranger_message_box_tip")) {
                    chatSetting.setStrangerMessageBoxTip(jSONObject2.getInt("stranger_message_box_tip"));
                }
                JSONArray jSONArray7 = jSONObject2.getJSONArray("groupNormalMessageTypes");
                if (jSONArray7 != null) {
                    int[] iArr6 = new int[jSONArray7.length()];
                    for (int i6 = 0; i6 < jSONArray7.length(); i6++) {
                        iArr6[i6] = jSONArray7.getInt(i6);
                    }
                    chatSetting.setGroupNormalMessageTypes(iArr6);
                }
                if (jSONObject2.has("normal_group_chat_tip")) {
                    chatSetting.setNormalGroupChatTip(jSONObject2.getInt("normal_group_chat_tip"));
                }
                JSONArray jSONArray8 = jSONObject2.getJSONArray("show_translate_button_post_arry");
                if (jSONArray8 != null) {
                    int[] iArr7 = new int[jSONArray8.length()];
                    for (int i7 = 0; i7 < jSONArray8.length(); i7++) {
                        iArr7[i7] = jSONArray8.getInt(i7);
                    }
                    chatSetting.setTranslateMessageTypes(iArr7);
                }
                if (jSONObject2.has("click_message_wait_game_callback")) {
                    chatSetting.setMessageWaitGameTime(jSONObject2.optInt("click_message_wait_game_callback", 5));
                }
                JSONArray jSONArray9 = jSONObject2.getJSONArray("knightTeamMessageTypes");
                if (jSONArray9 != null) {
                    int[] iArr8 = new int[jSONArray9.length()];
                    for (int i8 = 0; i8 < jSONArray9.length(); i8++) {
                        iArr8[i8] = jSONArray9.getInt(i8);
                    }
                    chatSetting.setKnightTeamMessageTypes(iArr8);
                }
            } else {
                str = "normalMessageTypes";
                str2 = "enableSendAudio";
                str3 = "systemMessageTypes";
            }
            if (jSONObject.has("audioMessage")) {
                JSONObject jSONObject3 = jSONObject.getJSONObject("audioMessage");
                chatSetting.setVoiceCountDown(jSONObject3.optInt("countdownSeconds", 10));
                chatSetting.setVoiceMaxDuration(jSONObject3.optInt("maxSeconds", 60));
            }
            if (jSONObject.has("launch_group_chat")) {
                JSONObject jSONObject4 = jSONObject.getJSONObject("launch_group_chat");
                if (jSONObject4.has("channelTypeArray") && (jSONArrayOptJSONArray2 = jSONObject4.optJSONArray("channelTypeArray")) != null) {
                    int[] iArr9 = new int[jSONArrayOptJSONArray2.length()];
                    for (int i9 = 0; i9 < jSONArrayOptJSONArray2.length(); i9++) {
                        iArr9[i9] = jSONArrayOptJSONArray2.getInt(i9);
                    }
                    chatSetting.setLaunchGroupChannelTypes(iArr9);
                }
            }
            String str4 = str;
            if (jSONObject.has(str4)) {
                JSONObject jSONObject5 = jSONObject.getJSONObject(str4);
                Iterator<String> itKeys = jSONObject5.keys();
                while (itKeys.hasNext()) {
                    String strValueOf = String.valueOf(itKeys.next());
                    JSONArray jSONArray10 = (JSONArray) jSONObject5.get(strValueOf);
                    int[] iArr10 = new int[jSONArray10.length()];
                    for (int i10 = 0; i10 < jSONArray10.length(); i10++) {
                        iArr10[i10] = jSONArray10.getInt(i10);
                    }
                    chatSetting.setNormalMessageTypesByChannelType(strValueOf, iArr10);
                }
            }
            String str5 = str3;
            if (jSONObject.has(str5)) {
                JSONObject jSONObject6 = jSONObject.getJSONObject(str5);
                Iterator<String> itKeys2 = jSONObject6.keys();
                while (itKeys2.hasNext()) {
                    String strValueOf2 = String.valueOf(itKeys2.next());
                    JSONArray jSONArray11 = (JSONArray) jSONObject6.get(strValueOf2);
                    int[] iArr11 = new int[jSONArray11.length()];
                    for (int i11 = 0; i11 < jSONArray11.length(); i11++) {
                        iArr11[i11] = jSONArray11.getInt(i11);
                    }
                    chatSetting.setSystemMessageTypesByChannelType(strValueOf2, iArr11);
                }
            }
            String str6 = str2;
            if (jSONObject.has(str6)) {
                JSONObject jSONObject7 = jSONObject.getJSONObject(str6);
                Iterator<String> itKeys3 = jSONObject7.keys();
                while (itKeys3.hasNext()) {
                    String strValueOf3 = String.valueOf(itKeys3.next());
                    chatSetting.setEnableSendAudio(strValueOf3, Integer.valueOf(jSONObject7.getInt(strValueOf3)));
                }
            }
            if (jSONObject.has("show_knight_icon")) {
                JSONObject jSONObject8 = jSONObject.getJSONObject("show_knight_icon");
                if (jSONObject8.has("channel_type_array") && (jSONArrayOptJSONArray = jSONObject8.optJSONArray("channel_type_array")) != null) {
                    int[] iArr12 = new int[jSONArrayOptJSONArray.length()];
                    for (int i12 = 0; i12 < jSONArrayOptJSONArray.length(); i12++) {
                        iArr12[i12] = jSONArrayOptJSONArray.optInt(i12, -1);
                        chatSetting.setKnightIconShowMap(Integer.toString(jSONArrayOptJSONArray.optInt(i12, -1)), 1);
                    }
                }
            }
            if (jSONObject.has("banAuthority")) {
                JSONObject jSONObject9 = jSONObject.getJSONObject("banAuthority");
                if (jSONObject9.has("gmTypes") && (jSONArray = jSONObject9.getJSONArray("gmTypes")) != null) {
                    int[] iArr13 = new int[jSONArray.length()];
                    for (int i13 = 0; i13 < jSONArray.length(); i13++) {
                        iArr13[i13] = jSONArray.getInt(i13);
                    }
                    chatSetting.setBanAuthority(iArr13);
                }
            }
            if (jSONObject.has("deleteOldChatData")) {
                JSONObject jSONObject10 = jSONObject.getJSONObject("deleteOldChatData");
                int iOptInt = jSONObject10.optInt("triggerCount", 0);
                int iOptInt2 = jSONObject10.optInt("keepCount", 0);
                chatSetting.setDeleteOldChatDataTeleteOldChatDataTriggerCount(iOptInt);
                chatSetting.setDeleteOldChatDataKeepCount(iOptInt2);
            }
            if (jSONObject.has("topNotice")) {
                JSONObject jSONObject11 = jSONObject.getJSONObject("topNotice");
                String string = jSONObject11.getString("dialog");
                String string2 = jSONObject11.getString("faq");
                chatSetting.setTopNoticeSwitch(true);
                chatSetting.setTopNoticeDialog(string);
                chatSetting.setTopNoticeFaq(string2);
            }
        } catch (Exception e) {
            SDKLog.e(TAG, "parse error", e);
        }
        return chatSetting;
    }
}
