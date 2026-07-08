package com.elex.chatservice.model;

import android.text.TextUtils;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.alibaba.fastjson.annotation.JSONField;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.LordShowdownHelper;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.util.AllianceTaskInfo;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.LogUtil;
import java.util.Iterator;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class LatestChatInfo {
    private String asn;
    private String attachment;
    private int chatType;
    private int colorIndex;
    private int createTime;
    private String dialog;
    private int isAtMsg;
    private int isVersionValid;
    private String msg;
    private String name;
    private int post;
    private int sequenceId;
    private int svip;
    private int vip;

    public int getChatType() {
        return this.chatType;
    }

    public void setChatType(int i) {
        this.chatType = i;
    }

    public int getIsAtMsg() {
        return this.isAtMsg;
    }

    public void setIsAtMsg(int i) {
        this.isAtMsg = i;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public String getAsn() {
        return this.asn;
    }

    public void setAsn(String str) {
        this.asn = str;
    }

    public String getMsg() {
        return this.msg;
    }

    public void setMsg(String str) {
        this.msg = str;
    }

    public int getVip() {
        return this.vip;
    }

    public void setVip(int i) {
        this.vip = i;
    }

    public int getSvip() {
        return this.svip;
    }

    public void setSvip(int i) {
        this.svip = i;
    }

    public int getIsVersionValid() {
        return this.isVersionValid;
    }

    public void setIsVersionValid(int i) {
        this.isVersionValid = i;
    }

    public int getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(int i) {
        this.createTime = i;
    }

    public int getSequenceId() {
        return this.sequenceId;
    }

    public void setSequenceId(int i) {
        this.sequenceId = i;
    }

    public int getPost() {
        return this.post;
    }

    public void setPost(int i) {
        this.post = i;
    }

    public int getColorIndex() {
        return this.colorIndex;
    }

    public void setColorIndex(int i) {
        this.colorIndex = i;
    }

    public String getAttachment() {
        return this.attachment;
    }

    public void setAttachment(String str) {
        this.attachment = str;
    }

    public String getDialog() {
        return this.dialog;
    }

    public void setDialog(String str) {
        this.dialog = str;
    }

    /* JADX WARN: Unsupported multi-entry loop pattern (BACK_EDGE: B:137:0x02d5 -> B:229:0x02d8). Please report as a decompilation issue!!! */
    @JSONField(serialize = false)
    public void setMsgInfo(MsgItem msgItem) {
        int startPos;
        int iIndexOf;
        ChatChannel allianceChannel;
        this.name = msgItem.getName();
        this.asn = msgItem.getASN();
        if (CommonMessageHelper.isCommonMessage(msgItem) || CommonMessageHelper.isGameShare(msgItem)) {
            this.msg = CommonMessageHelper.getMessageContent(msgItem);
        } else if (msgItem.isVoiceMessage()) {
            this.msg = "[" + LanguageManager.getLangByKey(LanguageKeys.TIP_AUDIO) + "]";
        } else if (msgItem.isLordShowdownMessage()) {
            this.msg = LordShowdownHelper.getContent(msgItem);
        } else {
            this.msg = StringUtils.isNotEmpty(msgItem.translateMsg) ? msgItem.translateMsg : msgItem.msg;
        }
        this.vip = msgItem.getVipLevel();
        this.svip = msgItem.getSVipLevel();
        this.isVersionValid = !msgItem.isVersionInvalid() ? 1 : 0;
        this.sequenceId = msgItem.sequenceId;
        this.createTime = msgItem.createTime;
        this.post = msgItem.post;
        String langByKey = "";
        if (!SwitchManager.isEnable(Constant.CHAT_ANONYMOUS_RED_PACKAGE) && msgItem.isRedPackageMessage()) {
            if (msgItem.isClicked && msgItem.uid != UserManager.getInstance().getCurrentUserId()) {
                this.name = LanguageManager.getLangByKey(LanguageKeys.YOUR_ALLY);
                this.vip = 0;
                this.svip = 0;
                this.asn = "";
            }
            if (!TextUtils.isEmpty(msgItem.localFilePath)) {
                this.post = 2;
                this.msg = LanguageManager.getLangByKey(msgItem.localFilePath);
            }
        }
        int i = msgItem.channelType;
        if (i == 0 || i == 10 || i == 7) {
            this.chatType = 0;
        } else if (i == 1 || i == 15 || i == 8) {
            this.chatType = 2;
        } else if (i == 2 || i == 3 || i == 11 || ChannelUtils.isRandomChat(i)) {
            this.chatType = 4;
        }
        this.isAtMsg = 0;
        if (i == 0 || i == 10) {
            ChatChannel countryChannel = ChannelManager.getInstance().getCountryChannel();
            if (countryChannel != null) {
                this.isAtMsg = countryChannel.hasAtMeMsgInChannel() ? 1 : 0;
            }
        } else if (this.chatType == 2 && (allianceChannel = ChannelManager.getInstance().getAllianceChannel()) != null) {
            this.isAtMsg = allianceChannel.hasAtMeMsgInChannel() ? 1 : 0;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "msgItem.isSelfMsg", Boolean.valueOf(msgItem.isSelfMsg), "msgItem.isAtMeMsg", Boolean.valueOf(msgItem.isAtMeMsg));
        if (i == 0 && msgItem.inputAtList != null && msgItem.inputAtList.size() > 0) {
            Iterator<InputAtContent> it = msgItem.inputAtList.iterator();
            while (true) {
                if (!it.hasNext()) {
                    startPos = -1;
                    break;
                }
                InputAtContent next = it.next();
                if (next != null && next.isNpcAt()) {
                    startPos = next.getStartPos();
                    break;
                }
            }
            if (startPos >= 0 && (iIndexOf = this.msg.indexOf(" ", startPos)) > startPos) {
                String strSubstring = this.msg.substring(0, iIndexOf);
                String strSubstring2 = this.msg.substring(iIndexOf);
                String strSubstring3 = this.msg.substring(startPos, iIndexOf);
                if (strSubstring3.equals("@Agatha")) {
                    StringBuilder sb = new StringBuilder();
                    sb.append(strSubstring.replace(strSubstring3, "@" + LanguageManager.getNPCName()));
                    sb.append(strSubstring2);
                    this.msg = sb.toString();
                }
            }
        }
        if (msgItem.isNpcMessage()) {
            this.name = LanguageManager.getNPCName();
            this.asn = "";
            this.vip = 0;
            this.svip = 0;
        }
        if (msgItem.isEquipMessage()) {
            if (SwitchManager.isEnable(Constant.EQUIP_MESSAGE_OPT)) {
                EquipInfo equipInfo = EquipInfo.parse(msgItem.msg);
                this.attachment = equipInfo.getNameDialog();
                this.colorIndex = equipInfo.getNameColor();
                this.dialog = equipInfo.getDialogId();
            } else {
                String str = msgItem.msg;
                if (StringUtils.isNotEmpty(str)) {
                    String[] strArrSplit = str.split("\\|");
                    if (strArrSplit.length == 2) {
                        this.attachment = strArrSplit[1];
                        if (StringUtils.isNumeric(strArrSplit[0])) {
                            this.colorIndex = Integer.parseInt(strArrSplit[0]);
                        }
                    }
                }
                this.dialog = LanguageKeys.TIP_EQUIP_SHARE;
            }
        } else if (msgItem.isAllianceTaskMessage()) {
            String str2 = msgItem.msg;
            if (StringUtils.isNotEmpty(str2)) {
                String[] strArrSplit2 = str2.split("\\|");
                if (strArrSplit2.length >= 4) {
                    AllianceTaskJson allianceTaskJson = new AllianceTaskJson();
                    allianceTaskJson.setTaskName(strArrSplit2[2]);
                    if (StringUtils.isNumeric(strArrSplit2[0])) {
                        this.colorIndex = Integer.parseInt(strArrSplit2[0]);
                    }
                    String str3 = strArrSplit2[3];
                    if (strArrSplit2.length > 4) {
                        for (int i2 = 4; i2 < strArrSplit2.length; i2++) {
                            str3 = str3 + AESEncryptionHelper.SEPARATOR + strArrSplit2[i2];
                        }
                    }
                    if (StringUtils.isNotEmpty(str3)) {
                        try {
                            List array = JSON.parseArray(str3, AllianceTaskInfo.class);
                            if (array != null && array.size() >= 1 && array.get(0) != null) {
                                allianceTaskJson.setPublisher(((AllianceTaskInfo) array.get(0)).getName());
                                if (array.size() == 1 && strArrSplit2[1].equals(LanguageKeys.TIP_ALLIANCE_TASK_SHARE_1)) {
                                    this.dialog = LanguageKeys.TIP_ALLIANCE_TASK_SHARE_1;
                                    allianceTaskJson.setMsgDialog(LanguageKeys.TIP_ALLIANCE_TASK_SHARE_1);
                                } else if (array.size() == 2 && strArrSplit2[1].equals(LanguageKeys.TIP_ALLIANCE_TASK_SHARE_2)) {
                                    this.dialog = LanguageKeys.TIP_ALLIANCE_TASK_SHARE_2;
                                    allianceTaskJson.setMsgDialog(LanguageKeys.TIP_ALLIANCE_TASK_SHARE_2);
                                    AllianceTaskInfo allianceTaskInfo = (AllianceTaskInfo) array.get(1);
                                    if (allianceTaskInfo != null) {
                                        allianceTaskJson.setReceiver(allianceTaskInfo.getName());
                                    }
                                }
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }
                    try {
                        this.attachment = JSON.toJSONString(allianceTaskJson);
                    } catch (JSONException e2) {
                        e2.printStackTrace();
                    }
                }
            }
        } else if (msgItem.isAllianceTreasureMessage()) {
            this.dialog = LanguageKeys.TIP_ALLIANCE_TREASURE_SHARE;
            this.attachment = msgItem.getAllianceTreasureInfo(1);
            String allianceTreasureInfo = msgItem.getAllianceTreasureInfo(0);
            if (StringUtils.isNotEmpty(allianceTreasureInfo) && StringUtils.isNumeric(allianceTreasureInfo)) {
                this.colorIndex = Integer.parseInt(allianceTreasureInfo);
            }
        } else if (msgItem.isAllianceHelpMessage()) {
            this.msg = LanguageManager.getLangByKey("102528");
        } else if (msgItem.isAllianceJoinMessage()) {
            this.msg = LanguageManager.getLangByKey(LanguageKeys.MSG_ALLIANCE_JOIN) + "(" + LanguageManager.getLangByKey(LanguageKeys.TIP_SYSTEM) + ")";
        } else if (msgItem.isNeedParseDialog() && !msgItem.isNewBattleReport()) {
            String extraDialogMsg = msgItem.parseExtraDialogMsg();
            if (StringUtils.isNotEmpty(extraDialogMsg)) {
                this.msg = extraDialogMsg;
            }
        } else if (msgItem.isNewBattleReport()) {
            this.msg = LanguageManager.getLangByKey(LanguageKeys.TIP_SHARE_LINK);
        } else if (msgItem.isAllianceSkillMessage()) {
            if (StringUtils.isNotEmpty(msgItem.attachmentId)) {
                try {
                    AllianceSkillInfo allianceSkillInfo = (AllianceSkillInfo) JSON.parseObject(msgItem.attachmentId, AllianceSkillInfo.class);
                    if (allianceSkillInfo != null) {
                        String skillId = allianceSkillInfo.getSkillId();
                        if (StringUtils.isNotEmpty(skillId)) {
                            String str4 = (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{skillId});
                            String str5 = (String) JniController.getInstance().excuteJNIMethod("getPropById", new Object[]{skillId, "description"});
                            String str6 = (String) JniController.getInstance().excuteJNIMethod("getPropById", new Object[]{skillId, "base"});
                            if (str6 == null) {
                                str6 = "";
                            }
                            if (str5 == null) {
                                str5 = "";
                            }
                            if (str4 == null) {
                                str4 = "";
                            }
                            if (StringUtils.isEmpty(str6)) {
                                langByKey = str5 + str6;
                            } else {
                                String[] strArrSplit3 = str6.split("\\|");
                                if (strArrSplit3.length == 1) {
                                    langByKey = LanguageManager.getLangByKey(str5, str6);
                                } else if (strArrSplit3.length == 2) {
                                    langByKey = LanguageManager.getLangByKey(str5, strArrSplit3[0], strArrSplit3[1]);
                                }
                            }
                            if (StringUtils.isEmpty(allianceSkillInfo.getPointId())) {
                                this.msg = LanguageManager.getLangByKey(allianceSkillInfo.getDialog(), str4, langByKey);
                            } else {
                                this.msg = LanguageManager.getLangByKey(allianceSkillInfo.getDialog(), allianceSkillInfo.getPointId(), str4, langByKey);
                            }
                        }
                    }
                } catch (JSONException e3) {
                    e3.printStackTrace();
                }
            }
        } else if (msgItem.isLotteryMessage()) {
            this.msg = LanguageManager.getLangByKey(LanguageKeys.TIP_LUCK_WHEEL);
        } else if (msgItem.isCordinateShareMessage()) {
            if (StringUtils.isNotEmpty(msgItem.attachmentId)) {
                this.msg = LanguageManager.getLangByKey(LanguageKeys.TIP_SHARE_CORDINATE, msgItem.attachmentId);
            }
        } else if (msgItem.isAllianceOfficerMessage()) {
            if (StringUtils.isNotEmpty(msgItem.attachmentId)) {
                try {
                    AllianceOfficerAttachment allianceOfficerAttachment = (AllianceOfficerAttachment) JSON.parseObject(msgItem.attachmentId, AllianceOfficerAttachment.class);
                    if (allianceOfficerAttachment != null) {
                        this.msg = LanguageManager.getLangByKey(allianceOfficerAttachment.getDialog(), allianceOfficerAttachment.getName(), LanguageManager.getLangByKey(allianceOfficerAttachment.getOfficer()));
                    }
                } catch (JSONException e4) {
                    e4.printStackTrace();
                }
            }
        } else if (msgItem.isShotMessage()) {
            String shotMsg = msgItem.parseShotMsg();
            if (StringUtils.isNotEmpty(shotMsg)) {
                this.msg = shotMsg;
            }
        } else if (msgItem.isNewEmojMsg()) {
            this.msg = msgItem.parseNewEmojName();
        } else if (msgItem.isMemberAttributeMsg()) {
            this.msg = CrossServiceChatHelper.getMemberAttribute(msgItem).toString();
        }
        if (msgItem.isVersionInvalid()) {
            this.msg = LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT);
        }
    }

    public class AllianceTaskJson {
        private String msgDialog;
        private String publisher;
        private String receiver;
        private String taskName;

        public AllianceTaskJson() {
        }

        public String getTaskName() {
            return this.taskName;
        }

        public void setTaskName(String str) {
            this.taskName = str;
        }

        public String getPublisher() {
            return this.publisher;
        }

        public void setPublisher(String str) {
            this.publisher = str;
        }

        public String getReceiver() {
            return this.receiver;
        }

        public void setReceiver(String str) {
            this.receiver = str;
        }

        public String getMsgDialog() {
            return this.msgDialog;
        }

        public void setMsgDialog(String str) {
            this.msgDialog = str;
        }
    }
}
