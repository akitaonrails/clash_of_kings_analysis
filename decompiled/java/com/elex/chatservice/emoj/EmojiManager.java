package com.elex.chatservice.emoj;

import android.content.Context;
import android.content.SharedPreferences;
import android.text.Spannable;
import android.text.TextUtils;
import android.widget.EditText;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.UIManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.emoj.impl.ChatEmojiReplacerImpl;
import com.elex.chatservice.emoj.impl.GameEmojiProvider;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.emoj.model.EmojiGroup;
import com.elex.chatservice.emoj.model.EmojiRange;
import com.elex.chatservice.emoj.model.RecentEmoji;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.EmojSubscribeManager;
import com.elex.chatservice.model.UserManager;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Marker;
import sfs2x.client.entities.variables.SFSBuddyVariable;

/* JADX INFO: loaded from: classes3.dex */
public class EmojiManager {
    private static final String EMOJI_FILE = "emoji_file";
    private static final String EMOJI_SHOW_TIME = "emoji_show_time_";
    private static final String EMOJI_VERSION = "emoji_version_";
    private static final String TAG = "EmojiManager";
    private static volatile EmojiManager instance;
    private int currenShowTimes;
    private int currentVersion;
    private Pattern emojiPattern;
    private int emojiShowTimes;
    private int emojiVersion;
    private static final EmojiReplacer DEFAULT_REPLACER = new ChatEmojiReplacerImpl();
    private static final Pattern SPACE_REMOVAL = Pattern.compile("[\\s]");
    private List<EmojiGroup> emojis = new ArrayList();
    private List<EmojiGroup> unSubedEmojis = new ArrayList();
    private Map<String, Emoji> emojiMap = new LinkedHashMap();
    private List<EmojiProvider> providers = new ArrayList();
    private EmojiReplacer emojiReplacer = new ChatEmojiReplacerImpl();
    private RecentEmoji recentEmoji = null;

    public RecentEmoji getRecentEmoji() {
        return null;
    }

    public boolean isSupportRecentEmoji() {
        return false;
    }

    public static EmojiManager getInstance() {
        if (instance == null) {
            synchronized (EmojiManager.class) {
                if (instance == null) {
                    instance = new EmojiManager();
                }
            }
        }
        return instance;
    }

    private EmojiManager() {
        SwitchManager.addSingleListener(new SwitchManager.Listener() { // from class: com.elex.chatservice.emoj.EmojiManager.1
            @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
            public void onBefore() {
            }

            @Override // com.elex.chatservice.gswitch.SwitchManager.Listener
            public void onAfter() {
                EmojiManager.this.initEmojiProvider();
                EmojiManager.this.install();
            }
        });
    }

    public static void reset() {
        if (instance != null) {
            instance.release();
        }
        instance = null;
    }

    public void setConfig(int i, int i2) {
        this.emojiVersion = i;
        this.emojiShowTimes = i2 + 1;
        initEmojiVersion(i, i2);
    }

    public boolean isShowEmojiTip() {
        return this.currentVersion <= this.emojiVersion && this.currenShowTimes < this.emojiShowTimes;
    }

