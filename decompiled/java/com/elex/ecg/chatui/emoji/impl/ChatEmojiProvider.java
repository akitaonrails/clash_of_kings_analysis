package com.elex.ecg.chatui.emoji.impl;

import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.emoj.EmojiProvider;
import com.elex.chatservice.emoj.model.EmojiGroup;
import com.elex.chatservice.util.JsonUtils;
import com.elex.ecg.chatui.emoji.model.impl.ChatEmoji;
import com.elex.ecg.chatui.emoji.model.impl.ChatEmojiGroup;
import com.google.gson.reflect.TypeToken;
import java.util.ArrayList;
import java.util.List;
import net.sf.json.xml.JSONTypes;
import skin.support.content.res.SkinCompatResources;

/* JADX INFO: loaded from: classes3.dex */
public class ChatEmojiProvider implements EmojiProvider {
    private static final String TAG = "ChatEmojiProvider";

    @Override // com.elex.chatservice.emoj.EmojiProvider
    public List<EmojiGroup> getEmojis() {
        Context context;
        int id;
        ArrayList arrayList = new ArrayList();
        try {
            context = UIManager.getContext();
            id = UIManager.getId(context, JSONTypes.STRING, "ecg_chatui_emoji");
        } catch (Exception e) {
            SDKLog.d(TAG, "getEmojis err:", e);
        }
        if (id == 0) {
            throw new IllegalArgumentException("Emoji xml not found!");
        }
        String string = SkinCompatResources.getString(context, id);
        if (TextUtils.isEmpty(string)) {
            throw new IllegalArgumentException("Emoji json is null!");
        }
        ArrayList<ChatEmojiGroup> arrayList2 = (ArrayList) JsonUtils.fromJson(string, new TypeToken<ArrayList<ChatEmojiGroup>>() { // from class: com.elex.ecg.chatui.emoji.impl.ChatEmojiProvider.1
        }.getType());
        if (arrayList2 == null || arrayList2.isEmpty()) {
            throw new IllegalArgumentException("Emoji json not found emoji!");
        }
        for (ChatEmojiGroup chatEmojiGroup : arrayList2) {
            for (ChatEmoji chatEmoji : chatEmojiGroup.getEmojis()) {
                chatEmoji.setGroupId(chatEmojiGroup.getId());
                chatEmoji.setId(chatEmoji.getId());
                chatEmoji.setUrl(chatEmoji.getUrl());
            }
            chatEmojiGroup.setId(chatEmojiGroup.getId());
            chatEmojiGroup.setUrl(chatEmojiGroup.getUrl());
            arrayList.add(chatEmojiGroup);
        }
        return arrayList;
    }
}
