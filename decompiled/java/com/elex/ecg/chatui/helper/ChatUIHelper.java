package com.elex.ecg.chatui.helper;

import android.text.TextUtils;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.InputAtContent;
import com.elex.chatservice.util.RoomUtils;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.manager.FriendManager;
import com.elex.ecg.chatui.widget.InputAtTextView;
import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class ChatUIHelper {
    public static boolean isCurrentUser(String str) {
        ArrayList<String> uidArr;
        if (!TextUtils.isEmpty(str) && (uidArr = RoomUtils.getUidArr(str)) != null && !uidArr.isEmpty()) {
            for (String str2 : uidArr) {
                if (!TextUtils.isEmpty(str2) && FriendManager.getInstance().isCurrentFriend(str2)) {
                    return true;
                }
            }
        }
        return false;
    }

    public static List<InputAtContent> getAtList(InputAtTextView.EntryList entryList) {
        ArrayList arrayList = new ArrayList();
        if (entryList != null && !entryList.isEmpty()) {
            for (InputAtTextView.Entry entry : entryList.getEntries()) {
                if (entry != null && entry.getFriend() != null) {
                    IFriend friend = entry.getFriend();
                    InputAtContent inputAtContent = new InputAtContent();
                    inputAtContent.setUid(friend.getFriendId());
                    inputAtContent.setAtNameText(entry.getName());
                    if (friend.isNpc()) {
                        inputAtContent.setLang(ConfigManager.getInstance().gameLang);
                    }
                    inputAtContent.setStartPos(entry.getStart() + 1);
                    arrayList.add(inputAtContent);
                }
            }
        }
        return arrayList;
    }

    public static List<InputAtTextView.Entry> getAtList(List<InputAtContent> list) {
        if (list == null || list.isEmpty()) {
            return null;
        }
        ArrayList arrayList = new ArrayList(list.size());
        for (InputAtContent inputAtContent : list) {
            arrayList.add(new InputAtTextView.Entry(FriendManager.getInstance().getFriend(inputAtContent.getUid()), inputAtContent.getAtNameText(), inputAtContent.getStartPos() - 1));
        }
        return arrayList;
    }
}
