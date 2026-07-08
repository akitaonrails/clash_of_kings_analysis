package com.elex.ecg.chatui.data.api.impl;

import android.text.TextUtils;
import com.elex.chatservice.chatui.chatfloat.ChatFloatManager;
import com.elex.chatservice.chatui.database.ChatDBManager;
import com.elex.chatservice.chatui.helper.BlockHelper;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.LastMessageHelper;
import com.elex.chatservice.chatui.listener.MessageListener;
import com.elex.chatservice.chatui.listener.MessageWrapper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.config.PresetStatementManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.PresetStatement;
import com.elex.chatservice.model.TeamInfo;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.ecg.chatui.data.api.ConversationApi;
import com.elex.ecg.chatui.data.model.ConversationType;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IConversationList;
import com.elex.ecg.chatui.data.model.impl.conversation.AllianceConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.AllianceSystemConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.BattleConversion;
import com.elex.ecg.chatui.data.model.impl.conversation.Conversation;
import com.elex.ecg.chatui.data.model.impl.conversation.ConversationList;
import com.elex.ecg.chatui.data.model.impl.conversation.CountryConversion;
import com.elex.ecg.chatui.data.model.impl.conversation.CountrySystemConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.GlobalConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.LocalConversation;
import com.elex.ecg.chatui.data.model.impl.conversation.SystemConversation;
import com.elex.ecg.chatui.data.utils.WrapUtils;
import io.reactivex.Single;
import io.reactivex.SingleEmitter;
import io.reactivex.SingleOnSubscribe;
import io.reactivex.schedulers.Schedulers;
import io.reactivex.subjects.PublishSubject;
import io.reactivex.subjects.Subject;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class ConversationApiImpl implements ConversationApi, MessageListener {
    private static final String TAG = "ConversationApiImpl";
    private final Subject<String> mSubject = PublishSubject.create();
    private final Subject<Object> mScrollSubject = PublishSubject.create();
    private final ConversationApiImplWrapper mWrapper = new ConversationApiImplWrapper();

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public void exitConversation(String str, int i) {
    }

    @Override // com.elex.ecg.chatui.data.api.BaseApi
    public void init() {
        MessageWrapper.getInstance().registerMessageListener(this);
    }

    @Override // com.elex.ecg.chatui.data.api.BaseApi
    public void destroy() {
        MessageWrapper.getInstance().removeMessageListener(this);
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Subject getChatSubject() {
        return this.mSubject;
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Subject getScrollSubject() {
        return this.mScrollSubject;
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public void enterConversation(String str, int i) {
        enterConversationImpl(str, i);
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public boolean hasBattleConversation() {
        return ChatServiceController.getInstance().needShowBattleFieldChannel();
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public boolean hasAllianceConversation() {
        UserInfo currentUser = UserManager.getInstance().getCurrentUser();
        return (currentUser == null || TextUtils.isEmpty(currentUser.allianceId)) ? false : true;
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public boolean hasWorldChpTeamConversation() {
        TeamInfo teamInfo = ChatServiceController.getTeamInfo();
        return teamInfo != null && teamInfo.isTeamMode();
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Single<IConversationList> querySingleConversationList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleConversationList();
        }
        return Single.just(getConversationList());
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Single<IConversationList> querySingleBlockConversationList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleBlockConversationList();
        }
        return Single.just(getBlockConversationList());
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Single<IConversationList> querySingleModConversationList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleModConversationList();
        }
        return Single.just(getModConversationList());
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Single<IConversationList> querySingleCustomConversationList() {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleCustomConversationList();
        }
        return Single.just(getCustomConversationList());
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Single<IConversation> querySingleConversation(String str, int i) {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleConversation(str, i);
        }
        return Single.just(getConversation(str, i));
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Single<Boolean> querySingleMoreMessage(String str, int i) {
        if (SwitchManager.isEnable(Constant.CHAT_LOAD_THREAD_OPT)) {
            return this.mWrapper.querySingleMoreMessage(str, i);
        }
        return Single.just(Boolean.valueOf(getMoreMessage(str, i)));
    }

    @Override // com.elex.ecg.chatui.data.api.ConversationApi
    public Single<List<PresetStatement>> queryPresetStatementList() {
        return Single.just(PresetStatementManager.getPresetStatement());
    }

    @Override // com.elex.chatservice.chatui.listener.MessageListener
    public void onMessageSend(ChatChannel chatChannel, MsgItem msgItem) {
        notifyMessageSend(chatChannel, msgItem);
    }

    @Override // com.elex.chatservice.chatui.listener.MessageListener
    public void onScrollText(MsgItem msgItem) {
        notifyScrollText(msgItem);
    }

    @Override // com.elex.chatservice.chatui.listener.MessageListener
    public void onReceive(ChatChannel chatChannel) {
        notifyConversation(chatChannel);
    }

    @Override // com.elex.chatservice.chatui.listener.MessageListener
    public void onLoadMore(ChatChannel chatChannel) {
        notifyConversation(chatChannel);
    }

    @Override // com.elex.chatservice.chatui.listener.MessageListener
    public void onMessageDelete(String str, int i) {
        Subject<String> subject = this.mSubject;
        if (subject != null) {
            subject.onNext(str);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IConversationList getConversationList() {
        IConversation allianceConversation;
        SDKLog.d(TAG, "getConversationList ");
        ArrayList arrayList = new ArrayList();
        arrayList.add(getSystemConversation());
        arrayList.add(getCountryConversation());
        if (hasBattleConversation()) {
            arrayList.add(getBattleConversation());
        }
        if (hasAllianceConversation() && (allianceConversation = getAllianceConversation()) != null) {
            arrayList.add(allianceConversation);
        }
        if (GlobalConversation.hasConversation()) {
            arrayList.add(getGlobalConversation());
        }
        if (LocalConversation.hasConversation()) {
            arrayList.add(getLocalConversation());
        }
        arrayList.addAll(getMessageConversation());
        return new ConversationList(arrayList);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IConversationList getCustomConversationList() {
        IConversation allianceSystemConversation;
        SDKLog.d(TAG, "getCustomConversationList ");
        ArrayList arrayList = new ArrayList(getAllMsgChannels("message").size() + 4);
        arrayList.add(getCountrySystemConversation());
        if (hasAllianceConversation() && (allianceSystemConversation = getAllianceSystemConversation()) != null) {
            arrayList.add(allianceSystemConversation);
        }
        arrayList.add(getGlobalConversation());
        arrayList.add(getLocalConversation());
        arrayList.addAll(getMessageConversation());
        arrayList.addAll(getModConversations());
        return new ConversationList(arrayList);
    }

    private List<IConversation> getMessageConversation() {
        SDKLog.d(TAG, "getMessageConversation ");
        List<ChatChannel> allMsgChannels = getAllMsgChannels("message");
        ArrayList arrayList = new ArrayList(allMsgChannels.size());
        Map<String, Boolean> mapQueryUnreadAtMessageState = ChatDBManager.queryUnreadAtMessageState(allMsgChannels);
        HashSet hashSet = new HashSet(allMsgChannels.size());
        for (ChatChannel chatChannel : allMsgChannels) {
            if (chatChannel != null && chatChannel.hasMessage()) {
                String str = chatChannel.channelID;
                if (!TextUtils.isEmpty(str) && !hashSet.contains(str)) {
                    hashSet.add(str);
                    boolean zHasMoreMessage = hasMoreMessage(chatChannel);
                    boolean z = mapQueryUnreadAtMessageState.containsKey(str) && Boolean.TRUE.equals(mapQueryUnreadAtMessageState.get(str));
                    SDKLog.d(TAG, "channelId: " + str + ", hasMore: " + zHasMoreMessage + ", hasAtMessage:" + z);
                    arrayList.add(new Conversation(chatChannel, zHasMoreMessage, z));
                }
            }
        }
        return arrayList;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IConversationList getBlockConversationList() {
        SDKLog.d(TAG, "getBlockConversationList ");
        List<ChatChannel> allMsgChannels = getAllMsgChannels("message");
        ArrayList arrayList = new ArrayList(allMsgChannels.size());
        for (ChatChannel chatChannel : allMsgChannels) {
            if (BlockHelper.isBlock(chatChannel)) {
                arrayList.add(new Conversation(chatChannel));
            }
        }
        return new ConversationList(arrayList);
    }

    private List<IConversation> getModConversations() {
        SDKLog.d(TAG, "getModConversations ");
        List<ChatChannel> allMsgChannels = getAllMsgChannels(MailManager.CHANNELID_MOD);
        ArrayList arrayList = new ArrayList(allMsgChannels.size());
        for (ChatChannel chatChannel : allMsgChannels) {
            if (chatChannel != null) {
                arrayList.add(new Conversation(chatChannel));
            }
        }
        return arrayList;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IConversationList getModConversationList() {
        return new ConversationList(getModConversations());
    }

    private IConversation getSystemConversation() {
        return new SystemConversation(getCountrySystemConversation(), getAllianceSystemConversation());
    }

    private IConversation getCountrySystemConversation() {
        ChatChannel chatChannel = getChatChannel(BaseConversation.ID_SYSTEM_COUNTRY, 0);
        return new CountrySystemConversation(chatChannel, hasMoreMessage(chatChannel));
    }

    private IConversation getAllianceSystemConversation() {
        ChatChannel chatChannel = getChatChannel(BaseConversation.ID_SYSTEM_ALLIANCE, 0);
        if (chatChannel == null) {
            return null;
        }
        return new AllianceSystemConversation(chatChannel, hasMoreMessage(chatChannel));
    }

    private IConversation getBattleConversation() {
        ChatChannel battleFieldChannel = ChannelManager.getInstance().getBattleFieldChannel();
        return new BattleConversion(battleFieldChannel, hasMoreMessage(battleFieldChannel), ChatDBManager.hasUnreadAtMessage(battleFieldChannel));
    }

    private IConversation getCountryConversation() {
        ChatChannel chatChannel = ChannelManager.getInstance().countryChannel;
        return new CountryConversion(chatChannel, hasMoreMessage(chatChannel), ChatDBManager.hasUnreadAtMessage(chatChannel));
    }

    private IConversation getAllianceConversation() {
        ChatChannel chatChannel = ChannelManager.getInstance().allianceChannel;
        if (chatChannel != null) {
            return new AllianceConversation(chatChannel, hasMoreMessage(chatChannel), ChatDBManager.hasUnreadAtMessage(chatChannel));
        }
        return null;
    }

    private IConversation getGlobalConversation() {
        return new GlobalConversation(ChannelManager.getInstance().getChannel(12, GlobalConversation.getConversationId()));
    }

    private IConversation getLocalConversation() {
        return new LocalConversation(ChannelManager.getInstance().getChannel(13, LocalConversation.getConversationId()));
    }

    /* JADX INFO: Access modifiers changed from: private */
    public IConversation getConversation(String str, int i) {
        IConversation iConversationWrap;
        if (BaseConversation.ID_SYSTEM.equals(str)) {
            iConversationWrap = getSystemConversation();
        } else if (BaseConversation.ID_GLOBAL.equals(str)) {
            iConversationWrap = getGlobalConversation();
        } else if (BaseConversation.ID_LOCAL.equals(str)) {
            iConversationWrap = getLocalConversation();
        } else if (BaseConversation.ID_SYSTEM_COUNTRY.equals(str)) {
            iConversationWrap = getCountrySystemConversation();
        } else if (BaseConversation.ID_SYSTEM_ALLIANCE.equals(str)) {
            iConversationWrap = getAllianceSystemConversation();
        } else {
            ChatChannel chatChannel = getChatChannel(str, i);
            boolean zHasMoreMessage = hasMoreMessage(chatChannel);
            SDKLog.d(TAG, "channelId: " + str + ", hasMore: " + zHasMoreMessage);
            iConversationWrap = BaseConversation.wrap(chatChannel, zHasMoreMessage, false);
        }
        StringBuilder sb = new StringBuilder("getConversation:channelId: ");
        sb.append(str);
        sb.append("conversation:");
        sb.append(iConversationWrap);
        sb.append("\n");
        sb.append(iConversationWrap != null ? iConversationWrap.getMessages().size() : 0);
        SDKLog.d(TAG, sb.toString());
        return iConversationWrap;
    }

    private ChatChannel getChatChannel(String str, int i) {
        ChatChannel allianceSysChannel;
        if (i != 0) {
            if (i == 1) {
                allianceSysChannel = ChannelManager.getInstance().getCountryChannel();
            } else if (i == 2) {
                allianceSysChannel = ChannelManager.getInstance().getAllianceChannel();
            } else {
                switch (i) {
                    case 1000:
                        allianceSysChannel = ChannelManager.getInstance().getSaCampChannel();
                        break;
                    case 1001:
                        allianceSysChannel = ChannelManager.getInstance().getSectForceChannel();
                        break;
                    case 1002:
                        allianceSysChannel = ChannelManager.getInstance().getBattleChannel();
                        break;
                    case 1003:
                        allianceSysChannel = ChannelManager.getInstance().getBattleCampChannel();
                        break;
                    default:
                        allianceSysChannel = ChannelManager.getInstance().getChannel(ConversationType.toChannelType(i), str);
                        break;
                }
            }
        } else if (BaseConversation.ID_SYSTEM_COUNTRY.equals(str)) {
            allianceSysChannel = ChannelManager.getInstance().getCountrySysChannel();
        } else {
            allianceSysChannel = BaseConversation.ID_SYSTEM_ALLIANCE.equals(str) ? ChannelManager.getInstance().getAllianceSysChannel() : null;
        }
        if (allianceSysChannel != null && !allianceSysChannel.hasInitLoaded()) {
            SDKLog.d(TAG, "channelId: " + str + ", loadMoreMsg");
            allianceSysChannel.loadMoreMsg();
        }
        return allianceSysChannel;
    }

    private void enterConversationImpl(String str, int i) {
        SDKLog.d(TAG, "channelId: " + str + ", type: " + i);
        if (i == 6) {
            WebSocketManager.getInstance().getRandomChatRoomId("");
        } else if (i == 5) {
            WebSocketManager.getInstance().getRandomChatRoomId(ConfigManager.getInstance().gameLang);
        }
    }

    private List<ChatChannel> getAllMsgChannels(String str) {
        List<ChatChannel> allMsgChannelById = ChannelManager.getInstance().getAllMsgChannelById(str);
        if (allMsgChannelById == null || allMsgChannelById.isEmpty()) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(allMsgChannelById.size());
        for (ChatChannel chatChannel : allMsgChannelById) {
            if (chatChannel != null) {
                if (!chatChannel.hasInitLoaded()) {
                    chatChannel.loadMoreMsg();
                }
                arrayList.add(chatChannel);
            }
        }
        SDKLog.d(TAG, "channelId:" + str + ", size:" + arrayList.size());
        return arrayList;
    }

    private boolean hasMoreMessage(ChatChannel chatChannel) {
        if (chatChannel == null || isLimitMessage(chatChannel)) {
            return false;
        }
        if (!WrapUtils.isSingleChat(chatChannel)) {
            return DBManager.getInstance().getHistoryTimeRange(chatChannel.getChatTable(), chatChannel.getMinCreateTime(), 20) != null;
        }
        List<MsgItem> msgsByTime = DBManager.getInstance().getMsgsByTime(chatChannel.getChatTable(), chatChannel.getMinCreateTime(), 1);
        return (msgsByTime == null || msgsByTime.isEmpty()) ? false : true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean getMoreMessage(String str, int i) {
        if (i == 0) {
            return getMoreSysMessageImpl(str, i);
        }
        if (6 == i || 5 == i) {
            return false;
        }
        return getMoreMessageImpl(str, i);
    }

    private boolean getMoreSysMessageImpl(String str, int i) {
        if (i != 0) {
            return false;
        }
        if (BaseConversation.ID_SYSTEM_COUNTRY.equals(str)) {
            return getMoreMessageImpl(BaseConversation.ID_SYSTEM_COUNTRY, i);
        }
        if (BaseConversation.ID_SYSTEM_ALLIANCE.equals(str)) {
            return getMoreMessageImpl(BaseConversation.ID_SYSTEM_ALLIANCE, i);
        }
        if (BaseConversation.ID_SYSTEM.equals(str)) {
            return getMoreMessageImpl(BaseConversation.ID_SYSTEM_COUNTRY, i) || getMoreMessageImpl(BaseConversation.ID_SYSTEM_ALLIANCE, i);
        }
        return false;
    }

    private boolean getMoreMessageImpl(String str, int i) {
        ChatChannel chatChannel = getChatChannel(str, i);
        if (chatChannel == null || isLimitMessage(chatChannel)) {
            return false;
        }
        SDKLog.d(TAG, "getMoreMessageImpl" + chatChannel.hasMsgItemInDB());
        ChannelManager.getInstance().loadMoreMsgFromDB(chatChannel, -1, -1, chatChannel.getMinCreateTime(), true);
        return true;
    }

    private boolean isLimitMessage(ChatChannel chatChannel) {
        if (chatChannel == null) {
            return false;
        }
        if (chatChannel.channelType == 10) {
            return chatChannel.msgList != null && chatChannel.msgList.size() > com.elex.ecg.chatui.manager.ConfigManager.getCountrySysMaxMessageCount();
        }
        if (chatChannel.channelType == 8) {
            return chatChannel.msgList != null && chatChannel.msgList.size() > com.elex.ecg.chatui.manager.ConfigManager.getAllianceSysMaxMessageCount();
        }
        return false;
    }

    private void notifyConversation(ChatChannel chatChannel) {
        MsgItem lastMessage;
        if (chatChannel != null) {
            String strWrapConversationId = WrapUtils.wrapConversationId(chatChannel);
            if (!TextUtils.isEmpty(strWrapConversationId)) {
                SDKLog.d(TAG, "notifyConversation conversationId:" + strWrapConversationId);
                this.mSubject.onNext(strWrapConversationId);
            }
            if (SwitchManager.isEnable(Constant.CHAT_OTHER_TAB_LAST_MESSAGE) && (lastMessage = LastMessageHelper.getLastMessage(chatChannel)) != null) {
                ChatServiceController.getInstance().postLatestChatMessage(lastMessage);
            }
            if (chatChannel.channelType == 14) {
                ChatFloatManager.getInstance().notifyKnightTeamLatestMessage(chatChannel, LastMessageHelper.getLastMessage(chatChannel));
            }
        }
    }

    private void notifyMessageSend(ChatChannel chatChannel, MsgItem msgItem) {
        if (chatChannel != null) {
            String strWrapConversationId = WrapUtils.wrapConversationId(chatChannel);
            if (!TextUtils.isEmpty(strWrapConversationId)) {
                SDKLog.d(TAG, "conversationId:" + strWrapConversationId);
                this.mSubject.onNext(strWrapConversationId);
            }
            if (msgItem != null && (msgItem.isHornMessage() || CommonMessageHelper.isCommonHorn(msgItem))) {
                notifyScrollText(msgItem);
            }
            if (SwitchManager.isEnable(Constant.CHAT_OTHER_TAB_LAST_MESSAGE) && msgItem != null) {
                ChatServiceController.getInstance().postLatestChatMessage(msgItem);
            }
            if (chatChannel.channelType == 14) {
                ChatFloatManager.getInstance().notifyKnightTeamLatestMessage(chatChannel, msgItem);
            }
        }
    }

    private void notifyScrollText(MsgItem msgItem) {
        if (msgItem != null) {
            SDKLog.d(TAG, "notifyScrollText");
            this.mScrollSubject.onNext(msgItem);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    class ConversationApiImplWrapper {
        public ConversationApiImplWrapper() {
        }

        /* JADX INFO: renamed from: lambda$querySingleConversationList$0$com-elex-ecg-chatui-data-api-impl-ConversationApiImpl$ConversationApiImplWrapper, reason: not valid java name */
        /* synthetic */ void m333x18acb15a(SingleEmitter singleEmitter) throws Exception {
            singleEmitter.onSuccess(ConversationApiImpl.this.getConversationList());
        }

        public Single<IConversationList> querySingleConversationList() {
            return Single.create(new SingleOnSubscribe() { // from class: com.elex.ecg.chatui.data.api.impl.ConversationApiImpl$ConversationApiImplWrapper$$ExternalSyntheticLambda2
                @Override // io.reactivex.SingleOnSubscribe
                public final void subscribe(SingleEmitter singleEmitter) throws Exception {
                    this.f$0.m333x18acb15a(singleEmitter);
                }
            }).subscribeOn(Schedulers.io());
        }

        /* JADX INFO: renamed from: lambda$querySingleBlockConversationList$1$com-elex-ecg-chatui-data-api-impl-ConversationApiImpl$ConversationApiImplWrapper, reason: not valid java name */
        /* synthetic */ void m331x2db08572(SingleEmitter singleEmitter) throws Exception {
            singleEmitter.onSuccess(ConversationApiImpl.this.getBlockConversationList());
        }

        public Single<IConversationList> querySingleBlockConversationList() {
            return Single.create(new SingleOnSubscribe() { // from class: com.elex.ecg.chatui.data.api.impl.ConversationApiImpl$ConversationApiImplWrapper$$ExternalSyntheticLambda1
                @Override // io.reactivex.SingleOnSubscribe
                public final void subscribe(SingleEmitter singleEmitter) throws Exception {
                    this.f$0.m331x2db08572(singleEmitter);
                }
            }).subscribeOn(Schedulers.io());
        }

        /* JADX INFO: renamed from: lambda$querySingleModConversationList$2$com-elex-ecg-chatui-data-api-impl-ConversationApiImpl$ConversationApiImplWrapper, reason: not valid java name */
        /* synthetic */ void m335xaa46d9bc(SingleEmitter singleEmitter) throws Exception {
            singleEmitter.onSuccess(ConversationApiImpl.this.getModConversationList());
        }

        public Single<IConversationList> querySingleModConversationList() {
            return Single.create(new SingleOnSubscribe() { // from class: com.elex.ecg.chatui.data.api.impl.ConversationApiImpl$ConversationApiImplWrapper$$ExternalSyntheticLambda5
                @Override // io.reactivex.SingleOnSubscribe
                public final void subscribe(SingleEmitter singleEmitter) throws Exception {
                    this.f$0.m335xaa46d9bc(singleEmitter);
                }
            }).subscribeOn(Schedulers.io());
        }

        /* JADX INFO: renamed from: lambda$querySingleCustomConversationList$3$com-elex-ecg-chatui-data-api-impl-ConversationApiImpl$ConversationApiImplWrapper, reason: not valid java name */
        /* synthetic */ void m334x170c20c6(SingleEmitter singleEmitter) throws Exception {
            singleEmitter.onSuccess(ConversationApiImpl.this.getCustomConversationList());
        }

        public Single<IConversationList> querySingleCustomConversationList() {
            return Single.create(new SingleOnSubscribe() { // from class: com.elex.ecg.chatui.data.api.impl.ConversationApiImpl$ConversationApiImplWrapper$$ExternalSyntheticLambda0
                @Override // io.reactivex.SingleOnSubscribe
                public final void subscribe(SingleEmitter singleEmitter) throws Exception {
                    this.f$0.m334x170c20c6(singleEmitter);
                }
            }).subscribeOn(Schedulers.io());
        }

        /* JADX INFO: renamed from: lambda$querySingleConversation$4$com-elex-ecg-chatui-data-api-impl-ConversationApiImpl$ConversationApiImplWrapper, reason: not valid java name */
        /* synthetic */ void m332xeded2854(String str, int i, SingleEmitter singleEmitter) throws Exception {
            singleEmitter.onSuccess(ConversationApiImpl.this.getConversation(str, i));
        }

        public Single<IConversation> querySingleConversation(final String str, final int i) {
            return Single.create(new SingleOnSubscribe() { // from class: com.elex.ecg.chatui.data.api.impl.ConversationApiImpl$ConversationApiImplWrapper$$ExternalSyntheticLambda3
                @Override // io.reactivex.SingleOnSubscribe
                public final void subscribe(SingleEmitter singleEmitter) throws Exception {
                    this.f$0.m332xeded2854(str, i, singleEmitter);
                }
            }).subscribeOn(Schedulers.io());
        }

        /* JADX INFO: renamed from: lambda$querySingleMoreMessage$5$com-elex-ecg-chatui-data-api-impl-ConversationApiImpl$ConversationApiImplWrapper, reason: not valid java name */
        /* synthetic */ void m336xe9634eaa(String str, int i, SingleEmitter singleEmitter) throws Exception {
            singleEmitter.onSuccess(Boolean.valueOf(ConversationApiImpl.this.getMoreMessage(str, i)));
        }

        public Single<Boolean> querySingleMoreMessage(final String str, final int i) {
            return Single.create(new SingleOnSubscribe() { // from class: com.elex.ecg.chatui.data.api.impl.ConversationApiImpl$ConversationApiImplWrapper$$ExternalSyntheticLambda4
                @Override // io.reactivex.SingleOnSubscribe
                public final void subscribe(SingleEmitter singleEmitter) throws Exception {
                    this.f$0.m336xe9634eaa(str, i, singleEmitter);
                }
            }).subscribeOn(Schedulers.io());
        }
    }
}
