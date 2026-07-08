package com.elex.chatservice.model.mail;

import android.content.ContentValues;
import android.database.Cursor;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.alibaba.fastjson.annotation.JSONField;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailIconName;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBDefinition;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.util.LogUtil;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class MailData extends ChannelListItem {
    private static final int CURRENT_PARSE_VERSION = 1;
    private static final int PARSE_VERSION_BASIS = 1;
    public transient ChatChannel channel;
    public transient String channelId;
    private int channelListItemType;
    public String contentText;
    private String contents;
    private List<String> contentsArr;
    private long createTime;
    private String fromName;
    private String fromUser;
    public transient boolean hasMailOpend;
    public transient boolean hasParseForKnight;
    public transient boolean isAtk;
    public transient boolean isDragonTowerMail;
    public transient boolean isKnightActivityFinishMail;
    public transient boolean isKnightMail;
    private int itemIdFlag;
    public transient String language;
    public String mailIcon;
    private int mbLevel;
    public String nameText;
    public transient boolean needParseByForce;
    public transient int parseVersion;
    public transient String pic;
    private transient String recycleReableTime;
    private long recycleTime;
    private int reply;
    private String rewardId;
    private int rewardStatus;
    private int save;
    private int status;
    public transient int tabType;
    public transient String timeText;
    private String title;
    private int type;
    private String uid;
    public transient boolean usePersonalPic;
    private transient String version;

    public MailData() {
        this.type = -1;
        this.uid = "";
        this.title = "";
        this.contents = "";
        this.fromName = "";
        this.fromUser = "";
        this.rewardId = "";
        this.mbLevel = 0;
        this.recycleTime = -1L;
        this.version = "";
        this.pic = "";
        this.tabType = -1;
        this.language = "";
        this.parseVersion = -1;
        this.needParseByForce = false;
        this.hasMailOpend = false;
        this.isKnightMail = false;
        this.isDragonTowerMail = false;
        this.isKnightActivityFinishMail = false;
        this.hasParseForKnight = false;
        this.recycleReableTime = "";
        this.nameText = "";
        this.contentText = "";
        this.mailIcon = "";
        this.channelListItemType = -1;
        this.timeText = "";
        this.usePersonalPic = false;
        this.channel = null;
        this.channelId = "";
    }

    public List<String> getContentsArr() {
        return this.contentsArr;
    }

    public void setContentsArr(List<String> list) {
        this.contentsArr = list;
    }

    @JSONField(serialize = false)
    public boolean isParseVersionOld() {
        return this.parseVersion < 1;
    }

    @JSONField(serialize = false)
    public boolean isHasParseForKnight() {
        return this.hasParseForKnight;
    }

    @JSONField(serialize = false)
    public void setHasParseForKnight(boolean z) {
        this.hasParseForKnight = z;
    }

    public void setNeedParseByForce(boolean z) {
        this.needParseByForce = z;
    }

    public void updateParseVersion() {
        this.parseVersion = 1;
    }

    public void setMailData(MailData mailData) {
        this.type = mailData.type;
        this.createTime = mailData.createTime;
        this.status = mailData.status;
        this.reply = mailData.reply;
        this.rewardStatus = mailData.rewardStatus;
        this.itemIdFlag = mailData.itemIdFlag;
        this.save = mailData.save;
        this.mbLevel = mailData.mbLevel;
        this.uid = mailData.uid;
        this.title = mailData.title;
        this.contents = mailData.contents;
        this.fromName = mailData.fromName;
        this.fromUser = mailData.fromUser;
        this.rewardId = mailData.rewardId;
        this.recycleTime = mailData.recycleTime;
        this.version = mailData.version;
        this.channelId = mailData.channelId;
        this.parseVersion = mailData.parseVersion;
        this.language = mailData.language;
        this.needParseByForce = mailData.needParseByForce;
        this.hasMailOpend = mailData.hasMailOpend;
        this.isKnightMail = mailData.isKnightMail;
        this.isDragonTowerMail = mailData.isDragonTowerMail;
        this.isKnightActivityFinishMail = mailData.isKnightActivityFinishMail;
        this.hasParseForKnight = mailData.hasParseForKnight;
        this.channelListItemType = mailData.channelListItemType;
    }

    public void setMailDealStatus() {
        if (this.type == 36 && StringUtils.isNotEmpty(this.contents) && this.contents.contains("\"deal\":0")) {
            this.contents = this.contents.replace("\"deal\":0", "\"deal\":1");
        }
    }

    public MailData(Cursor cursor) {
        this.type = -1;
        this.uid = "";
        this.title = "";
        this.contents = "";
        this.fromName = "";
        this.fromUser = "";
        this.rewardId = "";
        this.mbLevel = 0;
        this.recycleTime = -1L;
        this.version = "";
        this.pic = "";
        this.tabType = -1;
        this.language = "";
        this.parseVersion = -1;
        this.needParseByForce = false;
        this.hasMailOpend = false;
        this.isKnightMail = false;
        this.isDragonTowerMail = false;
        this.isKnightActivityFinishMail = false;
        this.hasParseForKnight = false;
        this.recycleReableTime = "";
        this.nameText = "";
        this.contentText = "";
        this.mailIcon = "";
        this.channelListItemType = -1;
        this.timeText = "";
        this.usePersonalPic = false;
        this.channel = null;
        this.channelId = "";
        try {
            this.type = cursor.getInt(cursor.getColumnIndex("Type"));
            this.createTime = cursor.getLong(cursor.getColumnIndex("CreateTime"));
            this.status = cursor.getInt(cursor.getColumnIndex("Status"));
            this.reply = cursor.getInt(cursor.getColumnIndex(DBDefinition.MAIL_REPLY));
            this.rewardStatus = cursor.getInt(cursor.getColumnIndex(DBDefinition.MAIL_REWARD_STATUS));
            this.itemIdFlag = cursor.getInt(cursor.getColumnIndex(DBDefinition.MAIL_ITEM_ID_FLAG));
            this.save = cursor.getInt(cursor.getColumnIndex(DBDefinition.MAIL_SAVE_FLAG));
            this.uid = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_ID));
            this.channelId = cursor.getString(cursor.getColumnIndex("ChannelID"));
            this.title = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_TITLE));
            this.contents = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_CONTENTS));
            this.fromName = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_FROM_NAME));
            this.fromUser = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_FROM_USER_ID));
            this.rewardId = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_REWARD_ID));
            if (this.type == 16) {
                this.version = this.fromUser;
            }
            this.nameText = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_TITLE_TEXT));
            this.contentText = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_SUMMARY));
            this.language = cursor.getString(cursor.getColumnIndex(DBDefinition.MAIL_LANGUAGE));
            this.recycleTime = cursor.getLong(cursor.getColumnIndex(DBDefinition.RECYCLE_TIME));
            this.parseVersion = cursor.getInt(cursor.getColumnIndex(DBDefinition.PARSE_VERSION));
            this.mbLevel = cursor.getInt(cursor.getColumnIndex(DBDefinition.MAIL_REWARD_LEVEL));
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    @JSONField(serialize = false)
    public ContentValues getContentValues() {
        ContentValues contentValues = new ContentValues();
        contentValues.put(DBDefinition.COLUMN_TABLE_VER, (Integer) 26);
        contentValues.put("Type", Integer.valueOf(this.type));
        contentValues.put("CreateTime", Long.valueOf(this.createTime));
        contentValues.put("Status", Integer.valueOf(this.status));
        contentValues.put(DBDefinition.MAIL_REPLY, Integer.valueOf(this.reply));
        contentValues.put(DBDefinition.MAIL_REWARD_STATUS, Integer.valueOf(this.rewardStatus));
        contentValues.put(DBDefinition.MAIL_ITEM_ID_FLAG, Integer.valueOf(this.itemIdFlag));
        contentValues.put(DBDefinition.MAIL_SAVE_FLAG, Integer.valueOf(this.save));
        contentValues.put(DBDefinition.MAIL_ID, this.uid);
        contentValues.put("ChannelID", this.channelId);
        contentValues.put(DBDefinition.MAIL_TITLE, this.title);
        contentValues.put(DBDefinition.MAIL_CONTENTS, this.contents);
        contentValues.put(DBDefinition.MAIL_FROM_NAME, this.fromName);
        contentValues.put(DBDefinition.MAIL_FROM_USER_ID, this.fromUser);
        contentValues.put(DBDefinition.MAIL_REWARD_ID, this.rewardId);
        contentValues.put(DBDefinition.MAIL_TITLE_TEXT, this.nameText);
        contentValues.put(DBDefinition.MAIL_SUMMARY, this.contentText);
        contentValues.put(DBDefinition.MAIL_LANGUAGE, this.language);
        contentValues.put(DBDefinition.PARSE_VERSION, Integer.valueOf(this.parseVersion));
        contentValues.put(DBDefinition.MAIL_REWARD_LEVEL, Integer.valueOf(this.mbLevel));
        contentValues.put(DBDefinition.RECYCLE_TIME, Long.valueOf(this.recycleTime));
        return contentValues;
    }

    public String getReableRecycleTime() {
        return TimeManager.getRecycleTime(this.recycleTime);
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    public long getRecycleTime() {
        return this.recycleTime;
    }

    public void setRecycleTime(long j) {
        this.recycleTime = j;
    }

    public boolean canDelete() {
        return (this.rewardId.equals("") || this.rewardStatus != 0) && this.save != 1;
    }

    public void parseContents() {
        if (this.type == 16) {
            this.version = this.fromUser;
        }
        parseMailCellIcon();
        this.timeText = TimeManager.getReadableTime(this.createTime);
        if (needParseContent()) {
            parseMailTypeTab();
            parseMailName();
            parseContentText();
            this.language = ConfigManager.getInstance().gameLang;
            updateParseVersion();
        }
    }

    @JSONField(serialize = false)
    public boolean isUserMail() {
        int i = this.type;
        return i <= 1 || i == 20 || i == 31 || i == 24 || i == 23;
    }

    public void parseMailTypeTab() {
        int i = this.type;
        if (i < 0 || i >= 48) {
            return;
        }
        if (i == 4 || i == 6 || i == 8 || i == 9 || i == 30 || i == 48) {
            this.tabType = 4;
            return;
        }
        if (i == 13) {
            this.tabType = 3;
            return;
        }
        if (i == 10 || i == 15 || i == 16) {
            this.tabType = 2;
            return;
        }
        if (i <= 1 || i == 20 || i == 31) {
            this.tabType = 0;
            return;
        }
        if (i == 24 || i == 23) {
            if (UserManager.getInstance().getCurrentUser().mGmod == 2 || UserManager.getInstance().getCurrentUser().mGmod == 5) {
                this.tabType = 5;
                return;
            } else {
                this.tabType = 0;
                return;
            }
        }
        this.tabType = 1;
    }

    private void parseMailCellIcon() {
        int i = this.type;
        if (i == 2) {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_SYSTEM);
        } else if (i == 33) {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_INVITE_REJECTED);
        } else if (i == 42) {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_NEW_WORLD_BOSS);
        } else if (i == 48) {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_REPORT);
        } else if (i != 4) {
            if (i == 5) {
                this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_RESOURCE);
            } else if (i == 6) {
                this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_DETECT);
            } else if (i == 26) {
                this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_INVITE_MOVE);
            } else if (i == 27) {
                this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_INVITE_KICKEDOUT);
            } else if (i == 30) {
                this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_REPORT);
            } else if (i != 31) {
                switch (i) {
                    case 8:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_DETECT);
                        break;
                    case 9:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_CAMP);
                        break;
                    case 10:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_SYSTEM);
                        break;
                    case 11:
                        this.mailIcon = this.pic;
                        this.usePersonalPic = true;
                        break;
                    case 12:
                        this.mailIcon = this.pic;
                        this.usePersonalPic = true;
                        break;
                    case 13:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_SYSTEM);
                        break;
                    case 14:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_EXPLORE);
                        break;
                    case 15:
                        if (StringUtils.isNotEmpty(this.title) && this.title.equals(LanguageKeys.MAIL_TITLE_114020)) {
                            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_SYSTEM_VIP);
                        } else {
                            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_SYSTEM);
                        }
                        break;
                    case 16:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_ANNOUNCEMENT);
                        break;
                    case 17:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_INVITE_JOIN_ALLIANCE);
                        break;
                    case 18:
                        this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.CHANNEL_ICON_MONSTER);
                        break;
                    case 19:
                        this.mailIcon = this.pic;
                        this.usePersonalPic = true;
                        break;
                    case 20:
                        this.mailIcon = this.pic;
                        this.usePersonalPic = true;
                        break;
                }
            } else {
                this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_CHAT_ROOM);
            }
        } else if (this.isAtk) {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_CITY_VICTORY);
        } else {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_CITY_DEFENT_VICTORY);
        }
        if (isWorldBossKillRewardMail() || isAllianceBossKillRewardMail()) {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_BATTLE_REPORT);
        }
        String str = this.mailIcon;
        if (str == null || str.equals("")) {
            this.mailIcon = MailManager.getInstance().getMailIconByName(MailIconName.MAIL_ICON_SYSTEM);
        }
    }

    public void parseMailName() {
        int i = this.type;
        if (i == 21) {
            this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_RESOURCEHELP);
        } else if (i == 24 || i == 23) {
            this.nameText = "[MOD]" + this.fromName;
        } else if (i == 17) {
            this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_INVITE);
        } else if (i == 27) {
            this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_QUITALLIANCE);
        } else if (i == 28) {
            if (UserManager.getInstance().getUser(this.fromUser) != null && !UserManager.getInstance().getUser(this.fromUser).asn.equals("")) {
                this.nameText = "(" + UserManager.getInstance().getUser(this.fromUser).asn + ")" + this.fromName;
            } else {
                this.nameText = this.fromName;
            }
        } else if (i == 30 || isWorldBossKillRewardMail()) {
            this.nameText = LanguageManager.getLangByKey("137451");
        } else if (this.type == 48 || isAllianceBossKillRewardMail()) {
            this.nameText = LanguageManager.getLangByKey("2910538");
        } else {
            int i2 = this.type;
            if (i2 == 5) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_NAME_RESOURCE);
            } else if (i2 == 10 || i2 == 2) {
                if (StringUtils.isNotEmpty(this.title) && this.title.equals(LanguageKeys.MAIL_TITLE_115429)) {
                    if (StringUtils.isNotEmpty(this.fromName)) {
                        this.nameText = this.fromName;
                    } else {
                        this.nameText = LanguageManager.getNPCName();
                    }
                }
            } else if (i2 == 33) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_115464);
            } else if (i2 == 18) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_103715);
            } else if (i2 == 42) {
                this.nameText = LanguageManager.getLangByKey("137451");
            } else if (i2 == 6) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MENU_DETECTREPORT);
                if (this.itemIdFlag == 0 && StringUtils.isNotEmpty(this.title)) {
                    if (this.title.equals("1")) {
                        this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105523);
                    } else {
                        this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105567);
                    }
                }
                if (StringUtils.isNotEmpty(this.title) && this.title.equals("164181")) {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_164182);
                }
                if (StringUtils.isNotEmpty(this.title) && this.title.equals("164550")) {
                    this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_164542);
                }
            } else if (i2 == 13) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_STUDIO);
            } else if (i2 == 16) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_NOTICE);
            } else if (i2 == 36 && StringUtils.isNotEmpty(this.title)) {
                this.nameText = LanguageManager.getLangByKey(this.title);
            }
        }
        if (StringUtils.isNotEmpty(this.fromName) && StringUtils.isNumeric(this.fromName) && !this.fromName.contains(InstructionFileId.DOT)) {
            this.nameText = LanguageManager.getLangByKey(this.fromName);
        }
        if (StringUtils.isEmpty(this.nameText)) {
            int i3 = this.tabType;
            if (i3 == 4) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_FIGHT);
            } else if (i3 == 5) {
                this.nameText = LanguageManager.getLangByKey("132000");
            } else if (i3 == 3) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_STUDIO);
            } else if (i3 == 1) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.TIP_SYSTEM);
            } else if (i3 == 2) {
                this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_NOTICE);
            }
        }
        if (this.fromName.equals("3000001") || this.fromName.equals(LanguageKeys.NPC_NAME)) {
            this.nameText = LanguageManager.getNPCName();
        }
    }

    public void parseContentText() {
        if (StringUtils.isNotEmpty(this.title)) {
            this.contentText = this.title.replaceAll("\n", " ");
            if (this.title.equals(LanguageKeys.MAIL_TITLE_CASTLEMOVE)) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_CASTLEMOVE);
            } else if (this.title.equals(LanguageKeys.MAIL_BATTLE_TITLE)) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_BATTLE_TITLE);
            } else if (this.title.equals(LanguageKeys.MAIL_NEWPLAYER_MOVECASTAL)) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_NEWPLAYER_MOVECASTAL);
            } else if (this.title.equals(LanguageKeys.MAIL_INVITE_MOVECASTAL)) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_INVITE_MOVECASTAL);
            } else if (this.title.equals(LanguageKeys.MAIL_ALLIANCE_APPLY)) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_ALLIANCE_APPLY);
            } else if (this.title.equals(LanguageKeys.MAIL_ENEMY_KILL)) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_ENEMY_KILL);
            } else if (this.title.equals(LanguageKeys.MAIL_ALLIANCE_REWARD)) {
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_ALLIANCE_REWARD);
            } else if (StringUtils.isNumeric(this.title)) {
                this.contentText = LanguageManager.getLangByKey(this.title);
            }
        }
        if (this.itemIdFlag == 1) {
            String[] strArrSplit = this.contents.split("\\|");
            int length = strArrSplit.length;
            if (length != 2) {
                if (length == 5) {
                    if (strArrSplit[0].equals("115336")) {
                        this.contentText = LanguageManager.getLangByKey(strArrSplit[3], LanguageManager.getLangByKey(LanguageKeys.MAIL_ALLIANCE_CASTLE, strArrSplit[4]));
                    }
                } else if (length == 6 && (strArrSplit[1].equals("") || strArrSplit[2].equals(""))) {
                    this.contentText = LanguageManager.getLangByKey(strArrSplit[4], LanguageManager.getLangByKey(LanguageKeys.MAIL_ALLIANCE_CASTLE, strArrSplit[5]));
                }
            } else if (strArrSplit[0].equals("170147") && this.title.equals("170146")) {
                this.contentText = LanguageManager.getLangByKey("170146", (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{strArrSplit[1]}));
            } else if (strArrSplit[0].equals("170156") && this.title.equals("170155")) {
                this.contentText = LanguageManager.getLangByKey("170155", (String) JniController.getInstance().excuteJNIMethod("getNameById", new Object[]{strArrSplit[1]}));
            }
        }
        int i = this.type;
        if (i == 29) {
            String[] strArrSplit2 = this.contents.split("\\|");
            if (strArrSplit2.length > 4) {
                String str = strArrSplit2[1];
                if (!strArrSplit2[2].equals("")) {
                    str = "(" + strArrSplit2[2] + ")" + str;
                }
                this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_GIFT, str);
            }
        } else if (i == 12 || i == 14) {
            this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TABNAME_WORLDEXPLORE);
        } else if (i == 11) {
            this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_WOUNDED);
        } else if (i == 6) {
            if (this.itemIdFlag == 1) {
                if (!this.contents.equals("") && this.contents.length() > 6) {
                    String[] strArrSplit3 = this.contents.split("\\|");
                    if (strArrSplit3.length >= 2 && strArrSplit3[0].equals("105554")) {
                        this.contentText = LanguageManager.getLangByKey("105554", strArrSplit3[1]);
                    }
                }
            } else {
                if (this.title.equals("1")) {
                    this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105523);
                } else {
                    this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105567);
                }
                String[] strArrSplit4 = this.contents.split("\\|");
                int length2 = strArrSplit4.length;
                if (length2 == 1) {
                    this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105524, this.contents);
                } else if (length2 == 3) {
                    String str2 = strArrSplit4[0];
                    String str3 = strArrSplit4[1];
                    if (str3.equals("1")) {
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_137429, str2);
                    } else if (str3.equals("2")) {
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_137431, str2);
                    } else if (str3.equals("3")) {
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_137430, str2);
                    } else if (str3.equals("12")) {
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_140183, str2, LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_110081));
                        this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_140181, LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_110081));
                    } else if (str3.equals("10")) {
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_140183, str2, LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_110172));
                        this.nameText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_140181, LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_110172));
                    } else {
                        this.contentText = LanguageManager.getLangByKey(LanguageKeys.MAIL_TITLE_105524, str2);
                    }
                }
            }
        } else if (i == 28) {
            this.contentText = this.contents;
        } else if (i == 36 && StringUtils.isNotEmpty(this.contents)) {
            try {
                AllianceOfficerMailContents allianceOfficerMailContents = (AllianceOfficerMailContents) JSON.parseObject(this.contents, AllianceOfficerMailContents.class);
                if (allianceOfficerMailContents != null && StringUtils.isNotEmpty(allianceOfficerMailContents.getDialogId())) {
                    String officer = allianceOfficerMailContents.getOfficer();
                    if (StringUtils.isNotEmpty(allianceOfficerMailContents.getOperator())) {
                        if (StringUtils.isNotEmpty(officer)) {
                            String[] strArrSplit5 = officer.split("__");
                            if (strArrSplit5.length == 1) {
                                this.contentText = LanguageManager.getLangByKey(allianceOfficerMailContents.getDialogId(), allianceOfficerMailContents.getOperator(), LanguageManager.getLangByKey(strArrSplit5[0]));
                            } else if (strArrSplit5.length == 2) {
                                this.contentText = LanguageManager.getLangByKey(allianceOfficerMailContents.getDialogId(), allianceOfficerMailContents.getOperator(), LanguageManager.getLangByKey(strArrSplit5[0]), LanguageManager.getLangByKey(strArrSplit5[1]));
                            }
                        } else {
                            this.contentText = LanguageManager.getLangByKey(allianceOfficerMailContents.getDialogId(), allianceOfficerMailContents.getOperator());
                        }
                    }
                }
            } catch (JSONException e) {
                e.printStackTrace();
            }
        }
        if (!StringUtils.isNotEmpty(this.contentText) || this.contentText.length() <= 50) {
            return;
        }
        this.contentText = this.contentText.substring(0, 50);
        this.contentText += "...";
    }

    @JSONField(serialize = false)
    public boolean isComplexMail() {
        int i = this.type;
        return i == 4 || i == 5 || i == 8 || i == 9 || i == 14 || i == 17 || i == 25 || i == 18 || i == 42 || i == 21 || i == 26 || i == 27 || i == 30 || i == 48 || i == 33;
    }

    public boolean needParseContent() {
        return (StringUtils.isNotEmpty(this.nameText) && StringUtils.isNotEmpty(this.contentText) && !isParseVersionOld() && !StringUtils.isNumeric(this.nameText) && !StringUtils.isNumeric(this.contentText) && StringUtils.isNotEmpty(this.language) && TranslateHelper.isSameGameLang(this.language)) ? false : true;
    }

    @JSONField(serialize = false)
    public String getChannelId() {
        if (ChatServiceController.isNewMailUIEnable) {
            return getNewChannelId();
        }
        return getOldChannelId();
    }

    @JSONField(serialize = false)
    public String getOldChannelId() {
        String str;
        if (this.tabType < 0) {
            parseMailTypeTab();
        }
        int i = this.tabType;
        if (i == 1) {
            str = MailManager.CHANNELID_SYSTEM;
        } else if (i == 2) {
            str = MailManager.CHANNELID_NOTICE;
        } else if (i == 3) {
            str = MailManager.CHANNELID_STUDIO;
        } else if (i == 4) {
            str = MailManager.CHANNELID_FIGHT;
        } else {
            str = i != 5 ? "" : MailManager.CHANNELID_MOD;
        }
        int i2 = this.type;
        if (i2 == 5) {
            return MailManager.CHANNELID_RESOURCE;
        }
        if (i2 == 18) {
            return MailManager.CHANNELID_MONSTER;
        }
        return i2 == 21 ? MailManager.CHANNELID_RESOURCE_HELP : str;
    }

    @JSONField(serialize = false)
    public boolean isKnightMail() {
        return this.isKnightMail;
    }

    @JSONField(serialize = false)
    public void setIsKnightMail(boolean z) {
        this.isKnightMail = z;
    }

    @JSONField(serialize = false)
    public boolean isKnightActivityFinish() {
        return this.isKnightActivityFinishMail;
    }

    @JSONField(serialize = false)
    public String getNewChannelId() {
        if (StringUtils.isNotEmpty(this.rewardId) && this.rewardStatus == 1 && !isLock() && !isUnread()) {
            return MailManager.CHANNELID_RECYCLE_BIN;
        }
        int i = this.type;
        if (i == 2) {
            return (this.title.equals(LanguageKeys.MAIL_TITLE_114111) || this.title.equals(LanguageKeys.MAIL_TITLE_105726) || this.title.equals(LanguageKeys.MAIL_TITLE_105727) || this.title.equals(LanguageKeys.MAIL_TITLE_105728) || this.title.equals(LanguageKeys.MAIL_TITLE_105729) || this.title.equals(LanguageKeys.MAIL_TITLE_105730) || this.title.equals(LanguageKeys.MAIL_TITLE_115429) || this.title.equals("9100164") || this.title.equals("9100165") || this.title.equals("9100166") || this.title.equals("9100167") || this.title.equals("9100168")) ? "alliance" : (isWorldBossKillRewardMail() || isAllianceBossKillRewardMail() || isKnightActivityStartMail() || this.title.equals("150335") || this.title.equals("150717")) ? "event" : this.title.equals(LanguageKeys.MAIL_TITLE_105742) ? MailManager.CHANNELID_FIGHT : MailManager.CHANNELID_SYSTEM;
        }
        if (i == 4) {
            if (!this.hasParseForKnight) {
                this.needParseByForce = true;
                MailData mailDataContent = MailManager.getInstance().parseMailDataContent(this);
                this.isKnightMail = mailDataContent.isKnightMail;
                this.isDragonTowerMail = mailDataContent.isDragonTowerMail;
            }
            if (isKnightMail()) {
                return MailManager.CHANNELID_KNIGHT;
            }
            if (this.isDragonTowerMail && MailManager.dragonTowerMailEnable) {
                return MailManager.CHANNELID_DRAGON_TOWER;
            }
            return isKnightActivityFinish() ? "event" : MailManager.CHANNELID_FIGHT;
        }
        if (i == 3) {
            return MailManager.CHANNELID_SYSTEM;
        }
        if (i == 42) {
            return MailManager.CHANNELID_NEW_WORLD_BOSS;
        }
        if (i == 48) {
            return "event";
        }
        if (i == 5) {
            return MailManager.CHANNELID_RESOURCE;
        }
        if (i == 6) {
            return MailManager.CHANNELID_FIGHT;
        }
        if (i == 50) {
            return MailManager.CHANNELID_REPUTATION;
        }
        if (i == 51) {
            return "event";
        }
        switch (i) {
            case 8:
            case 9:
                return MailManager.CHANNELID_FIGHT;
            case 10:
            case 11:
                return MailManager.CHANNELID_SYSTEM;
            default:
                switch (i) {
                    case 13:
                    case 16:
                        return MailManager.CHANNELID_STUDIO;
                    case 14:
                    case 19:
                        return MailManager.CHANNELID_FIGHT;
                    case 15:
                        return MailManager.CHANNELID_SYSTEM;
                    case 17:
                    case 20:
                    case 21:
                        return "alliance";
                    case 18:
                        return MailManager.CHANNELID_MONSTER;
                    default:
                        switch (i) {
                            case 25:
                            case 26:
                            case 27:
                            case 29:
                                return "alliance";
                            case 28:
                                return MailManager.CHANNELID_SYSTEM;
                            case 30:
                                return "event";
                            default:
                                switch (i) {
                                    case 33:
                                    case 34:
                                    case 35:
                                    case 36:
                                        return "alliance";
                                    default:
                                        return "";
                                }
                        }
                }
        }
    }

    public String toString() {
        return "[MailData]: uid = " + this.uid + " type = " + this.type + " title:" + this.title;
    }

    public int getType() {
        return this.type;
    }

    public void setType(int i) {
        this.type = i;
    }

    public long getCreateTime() {
        return this.createTime;
    }

    public void setCreateTime(long j) {
        this.createTime = j;
    }

    public int getStatus() {
        return this.status;
    }

    public void setStatus(int i) {
        this.status = i;
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    @JSONField(serialize = false)
    public boolean isUnread() {
        return this.status == 0;
    }

    public int getReply() {
        return this.reply;
    }

    public void setReply(int i) {
        this.reply = i;
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    public boolean hasReward() {
        return StringUtils.isNotEmpty(this.rewardId) && this.rewardStatus == 0;
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    @JSONField(serialize = false)
    public boolean isLock() {
        return getSave() == 1;
    }

    public int getRewardStatus() {
        return this.rewardStatus;
    }

    public void setRewardStatus(int i) {
        this.rewardStatus = i;
    }

    public int getItemIdFlag() {
        return this.itemIdFlag;
    }

    public void setItemIdFlag(int i) {
        this.itemIdFlag = i;
    }

    public int getSave() {
        return this.save;
    }

    public void setSave(int i) {
        this.save = i;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public String getTitle() {
        return this.title;
    }

    public void setTitle(String str) {
        this.title = str;
    }

    public String getContents() {
        return this.contents;
    }

    public void setContents(String str) {
        this.contents = str;
    }

    public String getFromName() {
        return this.fromName;
    }

    public void setFromName(String str) {
        this.fromName = str;
    }

    public String getFromUser() {
        return this.fromUser;
    }

    public void setFromUser(String str) {
        this.fromUser = str;
    }

    public String getRewardId() {
        return this.rewardId;
    }

    public void setRewardId(String str) {
        this.rewardId = str;
    }

    @JSONField(serialize = false)
    public String getVersion() {
        return this.version;
    }

    @JSONField(serialize = false)
    public void setVersion(String str) {
        this.version = str;
    }

    @Override // com.elex.chatservice.model.ChannelListItem
    @JSONField(serialize = false)
    public long getChannelTime() {
        return getCreateTime();
    }

    @JSONField(serialize = false)
    public boolean isWorldBossKillRewardMail() {
        return this.itemIdFlag == 1 && StringUtils.isNotEmpty(this.title) && this.title.equals(LanguageKeys.MAIL_TITLE_137460);
    }

    @JSONField(serialize = false)
    public boolean isAllianceBossKillRewardMail() {
        return this.itemIdFlag == 1 && StringUtils.isNotEmpty(this.title) && this.title.equals(LanguageKeys.MAIL_TITLE_2910539);
    }

    @JSONField(serialize = false)
    public boolean isKnightActivityStartMail() {
        return StringUtils.isNotEmpty(this.title) && this.title.equals(LanguageKeys.MAIL_TITLE_133270);
    }

    public int getMbLevel() {
        return this.mbLevel;
    }

    public void setMbLevel(int i) {
        this.mbLevel = i;
    }

    public boolean isChannelMail() {
        String channelId = getChannelId();
        if (StringUtils.isNotEmpty(channelId)) {
            return channelId.equals(MailManager.CHANNELID_REPUTATION) || channelId.equals(MailManager.CHANNELID_KNIGHT) || channelId.equals(MailManager.CHANNELID_RESOURCE) || channelId.equals(MailManager.CHANNELID_MONSTER) || channelId.equals(MailManager.CHANNELID_NEW_WORLD_BOSS);
        }
        return false;
    }

    public boolean isSpecialActivityMail() {
        return StringUtils.isNotEmpty(this.title) && ((this.title.contains("回归专享") && this.title.contains("官方助力") && this.title.contains("直升16堡")) || this.title.equals("【回归专享】 官方助力  直升16堡") || ((this.title.contains("Exclusive rewards for coming back") && this.title.contains("Official assistant") && this.title.contains("upgrade to Lv.16 directly")) || this.title.equals("[Exclusive rewards for coming back]Official assistant, upgrade to Lv.16 directly") || ((this.title.contains("복귀전용") && this.title.contains("공식") && this.title.contains("16캐슬 직행 지원")) || this.title.equals("[복귀전용] 공식 16캐슬 직행 지원"))));
    }

    public String getNameText() {
        return this.nameText;
    }

    public void setNameText(String str) {
        this.nameText = str;
    }

    public String getContentText() {
        return this.contentText;
    }

    public void setContentText(String str) {
        this.contentText = str;
    }

    public String getMailIcon() {
        return this.mailIcon;
    }

    public void setMailIcon(String str) {
        this.mailIcon = str;
    }

    public int getChannelListItemType() {
        if (this.channelListItemType == -1) {
            String channelId = getChannelId();
            if (channelId.equals("alliance")) {
                this.channelListItemType = 3;
            } else if (channelId.equals(MailManager.CHANNELID_FIGHT)) {
                this.channelListItemType = 4;
            } else if (channelId.equals("event")) {
                this.channelListItemType = 5;
            } else if (channelId.equals(MailManager.CHANNELID_STUDIO)) {
                this.channelListItemType = 6;
            } else if (channelId.equals(MailManager.CHANNELID_SYSTEM)) {
                this.channelListItemType = 7;
            } else if (channelId.equals(MailManager.CHANNELID_DRAGON_TOWER)) {
                this.channelListItemType = 8;
            } else if (channelId.equals(MailManager.CHANNELID_RECYCLE_BIN)) {
                this.channelListItemType = 9;
            } else if (channelId.equals(MailManager.CHANNELID_RESOURCE)) {
                this.channelListItemType = 11;
            } else if (channelId.equals(MailManager.CHANNELID_MONSTER)) {
                this.channelListItemType = 12;
            } else if (channelId.equals(MailManager.CHANNELID_NEW_WORLD_BOSS)) {
                this.channelListItemType = 13;
            } else if (channelId.equals(MailManager.CHANNELID_KNIGHT)) {
                this.channelListItemType = 14;
            } else if (channelId.equals(MailManager.CHANNELID_REPUTATION)) {
                this.channelListItemType = 15;
            }
        }
        return this.channelListItemType;
    }

    public void setChannelListItemType(int i) {
        this.channelListItemType = i;
    }

    public void setContentFromContentArr() {
        List<String> list = this.contentsArr;
        if (list == null || list.size() == 0) {
            return;
        }
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < this.contentsArr.size(); i++) {
            sb.append(this.contentsArr.get(i));
        }
        this.contents = sb.toString();
        this.contentsArr = null;
    }
}
