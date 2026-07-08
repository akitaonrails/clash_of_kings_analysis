package com.elex.chatservice.emoj.impl;

import android.text.TextUtils;
import com.elex.chatservice.emoj.EmojiProvider;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.emoj.model.EmojiGroup;
import com.elex.chatservice.emoj.model.impl.GameEmoji;
import com.elex.chatservice.emoj.model.impl.GameEmojiGroup;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.view.emoj.DefaultEmojDatas;
import com.elex.chatservice.view.emoj.EmojGroupEntity;
import com.elex.chatservice.view.emoj.EmojIcon;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class GameEmojiProvider implements EmojiProvider {
    @Override // com.elex.chatservice.emoj.EmojiProvider
    public List<EmojiGroup> getEmojis() {
        GameEmojiGroup gameEmojiGroupWrap;
        GameEmojiGroup gameEmojiGroupWrap2;
        ArrayList arrayList = new ArrayList();
        EmojGroupEntity data = DefaultEmojDatas.getData();
        if (data != null && (gameEmojiGroupWrap2 = wrap(data)) != null && !gameEmojiGroupWrap2.getEmojis().isEmpty()) {
            arrayList.add(gameEmojiGroupWrap2);
        }
        List<EmojGroupEntity> subableEmojList = EmojSubscribeManager.getInstance().getSubableEmojList();
        if (subableEmojList != null && !subableEmojList.isEmpty()) {
            for (EmojGroupEntity emojGroupEntity : subableEmojList) {
                if (emojGroupEntity != null && (gameEmojiGroupWrap = wrap(emojGroupEntity)) != null && !gameEmojiGroupWrap.getEmojis().isEmpty() && gameEmojiGroupWrap.isSubed()) {
                    arrayList.add(gameEmojiGroupWrap);
                }
            }
        }
        return arrayList;
    }

    public List<EmojiGroup> getUnsubedEmojis() {
        GameEmojiGroup gameEmojiGroupWrap;
        ArrayList arrayList = new ArrayList();
        List<EmojGroupEntity> aviliableUnsubedEmojList = EmojSubscribeManager.getInstance().getAviliableUnsubedEmojList();
        if (aviliableUnsubedEmojList != null && !aviliableUnsubedEmojList.isEmpty()) {
            for (EmojGroupEntity emojGroupEntity : aviliableUnsubedEmojList) {
                if (emojGroupEntity != null && (gameEmojiGroupWrap = wrap(emojGroupEntity)) != null && !gameEmojiGroupWrap.getEmojis().isEmpty()) {
                    arrayList.add(gameEmojiGroupWrap);
                }
            }
        }
        return arrayList;
    }

    private static GameEmojiGroup wrap(EmojGroupEntity emojGroupEntity) {
        if (emojGroupEntity == null) {
            return null;
        }
        GameEmojiGroup gameEmojiGroup = new GameEmojiGroup();
        gameEmojiGroup.setId(emojGroupEntity.getGroupId());
        gameEmojiGroup.setName(emojGroupEntity.getName());
        gameEmojiGroup.setUnicode(emojGroupEntity.getDescription());
        gameEmojiGroup.setPrice(emojGroupEntity.getPrice());
        gameEmojiGroup.setResId(emojGroupEntity.getIcon());
        if (emojGroupEntity.getType() == EmojIcon.Type.BIG_EMOJ) {
            gameEmojiGroup.setType(Emoji.Type.GAME_BIG);
        } else {
            gameEmojiGroup.setType(Emoji.Type.GAME);
        }
        if (emojGroupEntity.getDetails() != null) {
            Iterator<EmojIcon> it = emojGroupEntity.getDetails().iterator();
            while (it.hasNext()) {
                GameEmoji gameEmojiWrap = wrap(it.next());
                if (gameEmojiWrap != null) {
                    gameEmojiGroup.addEmojis(gameEmojiWrap);
                }
            }
        }
        return gameEmojiGroup;
    }

    public static GameEmoji wrap(EmojIcon emojIcon) {
        if (emojIcon == null) {
            return null;
        }
        GameEmoji gameEmoji = new GameEmoji();
        gameEmoji.setGroupId(emojIcon.getGroupId());
        gameEmoji.setId(emojIcon.getId());
        gameEmoji.setName(emojIcon.getName());
        gameEmoji.setResId(emojIcon.getIcon());
        gameEmoji.setDt(emojIcon.getDt());
        if (!TextUtils.isEmpty(emojIcon.getIconPath())) {
            gameEmoji.setUrl(emojIcon.getIconPath());
        } else {
            gameEmoji.setUrl(emojIcon.getIconCNDPath());
        }
        if (emojIcon.getType() == EmojIcon.Type.BIG_EMOJ) {
            gameEmoji.setType(Emoji.Type.GAME_BIG);
        } else {
            gameEmoji.setType(Emoji.Type.GAME);
        }
        return gameEmoji;
    }
}
