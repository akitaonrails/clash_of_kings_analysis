package com.elex.ecg.chatui.manager;

import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.data.api.ConversationApi;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IConversationList;
import com.elex.ecg.chatui.viewmodel.IConversationListView;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem;
import com.elex.ecg.chatui.viewmodel.impl.conversation.ConversationListItem;
import io.reactivex.Single;
import io.reactivex.functions.Function;
import io.reactivex.subjects.Subject;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ConversationManager {
    private ConversationApi mApi;

    public void sendMessage() {
    }

    private static class Instance {
        public static final ConversationManager instance = new ConversationManager();

        private Instance() {
        }
    }

    public static ConversationManager getInstance() {
        return Instance.instance;
    }

    private ConversationManager() {
    }

    public void setApi(ConversationApi conversationApi) {
        this.mApi = conversationApi;
    }

    public Subject getChatSubject() {
        checkApi();
        return this.mApi.getChatSubject();
    }

    public Subject getScrollSubject() {
        checkApi();
        return this.mApi.getScrollSubject();
    }

    public void enterConversation(String str, int i) {
        checkApi();
        this.mApi.enterConversation(str, i);
    }

    public boolean hasBattleConversation() {
        checkApi();
        return this.mApi.hasBattleConversation();
    }

    public boolean hasWorldChpTeamConversation() {
        checkApi();
        return this.mApi.hasWorldChpTeamConversation();
    }

    public boolean hasAllianceConversation() {
        checkApi();
        return this.mApi.hasAllianceConversation();
    }

    public Single<IConversationListView> querySingleConversationList() {
        checkApi();
        return this.mApi.querySingleConversationList().map(new Function<IConversationList, IConversationListView>() { // from class: com.elex.ecg.chatui.manager.ConversationManager.1
            @Override // io.reactivex.functions.Function
            public IConversationListView apply(IConversationList iConversationList) {
                return ConversationListItem.wrap(iConversationList);
            }
        });
    }

    public Single<IConversationListView> querySingleBlockConversationList() {
        checkApi();
        return this.mApi.querySingleBlockConversationList().map(new Function<IConversationList, IConversationListView>() { // from class: com.elex.ecg.chatui.manager.ConversationManager.2
            @Override // io.reactivex.functions.Function
            public IConversationListView apply(IConversationList iConversationList) {
                return ConversationListItem.wrapBlock(iConversationList);
            }
        });
    }

    public Single<IConversationListView> querySingleModConversationList() {
        checkApi();
        return this.mApi.querySingleModConversationList().map(new Function<IConversationList, IConversationListView>() { // from class: com.elex.ecg.chatui.manager.ConversationManager.3
            @Override // io.reactivex.functions.Function
            public IConversationListView apply(IConversationList iConversationList) {
                return ConversationListItem.wrapMod(iConversationList);
            }
        });
    }

    public Single<IConversationListView> querySingleCustomConversationList() {
        checkApi();
        return this.mApi.querySingleCustomConversationList().map(new Function<IConversationList, IConversationListView>() { // from class: com.elex.ecg.chatui.manager.ConversationManager.4
            @Override // io.reactivex.functions.Function
            public IConversationListView apply(IConversationList iConversationList) {
                return ConversationListItem.wrapCustom(iConversationList);
            }
        });
    }

    public Single<IConversationView> querySingleConversation(String str, int i) {
        checkApi();
        return this.mApi.querySingleConversation(str, i).map(new Function<IConversation, IConversationView>() { // from class: com.elex.ecg.chatui.manager.ConversationManager.5
            @Override // io.reactivex.functions.Function
            public IConversationView apply(IConversation iConversation) {
                return BaseConversationItem.wrap(iConversation);
            }
        });
    }

    public Single<Boolean> querySingleMoreMessage(String str, int i) {
        checkApi();
        return this.mApi.querySingleMoreMessage(str, i);
    }

    public Single<List<PresetStatement>> queryPresetStatementList() {
        checkApi();
        return this.mApi.queryPresetStatementList();
    }

    private void checkApi() {
        if (this.mApi == null) {
            ConversationApi conversationApi = (ConversationApi) ChatManager.getApi("ConversationApi");
            this.mApi = conversationApi;
            if (conversationApi == null) {
                throw new IllegalArgumentException("Api not init");
            }
        }
    }
}
