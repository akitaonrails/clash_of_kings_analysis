package com.elex.ecg.chatui.viewmodel.impl.conversation;

import android.text.Spannable;
import android.text.SpannableString;
import android.text.TextUtils;
import com.elex.chatservice.chatui.ChatUIManager;
import com.elex.chatservice.config.CustomItemManager;
import com.elex.ecg.chatui.data.model.IConversation;
import com.elex.ecg.chatui.data.model.IConversationList;
import com.elex.ecg.chatui.data.model.impl.conversation.BaseConversation;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.skin.R;
import com.elex.ecg.chatui.viewmodel.IConversationListView;
import com.elex.ecg.chatui.viewmodel.IConversationView;
import com.elex.ecg.chatui.widget.AvatarView;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class CustomListItem implements IConversationListView {
    protected IConversationList conversationList;

    public CustomListItem(IConversationList iConversationList) {
        this.conversationList = iConversationList;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationListView
    public boolean hasUnread() {
        return getUnreadCount() > 0;
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationListView
    public int getUnreadCount() {
        return this.conversationList.getUnreadCount();
    }

    @Override // com.elex.ecg.chatui.viewmodel.IConversationListView
    public List<IConversationView> getConversions() {
        if (this.conversationList.getConversions() == null) {
            return new ArrayList();
        }
        return convert2Conversation(sortConversation(this.conversationList));
    }

    private List<IConversationView> convert2Conversation(Map<String, List<IConversation>> map) {
        ArrayList arrayList = new ArrayList();
        if (map != null && !map.isEmpty()) {
            List<List<String>> customSort = CustomItemManager.getInstance().getCustomSort();
            int i = 0;
            while (i < customSort.size()) {
                List<String> list = customSort.get(i);
                boolean z = i == customSort.size() - 1;
                int i2 = 0;
                while (i2 < list.size()) {
                    convert2ConversationView(arrayList, list.get(i2), i2 == list.size() - 1 && !z, map);
                    i2++;
                }
                i++;
            }
        }
        return arrayList;
    }

    private Map<String, List<IConversation>> sortConversation(IConversationList iConversationList) {
        HashMap map = new HashMap();
        if (iConversationList == null) {
            return map;
        }
        for (IConversation iConversation : iConversationList.getConversions()) {
            String strConvert2ItemKey = convert2ItemKey(iConversation);
            if (!TextUtils.isEmpty(strConvert2ItemKey)) {
                List arrayList = (List) map.get(strConvert2ItemKey);
                if (arrayList == null) {
                    arrayList = new ArrayList();
                }
                arrayList.add(iConversation);
                map.put(strConvert2ItemKey, arrayList);
            }
        }
        if (map.containsKey(CustomItemManager.KEY_CHANNEL_LIST)) {
            BaseConversation.sort((List) map.get(CustomItemManager.KEY_CHANNEL_LIST));
        }
        return map;
    }

    private void convert2ConversationView(List<IConversationView> list, String str, boolean z, Map<String, List<IConversation>> map) {
        if (map == null || map.isEmpty()) {
            return;
        }
        if (CustomItemManager.KEY_FRIEND.equals(str)) {
            list.add(new FriendItem(null, z));
            return;
        }
        if (CustomItemManager.KEY_BLOCK.equals(str)) {
            list.add(new ShieldItem(null, z));
            return;
        }
        if (CustomItemManager.KEY_TIMELINE.equals(str)) {
            if (ChatUIManager.enableTimelineChatUI()) {
                list.add(new TimeLineItem(null, z));
                return;
            }
            return;
        }
        if (CustomItemManager.KEY_STRANGER.equals(str)) {
            List<IConversation> list2 = map.get(str);
            if (list2 == null || list2.isEmpty()) {
                return;
            }
            list.add(new BlockConversationItem(list2, z));
            return;
        }
        if (CustomItemManager.KEY_COUNTRY_SYS.equals(str) || CustomItemManager.KEY_ALLIANCE_SYS.equals(str) || CustomItemManager.KEY_GLOBAL_CHAT.equals(str) || CustomItemManager.KEY_LOCAL_CHAT.equals(str)) {
            List<IConversation> list3 = map.get(str);
            if (list3 == null || list3.isEmpty()) {
                return;
            }
            list.add(BaseConversationItem.wrap(list3.get(0), z));
            return;
        }
        if (CustomItemManager.KEY_CHANNEL_LIST.equals(str)) {
            List<IConversation> list4 = map.get(str);
            if (list4 == null || list4.isEmpty()) {
                return;
            }
            for (int i = 0; i < list4.size(); i++) {
                list.add(BaseConversationItem.wrap(list4.get(i), z));
            }
            return;
        }
        if (CustomItemManager.KEY_MOD.equals(str)) {
            list.add(new ModConversationItem(map.get(str), z));
        }
    }

    private String convert2ItemKey(IConversation iConversation) {
        if (iConversation == null) {
            return null;
        }
        int type = iConversation.getType();
        String id = iConversation.getId();
        if (type < 0 || TextUtils.isEmpty(id)) {
            return null;
        }
        if (type == 0) {
            return BaseConversation.ID_SYSTEM_COUNTRY.equals(id) ? CustomItemManager.KEY_COUNTRY_SYS : CustomItemManager.KEY_ALLIANCE_SYS;
        }
        if (type != 3) {
            if (type != 4) {
                if (type == 5) {
                    return CustomItemManager.KEY_LOCAL_CHAT;
                }
                if (type == 6) {
                    return CustomItemManager.KEY_GLOBAL_CHAT;
                }
                if (type != 7) {
                    return null;
                }
            }
            return CustomItemManager.KEY_CHANNEL_LIST;
        }
        if (iConversation.isMod()) {
            return CustomItemManager.KEY_MOD;
        }
        if (!iConversation.isBlock()) {
            return CustomItemManager.KEY_CHANNEL_LIST;
        }
        return CustomItemManager.KEY_STRANGER;
    }

    public class FriendItem extends BaseConversationItem {
        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
        public String getTime() {
            return null;
        }

        public FriendItem(IConversation iConversation) {
            super(iConversation);
        }

        public FriendItem(IConversation iConversation, boolean z) {
            super(iConversation, z);
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
        public Spannable getTitle() {
            return new SpannableString(LanguageManager.getLangKey(LanguageKey.KEY_FRIEND));
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_tab_address_book);
            }
        }
    }

    public class ShieldItem extends BaseConversationItem {
        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
        public String getTime() {
            return null;
        }

        public ShieldItem(IConversation iConversation) {
            super(iConversation);
        }

        public ShieldItem(IConversation iConversation, boolean z) {
            super(iConversation, z);
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
        public Spannable getTitle() {
            return new SpannableString(LanguageManager.getLangKey(LanguageKey.KEY_SHIELD_LIST));
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_shield_list);
            }
        }
    }

    public class TimeLineItem extends BaseConversationItem {
        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
        public String getTime() {
            return null;
        }

        public TimeLineItem(IConversation iConversation) {
            super(iConversation);
        }

        public TimeLineItem(IConversation iConversation, boolean z) {
            super(iConversation, z);
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IConversationView
        public Spannable getTitle() {
            return new SpannableString(LanguageManager.getLangKey(LanguageKey.KEY_TIMELINE));
        }

        @Override // com.elex.ecg.chatui.viewmodel.impl.conversation.BaseConversationItem, com.elex.ecg.chatui.viewmodel.IAvatarView
        public void setAvatar(AvatarView avatarView) {
            if (avatarView != null) {
                avatarView.setIconResource(R.drawable.ecgnc_icon_tab_forum);
            }
        }
    }
}