    public void onEmojiClick() {
        if (isShowEmojiTip()) {
            int i = this.currenShowTimes + 1;
            this.currenShowTimes = i;
            saveEmojiVersion(this.currentVersion, i);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public synchronized void install() {
        this.emojis.clear();
        this.unSubedEmojis.clear();
        StringBuilder sb = new StringBuilder();
        if (SwitchManager.isEnable(Constant.CHAT_EMOJI_SUBSCRIBE_OPT)) {
            boolean z = true;
            for (String str : EmojSubscribeManager.getInstance().getEmojSortList()) {
                for (EmojiProvider emojiProvider : this.providers) {
                    for (EmojiGroup emojiGroup : emojiProvider.getEmojis()) {
                        if (emojiGroup.getId() != null && emojiGroup.getId().equals(str)) {
                            this.emojis.add(emojiGroup);
                            if (emojiGroup.getType() == Emoji.Type.CHAT) {
                                for (Object obj : emojiGroup.getEmojis()) {
                                    if (obj instanceof Emoji) {
                                        Emoji emoji = (Emoji) obj;
                                        sb.append(formatRegExp(emoji.getUnicode()));
                                        sb.append(AESEncryptionHelper.SEPARATOR);
                                        this.emojiMap.put(emoji.getUnicode(), emoji);
                                    }
                                }
                            }
                        }
                    }
                    if (z && (emojiProvider instanceof GameEmojiProvider)) {
                        Iterator<EmojiGroup> it = ((GameEmojiProvider) emojiProvider).getUnsubedEmojis().iterator();
                        while (it.hasNext()) {
                            this.unSubedEmojis.add(it.next());
                        }
                    }
                }
                z = false;
            }
        } else {
            for (EmojiProvider emojiProvider2 : this.providers) {
                for (EmojiGroup emojiGroup2 : emojiProvider2.getEmojis()) {
                    this.emojis.add(emojiGroup2);
                    if (emojiGroup2.getType() == Emoji.Type.CHAT) {
                        for (Object obj2 : emojiGroup2.getEmojis()) {
                            if (obj2 instanceof Emoji) {
                                Emoji emoji2 = (Emoji) obj2;
                                sb.append(formatRegExp(emoji2.getUnicode()));
                                sb.append(AESEncryptionHelper.SEPARATOR);
                                this.emojiMap.put(emoji2.getUnicode(), emoji2);
                            }
                        }
                    }
                }
                if (emojiProvider2 instanceof GameEmojiProvider) {
                    Iterator<EmojiGroup> it2 = ((GameEmojiProvider) emojiProvider2).getUnsubedEmojis().iterator();
                    while (it2.hasNext()) {
                        this.unSubedEmojis.add(it2.next());
                    }
                }
            }
        }
        if (sb.length() > 0) {
            String string = sb.deleteCharAt(sb.length() - 1).toString();
            this.emojiPattern = Pattern.compile(string);
            SDKLog.d(TAG, "emoji patter regex: " + string);
        } else {
            SDKLog.d(TAG, "emoji patter regex is null.");
        }
    }

    public synchronized void reinstall() {
        release();
        install();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void initEmojiProvider() {
        try {
            if (isSupport()) {
                this.providers.add((EmojiProvider) Class.forName("com.elex.ecg.chatui.emoji.impl.ChatEmojiProvider").newInstance());
            }
        } catch (Exception e) {
            SDKLog.d(TAG, "initEmojiProvider err:", e);
        }
        this.providers.add(new GameEmojiProvider());
    }

    public List<EmojiGroup> getEmojis() {
        return this.emojis;
    }

    public List<EmojiGroup> getUnSubedEmojis() {
        return this.unSubedEmojis;
    }

    public boolean isSupport() {
        return SwitchManager.isEnable(Constant.CHAT_TEXT_EMOJI);
    }

    public boolean isSubscribeEnable() {
        return ChatServiceController.expressionSubEnable;
    }

    public void replaceWithImages(Context context, Spannable spannable, float f, float f2) {
        this.emojiReplacer.replaceWithImages(context, spannable, f, f2, DEFAULT_REPLACER);
    }

    Pattern getEmojiPattern() {
        return this.emojiPattern;
    }

    public List<EmojiRange> findAllEmojis(CharSequence charSequence) {
        ArrayList arrayList = new ArrayList();
        if (this.emojiPattern != null && !TextUtils.isEmpty(charSequence)) {
            Matcher matcher = this.emojiPattern.matcher(charSequence);
            while (matcher.find()) {
                Emoji emojiFindEmoji = findEmoji(charSequence.subSequence(matcher.start(), matcher.end()));
                if (emojiFindEmoji != null) {
                    arrayList.add(new EmojiRange(matcher.start(), matcher.end(), emojiFindEmoji));
                }
            }
        }
        return arrayList;
    }

    Emoji findEmoji(CharSequence charSequence) {
        return this.emojiMap.get(charSequence.toString());
    }

    public synchronized void destroy() {
        release();
        this.emojiReplacer = null;
    }

    public synchronized void release() {
        this.emojis.clear();
        this.unSubedEmojis.clear();
        this.emojiMap.clear();
        this.emojiPattern = null;
    }

    private void initEmojiVersion(int i, int i2) {
        try {
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            SharedPreferences sharedPreferences = UIManager.getContext().getSharedPreferences(EMOJI_FILE, 0);
            this.currentVersion = sharedPreferences.getInt(EMOJI_VERSION + currentUserId, 0);
            this.currenShowTimes = sharedPreferences.getInt(EMOJI_SHOW_TIME + currentUserId, 0);
            SDKLog.d(TAG, "currentVersion:" + this.currentVersion + ", currenShowTimes:" + this.currenShowTimes + ", emojiVersion:" + i + ", emojiShowTimes:" + i2);
            if (this.currentVersion >= i) {
                return;
            }
            this.currentVersion = i;
            this.currenShowTimes = 0;
            saveEmojiVersion(i, 0);
        } catch (Exception e) {
            SDKLog.e(TAG, "initEmojiVersion err:", e);
        }
    }

    private void saveEmojiVersion(int i, int i2) {
        try {
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            SharedPreferences.Editor editorEdit = UIManager.getContext().getSharedPreferences(EMOJI_FILE, 0).edit();
            editorEdit.putInt(EMOJI_VERSION + currentUserId, i);
            editorEdit.putInt(EMOJI_SHOW_TIME + currentUserId, i2);
            editorEdit.apply();
        } catch (Exception e) {
            SDKLog.e(TAG, "saveEmojiVersion err:", e);
        }
    }

    public static void input(EditText editText, Emoji emoji) {
        if (emoji != null) {
            int selectionStart = editText.getSelectionStart();
            int selectionEnd = editText.getSelectionEnd();
            if (selectionStart < 0) {
                editText.append(emoji.getUnicode());
            } else {
                editText.getText().replace(Math.min(selectionStart, selectionEnd), Math.max(selectionStart, selectionEnd), emoji.getUnicode(), 0, emoji.getUnicode().length());
            }
        }
    }

    public static boolean isOnlyEmojis(CharSequence charSequence) {
        if (!getInstance().isSupport() || TextUtils.isEmpty(charSequence)) {
            return false;
        }
        String strReplaceAll = SPACE_REMOVAL.matcher(charSequence).replaceAll(Matcher.quoteReplacement(""));
        Pattern emojiPattern = getInstance().getEmojiPattern();
        if (emojiPattern == null) {
            return false;
        }
        int length = charSequence.length();
        Matcher matcher = emojiPattern.matcher(strReplaceAll);
        int iEnd = 0;
        while (matcher.find()) {
            iEnd += matcher.end() - matcher.start();
        }
        return length == iEnd;
    }

    public static String formatRegExp(String str) {
        return StringUtils.isBlank(str) ? str : str.replace("\\", "\\\\").replace(Marker.ANY_MARKER, "\\*").replace(Marker.ANY_NON_NULL_MARKER, "\\+").replace(AESEncryptionHelper.SEPARATOR, "\\|").replace("{", "\\{").replace("}", "\\}").replace("(", "\\(").replace(")", "\\)").replace("^", "\\^").replace(SFSBuddyVariable.OFFLINE_PREFIX, "\\$").replace("[", "\\[").replace("]", "\\]").replace("?", "\\?").replace(",", "\\,").replace(InstructionFileId.DOT, "\\.").replace("&", "\\&");
    }
}
