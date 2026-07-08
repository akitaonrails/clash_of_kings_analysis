package com.elex.ecg.chatui.data.api;

import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IConversationList;
import io.reactivex.Single;
import io.reactivex.subjects.Subject;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public interface ConversationApi extends BaseApi {
    void enterConversation(String str, int i);

    void exitConversation(String str, int i);

    Subject getChatSubject();

    Subject getScrollSubject();

    boolean hasAllianceConversation();

    boolean hasBattleConversation();

    boolean hasWorldChpTeamConversation();

    Single<List<PresetStatement>> queryPresetStatementList();

    Single<IConversationList> querySingleBlockConversationList();

    Single<IConversation> querySingleConversation(String str, int i);

    Single<IConversationList> querySingleConversationList();

    Single<IConversationList> querySingleCustomConversationList();

    Single<IConversationList> querySingleModConversationList();

    Single<Boolean> querySingleMoreMessage(String str, int i);
}
