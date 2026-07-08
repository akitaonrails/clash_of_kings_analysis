package com.elex.chatservice.view;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.graphics.Color;
import android.graphics.drawable.AnimationDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.os.Build;
import android.text.Html;
import android.text.Spannable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.text.style.ClickableSpan;
import android.text.style.ForegroundColorSpan;
import android.text.style.UnderlineSpan;
import android.util.Log;
import android.util.SparseArray;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.widget.BaseAdapter;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RelativeLayout;
import android.widget.TextView;
import android.widget.Toast;
import androidx.core.internal.view.SupportMenu;
import com.alibaba.fastjson.asm.Opcodes;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.helper.CommonMessageHelper;
import com.elex.chatservice.chatui.helper.LordShowdownHelper;
import com.elex.chatservice.chatui.helper.RallyMessageHelper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.chatui.mamager.RedPackageManager;
import com.elex.chatservice.chatui.message.MessageExtra;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.LocalConfig;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.StickManager;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.TranslateManager;
import com.elex.chatservice.model.db.DBManager;
import com.elex.chatservice.model.viewholder.MessageViewHolder;
import com.elex.chatservice.model.viewholder.ViewHolderHelper;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.translate.Translate;
import com.elex.chatservice.translate.TranslateEntry;
import com.elex.chatservice.translate.TranslateHelper;
import com.elex.chatservice.translate.TranslateResult;
import com.elex.chatservice.util.CompatibleApiUtil;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.ResUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.util.TranslateListener;
import com.elex.chatservice.util.gif.GifMovieView;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.parse.ParseException;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import net.londatiga.android.QuickAction;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public final class MessagesAdapter extends BaseAdapter {
    private static final int HEAD_CONTAINER_SIZE = 84;
    private static final int HEAD_DECORATION = 64;
    private static final int HEAD_FRAME_SIZE = 88;
    private static final int HEAD_SIZE = 48;
    private static final int ITEM_AUDIO_HORN_RECEIVE = 27;
    private static final int ITEM_AUDIO_HORN_SEND = 21;
    private static final int ITEM_AUDIO_KING_RECEIVE = 29;
    private static final int ITEM_AUDIO_KING_SEND = 23;
    private static final int ITEM_AUDIO_NEWYEAR_RECEIVE = 30;
    private static final int ITEM_AUDIO_NEWYEAR_SEND = 24;
    private static final int ITEM_AUDIO_NORMAL_RECEIVE = 26;
    private static final int ITEM_AUDIO_NORMAL_SEND = 20;
    private static final int ITEM_AUDIO_SVIP_RECEIVE = 31;
    private static final int ITEM_AUDIO_SVIP_SEND = 25;
    private static final int ITEM_AUDIO_SYS_RECEIVE = 28;
    private static final int ITEM_AUDIO_SYS_SEND = 22;
    private static final int ITEM_CHATROOM_TIP = 6;
    private static final int ITEM_GIF_RECEIVE = 1;
    private static final int ITEM_GIF_SEND = 0;
    private static final int ITEM_MEMBER_ATTRIBUTE = 36;
    private static final int ITEM_MESSAGE_BATTLE_RECEIVE = 33;
    private static final int ITEM_MESSAGE_BATTLE_SEND = 32;
    private static final int ITEM_MESSAGE_HORN_RECEIVE = 15;
    private static final int ITEM_MESSAGE_HORN_SEND = 9;
    private static final int ITEM_MESSAGE_KING_RECEIVE = 17;
    private static final int ITEM_MESSAGE_KING_SEND = 11;
    private static final int ITEM_MESSAGE_NEWYEAR_RECEIVE = 18;
    private static final int ITEM_MESSAGE_NEWYEAR_SEND = 12;
    private static final int ITEM_MESSAGE_NORMAL_RECEIVE = 14;
    private static final int ITEM_MESSAGE_NORMAL_SEND = 8;
    private static final int ITEM_MESSAGE_SHARE_RECEIVE = 35;
    private static final int ITEM_MESSAGE_SHARE_SEND = 34;
    private static final int ITEM_MESSAGE_SVIP_RECEIVE = 19;
    private static final int ITEM_MESSAGE_SVIP_SEND = 13;
    private static final int ITEM_MESSAGE_SYS_RECEIVE = 16;
    private static final int ITEM_MESSAGE_SYS_SEND = 10;
    private static final int ITEM_NEWMESSAGE_TIP = 7;
    private static final int ITEM_PIC_RECEIVE = 3;
    private static final int ITEM_PIC_SEND = 2;
    private static final int ITEM_REDPACKAGE_RECEIVE = 5;
    private static final int ITEM_REDPACKAGE_SEND = 4;
    private static final int ITEM_TYPE_TOTAL_COUNT = 37;
    private static final String JOIN_NOW_URL = "JoinNow";
    private static final String SHOW_EQUIP_URL = "ShowEquip";
    private static final String SHOW_GAME_LINK = "showGameLink";
    private static final String TAG = "MessagesAdapter";
    private Context c;
    private LayoutInflater inflater;
    private boolean isPlayingAudio;
    private List<MsgItem> items;
    private MsgItem joinAnnounceItem;
    private TextView joinAnnounceTextView;
    private MsgItem nextMsgItem;
    private TextView nextTextView;
    private int playAudioAnimCout;
    private Timer playAudioTimer;
    private TimerTask playAudioTimerTask;
    private MsgItem playingMsgItem;
    private TextView playingTextView;
    private QuickAction quickAction;
    private SparseArray<View> viewArray = new SparseArray<>();
    private QuickAction.OnActionItemClickListener actionClickListener = new QuickAction.OnActionItemClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.1
        @Override // net.londatiga.android.QuickAction.OnActionItemClickListener
        public void onItemClick(QuickAction quickAction, int i, int i2) {
            MessagesAdapter.this.handleItemClick(quickAction, i, i2);
        }
    };
    private View.OnClickListener error_tip_menuClick = new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.11
        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            SDKLog.d(MessagesAdapter.TAG, "error_tip_menuClick");
            ChatServiceController.doHostAction("changeNickName", "", "", "", false);
        }
    };
    private View.OnClickListener error_tip_menuClick2 = new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.12
        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            SDKLog.d(MessagesAdapter.TAG, "error_tip_menuClick2");
            ChatServiceController.doHostAction("showHelpShift", "", "", "", false);
        }
    };
    private View.OnTouchListener messageTouchListener = new View.OnTouchListener() { // from class: com.elex.chatservice.view.MessagesAdapter.18
        @Override // android.view.View.OnTouchListener
        public boolean onTouch(View view, MotionEvent motionEvent) {
            if ((motionEvent.getAction() != 0 && motionEvent.getAction() != 1 && motionEvent.getAction() != 3) || view == null || !(view instanceof TextView) || view.getTag() == null || !(view.getTag() instanceof MsgItem)) {
                return false;
            }
            MsgItem msgItem = (MsgItem) view.getTag();
            int msgItemType = msgItem.getMsgItemType(MessagesAdapter.this.c);
            String customChatBgNormalName = msgItem.getCustomChatBgNormalName();
            if ((msgItemType != 0 && msgItemType != 6) || !StringUtils.isNotEmpty(customChatBgNormalName) || CommonMessageHelper.hasBubbleImage(msgItem)) {
                return false;
            }
            String background = MessagesAdapter.this.getBackground(MessagesAdapter.this.getMessageItemType(msgItem, msgItemType));
            if (motionEvent.getAction() != 0) {
                ImageUtil.setCustomTextBackground(MessagesAdapter.this.c, background, (TextView) view, customChatBgNormalName);
                return false;
            }
            ImageUtil.setCustomTextBackground(MessagesAdapter.this.c, background, (TextView) view, msgItem.getCustomChatBgPressedName());
            return false;
        }
    };
    private boolean ignoreClick = false;

    private int getColorByIndex(int i) {
        switch (i) {
            case 0:
            default:
                return -3686733;
            case 1:
                return -11082376;
            case 2:
                return -12215816;
            case 3:
                return -5289494;
            case 4:
                return -1542369;
            case 5:
                return -198;
            case 6:
                return SupportMenu.CATEGORY_MASK;
        }
    }

    @Override // android.widget.Adapter
    public long getItemId(int i) {
        return i;
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getViewTypeCount() {
        return 37;
    }

    @Override // android.widget.BaseAdapter, android.widget.ListAdapter
    public boolean isEnabled(int i) {
        return false;
    }

    public void onAudioPlayChannelChanged() {
    }

    static /* synthetic */ int access$808(MessagesAdapter messagesAdapter) {
        int i = messagesAdapter.playAudioAnimCout;
        messagesAdapter.playAudioAnimCout = i + 1;
        return i;
    }

    public MessagesAdapter(MyActionBarActivity myActionBarActivity, List<MsgItem> list) {
        this.c = myActionBarActivity;
        this.items = list;
        this.inflater = (LayoutInflater) myActionBarActivity.getSystemService("layout_inflater");
        resetItemTranslatState();
    }

    private void saveHideMsgItem(MsgItem msgItem) {
        ChatChannel channel;
        if (!ChatServiceController.isAllianceTreasureHiden() || msgItem == null || !msgItem.isAllianceTreasureMessage() || !msgItem.isNewMsg || (channel = ChannelManager.getInstance().getChannel(msgItem.channelType)) == null || channel.hideMsgItemList == null || channel.hideMsgItemList.contains(msgItem)) {
            return;
        }
        msgItem.isNewMsg = false;
        channel.hideMsgItemList.add(msgItem);
    }

    private void resetItemTranslatState() {
        List<MsgItem> list = this.items;
        if (list == null || list.size() <= 0) {
            return;
        }
        for (MsgItem msgItem : this.items) {
            if (msgItem != null) {
                msgItem.isTranslating = false;
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void handleItemClick(QuickAction quickAction, int i, int i2) {
        try {
            MenuController.handleItemClick(this, quickAction, i, i2);
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public static MsgItem getMsgItemFromQuickAction(QuickAction quickAction) {
        if (quickAction.currentTextView == null || quickAction.currentTextView.getTag() == null) {
            return null;
        }
        if (quickAction.currentTextView.getTag() instanceof MsgItem) {
            return (MsgItem) quickAction.currentTextView.getTag();
        }
        if (quickAction.currentTextView.getTag(R.id.msg_tag) instanceof MsgItem) {
            return (MsgItem) quickAction.currentTextView.getTag(R.id.msg_tag);
        }
        return null;
    }

    public void showTranslatedLanguage(TextView textView, final MsgItem msgItem) {
        if (msgItem.isTranslateMsgValid()) {
            msgItem.hasTranslated = true;
            msgItem.isTranslatedByForce = true;
            msgItem.hasTranslatedByForce = true;
            msgItem.isOriginalLangByForce = false;
            setText(textView, msgItem.translateMsg, msgItem, true);
            return;
        }
        msgItem.isTranslating = true;
        notifyDataSetChanged();
        if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
            TranslateHelper.translate(msgItem, new Translate.Listener() { // from class: com.elex.chatservice.view.MessagesAdapter.2
                @Override // com.elex.chatservice.translate.Translate.Listener
                public void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult) {
                    msgItem.isTranslating = false;
                    msgItem.isOriginalLangByForce = false;
                    MessagesAdapter.this.notifyDataSetChanged();
                }

                @Override // com.elex.chatservice.translate.Translate.Listener
                public void onTranslateError(TranslateEntry translateEntry) {
                    msgItem.isTranslating = false;
                    MessagesAdapter.this.notifyDataSetChanged();
                }
            });
        } else {
            TranslateManager.getInstance().loadTranslation(msgItem, new TranslateListener() { // from class: com.elex.chatservice.view.MessagesAdapter.3
                @Override // com.elex.chatservice.util.TranslateListener
                public void onTranslateFinish(String str) {
                    SDKLog.d(MessagesAdapter.TAG, "showTranslatedLanguage onTranslateFinish");
                    msgItem.isTranslating = false;
                    if (!msgItem.canShowTranslateMsg() || StringUtils.isEmpty(str) || str.startsWith("{\"code\":{")) {
                        SDKLog.d(MessagesAdapter.TAG, "showTranslatedLanguage onTranslateFinish 2");
                        MessagesAdapter.this.notifyDataSetChanged();
                    } else {
                        msgItem.isOriginalLangByForce = false;
                        MessagesAdapter.this.notifyDataSetChanged();
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setTextOnUIThread(final TextView textView, final String str, final MsgItem msgItem) {
        Context context = this.c;
        if (context == null || !(context instanceof Activity)) {
            return;
        }
        ((Activity) context).runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.MessagesAdapter.4
            @Override // java.lang.Runnable
            public void run() {
                try {
                    MessagesAdapter.this.setText(textView, str, msgItem, true);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshTranslateStateOnUIThread(final View view, final MsgItem msgItem) {
        Context context = this.c;
        if (context == null || !(context instanceof Activity)) {
            return;
        }
        ((Activity) context).runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.MessagesAdapter.5
            @Override // java.lang.Runnable
            public void run() {
                try {
                    MessagesAdapter.this.refreshTranslatingState(view, msgItem);
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    public void showOriginalLanguage(TextView textView, MsgItem msgItem) {
        msgItem.hasTranslated = false;
        msgItem.isTranslatedByForce = false;
        msgItem.isOriginalLangByForce = true;
        setText(textView, msgItem.msg, msgItem, false);
    }

    /* JADX WARN: Multi-variable type inference failed */
    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        MsgItem msgItem;
        if (i < 0 || i >= this.items.size() || (msgItem = this.items.get(i)) == null) {
            return -1;
        }
        int msgItemType = msgItem.getMsgItemType(this.c);
        boolean zIsSelfMsg = msgItem.isSelfMsg();
        boolean z = zIsSelfMsg;
        if (ConfigManager.getInstance().needRTL()) {
            z = !zIsSelfMsg ? 1 : 0;
        }
        if (msgItemType == 0 || msgItemType == 6) {
            return getMessageItemType(msgItem, msgItemType);
        }
        if (msgItemType == 1) {
            return !z;
        }
        if (msgItemType == 2) {
            return z != 0 ? 2 : 3;
        }
        if (msgItemType == 3) {
            return z != 0 ? 4 : 5;
        }
        if (msgItemType == 7) {
            return z != 0 ? 34 : 35;
        }
        if (msgItemType == 4) {
            return 6;
        }
        if (msgItemType == 5) {
            return 7;
        }
        return msgItemType == 8 ? 36 : -1;
    }

    private boolean needShowTime(int i) {
        return getItemViewType(i) != 7;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int getMessageItemType(MsgItem msgItem, int i) {
        boolean zIsSelfMsg = msgItem.isSelfMsg();
        if (!ConfigManager.getInstance().needRTL()) {
            zIsSelfMsg = !zIsSelfMsg;
        }
        if (msgItem.isSystemMessage()) {
            if (zIsSelfMsg) {
                if (msgItem.isHornMessage() || msgItem.isStealFailedMessage()) {
                    if (i == 0) {
                        return 15;
                    }
                    return i == 6 ? 27 : -1;
                }
                if (i == 0) {
                    return 16;
                }
                return i == 6 ? 28 : -1;
            }
            if (msgItem.isHornMessage() || msgItem.isStealFailedMessage()) {
                if (i == 0) {
                    return 9;
                }
                return i == 6 ? 21 : -1;
            }
            if (i == 0) {
                return 10;
            }
            return i == 6 ? 22 : -1;
        }
        if (zIsSelfMsg) {
            if (msgItem.isBattleMsg()) {
                return 33;
            }
            if (msgItem.isKingMsg()) {
                if (i == 0) {
                    return 17;
                }
                return i == 6 ? 29 : -1;
            }
            if (ChatServiceController.isNewYearStyleMsg && msgItem.isSVIPMsg()) {
                if (i == 0) {
                    return 18;
                }
                return i == 6 ? 30 : -1;
            }
            if (msgItem.isSVIPMsg()) {
                if (i == 0) {
                    return 19;
                }
                return i == 6 ? 31 : -1;
            }
            if (i == 0) {
                return 14;
            }
            return i == 6 ? 26 : -1;
        }
        if (msgItem.isBattleMsg()) {
            return 32;
        }
        if (msgItem.isKingMsg()) {
            if (i == 0) {
                return 11;
            }
            return i == 6 ? 23 : -1;
        }
        if (ChatServiceController.isNewYearStyleMsg && msgItem.isSVIPMsg()) {
            if (i == 0) {
                return 12;
            }
            return i == 6 ? 24 : -1;
        }
        if (msgItem.isSVIPMsg()) {
            if (i == 0) {
                return 13;
            }
            return i == 6 ? 25 : -1;
        }
        if (i == 0) {
            return 8;
        }
        return i == 6 ? 20 : -1;
    }

    public void refreshAudioDownloadState(View view, MsgItem msgItem) {
        TextView textView;
        if ((msgItem.isAudioMessage() || msgItem.isVoiceMessage()) && (textView = (TextView) ViewHolderHelper.get(view, R.id.downloadtip)) != null) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_LOADING) + "...");
            if (msgItem.isVoiceMessage()) {
                textView.setVisibility(8);
            } else if (msgItem.isAudioDownloading) {
                textView.setVisibility(0);
            } else {
                textView.setVisibility(8);
            }
        }
    }

    public void refreshTranslatingState(View view, final MsgItem msgItem) {
        if (msgItem.isAudioMessage()) {
            return;
        }
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.translate_anim);
        if (imageView != null) {
            if (msgItem.isTranslating) {
                imageView.setVisibility(0);
            } else {
                imageView.setVisibility(8);
            }
        }
        ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.translate_btn);
        if (imageView2 != null) {
            if (!ConfigManager.isAutoTranslateEnable()) {
                imageView2.setVisibility(8);
            } else {
                if (!msgItem.isTranslating && !msgItem.canShowTranslateMsg() && !msgItem.neednotTranslate()) {
                    imageView2.setVisibility(0);
                } else {
                    imageView2.setVisibility(8);
                }
                final TextView textView = (TextView) ViewHolderHelper.get(view, R.id.messageText);
                imageView2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.6
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view2) {
                        if (msgItem.isTranslateMsgValid() && view2 != null) {
                            view2.setVisibility(8);
                        }
                        MessagesAdapter.this.showTranslatedLanguage(textView, msgItem);
                    }
                });
            }
            if (!SwitchManager.isEnable(Constant.CHAT_TRANSLATE) || SwitchUtils.translateBtnDisable) {
                return;
            }
            if (!msgItem.canNotShowTranslateQuickActionMenu()) {
                imageView2.setVisibility(0);
            } else {
                imageView2.setVisibility(8);
            }
            final TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.messageText);
            imageView2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.7
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    boolean zCanNotShowTranslateQuickActionMenu = msgItem.canNotShowTranslateQuickActionMenu();
                    boolean z = msgItem.canShowTranslateMsg() || (msgItem.isTranslatedByForce && !msgItem.isOriginalLangByForce);
                    if (zCanNotShowTranslateQuickActionMenu) {
                        return;
                    }
                    if (z) {
                        MessagesAdapter.this.showOriginalLanguage(textView2, msgItem);
                    } else {
                        MessagesAdapter.this.showTranslatedLanguage(textView2, msgItem);
                    }
                }
            });
        }
    }

    @Override // android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        boolean z;
        ChatChannel countrySysChannel;
        if (view == null) {
            view = createViewByMessage(i);
            adjustSize(view);
        }
        MsgItem msgItem = (MsgItem) getItem(i);
        if (msgItem == null) {
            return view;
        }
        saveHideMsgItem(msgItem);
        int msgItemType = msgItem.getMsgItemType(this.c);
        int i2 = Build.VERSION.SDK_INT;
        int itemViewType = getItemViewType(i);
        if (msgItemType == 5) {
            ChatChannel channel = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
            if (channel != null && WebSocketManager.isRecieveFromWebSocket(channel.channelType) && channel.wsNewMsgCount > 0) {
                channel.wsNewMsgCount = 0;
                if (getChatFragment() != null) {
                    getChatFragment().refreshToolTip();
                }
            }
            setNewMsgTipData(view, msgItem);
        } else if (msgItemType == 8) {
            setMemberAttribute(view, msgItem);
        } else {
            TextView textView = (TextView) ViewHolderHelper.get(view, R.id.messageText);
            if (textView != null) {
                textView.setTag(msgItem);
            }
            if (needShowTime(i)) {
                setSendTimeData(view, msgItem);
            }
            if (msgItem.readStatus != 1) {
                msgItem.readStatus = 1;
                z = true;
            } else {
                z = false;
            }
            ChatChannel channel2 = ChannelManager.getInstance().getChannel(ChatServiceController.getCurrentChannelType());
            if (channel2 != null && channel2.isCountryOrAllianceChannel()) {
                if (StringUtils.isNotEmpty(msgItem.atUids) && z) {
                    channel2.removeFromAtMeList(msgItem);
                    DBManager.getInstance().updateMessage(msgItem, channel2.getChatTable());
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "设置@消息已读 item.msg", msgItem.msg);
                    if (getChatFragment() != null) {
                        getChatFragment().refreshToolTip();
                    }
                }
                if (channel2.currentShowEarliestTime == -1 || channel2.currentShowEarliestTime > msgItem.createTime) {
                    channel2.currentShowEarliestTime = msgItem.createTime;
                }
            }
            if (ChatServiceController.countrySysChannelEnable && z && getChatFragment() != null && getChatFragment().isInCountrySysView() && !msgItem.isSelfMsg() && msgItem.isNewCountrySystem() && (countrySysChannel = ChannelManager.getInstance().getCountrySysChannel()) != null) {
                countrySysChannel.removeFromCountrySysUnreadList(msgItem);
                DBManager.getInstance().updateMessage(msgItem, countrySysChannel.getChatTable());
                if (!countrySysChannel.hasUnreadCountrySysMsg()) {
                    getChatFragment().hideNewSystemAnimation();
                }
            }
            if (msgItemType == 4) {
                setChatRoomTipData(view, msgItem);
            } else {
                adjustHeadImageContainerSize(view, msgItem);
                setPlayerData(view, msgItem);
                addHeadImageOnClickAndTouchListener(view, msgItem);
                addSendStatusTimerAndRefresh(view, msgItem);
                refreshVoiceReadState(view, msgItem);
                addOnClickSendStateListener(view, msgItem);
                if (msgItemType == 0) {
                    setMessageData(view, msgItem);
                    refreshTranslatingState(view, msgItem);
                    TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.messageText);
                    if (textView2 != null) {
                        if (isDynamicTextBg(msgItem, msgItem.getMessageType(), itemViewType, msgItem.getCustomChatBgNormalName())) {
                            int customChatBgTextColor = msgItem.getCustomChatBgTextColor();
                            if (msgItem.isChatBgTextColorValid()) {
                                textView2.setTextColor(customChatBgTextColor);
                            } else if (customChatBgTextColor != -1 && customChatBgTextColor != -2) {
                                textView2.setTextColor(customChatBgTextColor);
                            } else if (msgItem.getCustomChatBgId() == 16) {
                                textView2.setTextColor(Color.rgb(200, Opcodes.IFLE, 130));
                            } else if (msgItem.getCustomChatBgId() == 17) {
                                textView2.setTextColor(-730727);
                            } else if (msgItem.getCustomChatBgId() == 18) {
                                textView2.setTextColor(-474478);
                            } else if (msgItem.getCustomChatBgId() == 19) {
                                textView2.setTextColor(-5522471);
                            } else if (msgItem.getCustomChatBgId() == 20) {
                                textView2.setTextColor(-2571281);
                            } else if (msgItem.getCustomChatBgId() == 24) {
                                textView2.setTextColor(-4196883);
                            } else {
                                textView2.setTextColor(-11579569);
                            }
                        } else {
                            textView2.setTextColor(-11579569);
                        }
                        if (RallyMessageHelper.isRallyMessage(msgItem) && RallyMessageHelper.isSupport()) {
                            textView2.setTextColor(RallyMessageHelper.isExpire(msgItem) ? -8355712 : -11579569);
                        }
                    }
                } else if (msgItemType == 3) {
                    setRedPackageData(view, msgItem);
                } else if (msgItemType == 1) {
                    setGifData(view, msgItem);
                } else if (msgItemType == 2) {
                    setPicData(view, msgItem);
                } else if (msgItemType == 6) {
                    refreshAudioDownloadState(view, msgItem);
                    setAudioText(view, msgItem);
                } else if (msgItemType == 7) {
                    msgItem.parseExtraDialogMsg();
                    setShareData(view, msgItem);
                } else if (msgItem.isGoldCoinFountain()) {
                    if (MsgItem.isSupportGoldCoin()) {
                        msgItem.parseExtraDialogMsg();
                    }
                } else if (msgItem.isSingleChatCommon()) {
                    if (MsgItem.isSupportSingleChatCommon()) {
                        msgItem.parseExtraDialogMsg();
                    }
                } else if (msgItem.isCommonSys() && MsgItem.isSupportCommon()) {
                    msgItem.parseExtraDialogMsg();
                }
            }
            MessageViewHolder viewHolder = ViewHolderHelper.getViewHolder(view);
            if (viewHolder != null) {
                viewHolder.currentMsgItem = msgItem;
            }
        }
        setMessageTextBackground(view, itemViewType, msgItem, i2);
        this.viewArray.put(i, view);
        return view;
    }

    private void setAudioText(View view, MsgItem msgItem) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.audioTimeText);
        try {
        } catch (Exception e) {
            e.printStackTrace();
        }
        double d = StringUtils.isNumeric(msgItem.msg) ? Double.parseDouble(msgItem.msg) : 0.0d;
        if (textView != null) {
            if (StringUtils.isNumeric(msgItem.msg)) {
                textView.setText(TimeManager.getAudioLength(d));
            } else {
                textView.setText("0");
            }
        }
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.messageText);
        if (textView2 == null) {
            return;
        }
        View view2 = ViewHolderHelper.get(view, R.id.emptySpaceView);
        double d2 = d > 1000.0d ? d : 0.0d;
        if (d2 > 60000.0d) {
            d2 = 60000.0d;
        }
        float f = (float) (d2 / 60000.0d);
        LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) view2.getLayoutParams();
        layoutParams.weight = 1.0f - f;
        view2.setLayoutParams(layoutParams);
        LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) textView2.getLayoutParams();
        layoutParams2.weight = f;
        textView2.setLayoutParams(layoutParams2);
        setAudioTextIcon(msgItem, textView2, 0);
        addItemOnClickListener(view, msgItem);
        if (msgItem.isVoiceMessage()) {
            if (msgItem.isVersionInvalid()) {
                textView2.setText(LanguageManager.getLangByKey(LanguageKeys.MSG_VERSION_NO_SUPPORT));
            } else {
                textView2.setText("[" + msgItem.msg + "]");
            }
            textView.setVisibility(8);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setAudioTextIcon(MsgItem msgItem, TextView textView, int i) {
        final int i2;
        if (msgItem == null || textView == null) {
            return;
        }
        msgItem.currentText = "";
        textView.setText(Html.fromHtml(insertCoordinateLink(convertLineBreak(TextUtils.htmlEncode("")))));
        textView.setMovementMethod(LinkMovementMethod.getInstance());
        if (textView.getText() instanceof Spannable) {
            SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(textView.getText());
            spannableStringBuilder.clearSpans();
            boolean zIsSelfMsg = msgItem.isSelfMsg();
            if (ConfigManager.getInstance().needRTL()) {
                zIsSelfMsg = !zIsSelfMsg;
            }
            if (i == 1) {
                i2 = zIsSelfMsg ? R.drawable.voice_play_right1 : R.drawable.voice_play_left1;
            } else if (i == 2) {
                i2 = zIsSelfMsg ? R.drawable.voice_play_right2 : R.drawable.voice_play_left2;
            } else {
                i2 = zIsSelfMsg ? R.drawable.voice_play_right3 : R.drawable.voice_play_left3;
            }
            spannableStringBuilder.insert(0, (CharSequence) Html.fromHtml("<img src='" + i2 + "'/>", new Html.ImageGetter() { // from class: com.elex.chatservice.view.MessagesAdapter.8
                @Override // android.text.Html.ImageGetter
                public Drawable getDrawable(String str) {
                    if (MessagesAdapter.this.c == null) {
                        return null;
                    }
                    Drawable drawable = MessagesAdapter.this.c.getResources().getDrawable(i2);
                    if (ConfigManager.getInstance().scaleFontandUI && ConfigManager.scaleRatio > 0.0d) {
                        drawable.setBounds(0, -10, (int) (((double) (drawable.getIntrinsicWidth() * 0.5f)) * ConfigManager.scaleRatio * MessagesAdapter.this.getScreenCorrectionFactor()), ((int) ((((double) (drawable.getIntrinsicHeight() * 0.5f)) * ConfigManager.scaleRatio) * MessagesAdapter.this.getScreenCorrectionFactor())) - 10);
                    } else {
                        drawable.setBounds(0, -10, (int) (drawable.getIntrinsicWidth() * 0.5f), ((int) (drawable.getIntrinsicHeight() * 0.5f)) - 10);
                    }
                    return drawable;
                }
            }, null));
            textView.setText(spannableStringBuilder);
        }
    }

    private void addItemOnClickListener(View view, final MsgItem msgItem) {
        if (msgItem == null) {
            return;
        }
        View.OnClickListener onClickListener = new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.9
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (MessagesAdapter.this.ignoreClick) {
                    MessagesAdapter.this.ignoreClick = false;
                    return;
                }
                if (msgItem.isRedPackageMessage()) {
                    if (msgItem.messageState == 0 || msgItem.isSelfMsg()) {
                        if (RedPackageManager.isNewUIEnable()) {
                            RedPackageManager.showRedPackageDetail(ChatServiceController.getCurrentActivity(), msgItem, "viewRedPackage");
                            return;
                        } else {
                            ChatServiceController.doHostAction("viewRedPackage", "", "", msgItem.attachmentId, true);
                            return;
                        }
                    }
                    if (ChatServiceController.getChatFragment() != null) {
                        ChatServiceController.getChatFragment().showRedPackageConfirm(msgItem);
                        return;
                    }
                    return;
                }
                if (msgItem.isAudioMessage()) {
                    if (view2 instanceof TextView) {
                        MessagesAdapter.this.onAudioMsgClicked((TextView) view2, msgItem);
                        return;
                    }
                    return;
                }
                if (msgItem.isNewBattleReport()) {
                    ServiceInterface.showForumActivity(2, ChatServiceController.hostActivity, msgItem.media);
                    return;
                }
                if (msgItem.isGoldCoinFountain()) {
                    if (MsgItem.isSupportGoldCoin()) {
                        MessagesAdapter.this.onGoldCoinFountain("showGameLink|" + msgItem.actionArgs, msgItem.post);
                        return;
                    }
                    return;
                }
                if (msgItem.isSingleChatCommon()) {
                    if (MsgItem.isSupportSingleChatCommon()) {
                        MessagesAdapter.this.onSingleChatCommon("showGameLink|" + msgItem.actionArgs, msgItem.post);
                        return;
                    }
                    return;
                }
                if (msgItem.isCommonSys()) {
                    if (MsgItem.isSupportCommon()) {
                        MessagesAdapter.this.onGoldCoinFountain("showGameLink|" + msgItem.actionArgs, msgItem.post);
                        return;
                    }
                    return;
                }
                if (CommonMessageHelper.isCommonMessage(msgItem) || CommonMessageHelper.isGameShare(msgItem)) {
                    MessageExtra.gotoGame(view2.getContext(), msgItem);
                    MessagesAdapter.this.notifyDataSetChanged();
                    return;
                }
                if (msgItem.isLordShowdownMessage()) {
                    LordShowdownHelper.gotoGame(msgItem);
                    return;
                }
                if (ChatServiceController.getCurrentActivity() == null || ChatServiceController.getInstance().isSoftKeyBoardVisibile()) {
                    return;
                }
                if (MessagesAdapter.this.quickAction != null) {
                    MessagesAdapter.this.quickAction.setOnActionItemClickListener(null);
                }
                MessagesAdapter messagesAdapter = MessagesAdapter.this;
                messagesAdapter.quickAction = ChatQuickActionFactory.createQuickAction((Activity) messagesAdapter.c, msgItem);
                MessagesAdapter.this.quickAction.setOnActionItemClickListener(MessagesAdapter.this.actionClickListener);
                MessagesAdapter.this.quickAction.currentTextView = view2;
                MessagesAdapter.this.quickAction.show(view2);
            }
        };
        if (msgItem.isRedPackageMessage()) {
            LinearLayout linearLayout = (LinearLayout) ViewHolderHelper.get(view, R.id.red_package_top_layout);
            if (linearLayout != null) {
                linearLayout.setOnClickListener(onClickListener);
            }
            LinearLayout linearLayout2 = (LinearLayout) ViewHolderHelper.get(view, R.id.red_package_bottom_layout);
            if (linearLayout2 != null) {
                linearLayout2.setOnClickListener(onClickListener);
                return;
            }
            return;
        }
        if (msgItem.isNewBattleReport()) {
            LinearLayout linearLayout3 = (LinearLayout) ViewHolderHelper.get(view, R.id.share_msg_layout);
            if (linearLayout3 != null) {
                linearLayout3.setOnClickListener(onClickListener);
                return;
            }
            return;
        }
        if (msgItem.isNewEmojMsg()) {
            ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.picImageView);
            if (imageView != null) {
                imageView.setOnClickListener(onClickListener);
                return;
            }
            return;
        }
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.messageText);
        if (textView != null) {
            textView.setOnClickListener(onClickListener);
            msgItem.isAudioMessage();
        }
    }

    protected void onAudioMsgClicked(TextView textView, MsgItem msgItem) {
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_MSG, "view", textView, "item", msgItem, "item.media", msgItem.media);
        LogUtil.trackPageView("Audio-click");
        if (!this.isPlayingAudio) {
            this.playingTextView = textView;
            MsgItem msgItem2 = this.playingMsgItem;
            if (msgItem2 != null) {
                msgItem2.isAudioDownloading = false;
            }
            this.playingMsgItem = msgItem;
            if (StringUtils.isNotEmpty(msgItem.media)) {
                msgItem.isAudioDownloading = true;
            }
            notifyDataSetChanged();
            this.nextTextView = null;
            this.nextMsgItem = null;
            LogUtil.trackAction("listen_audio");
            return;
        }
        if (this.playingMsgItem.equals(msgItem)) {
            this.playingMsgItem.readStateBefore = 1;
        }
        if (textView != this.playingTextView) {
            this.nextTextView = textView;
            this.nextMsgItem = msgItem;
        }
    }

    protected void onAudioMsgLongClicked(TextView textView, MsgItem msgItem) {
        QuickAction quickAction = this.quickAction;
        if (quickAction != null) {
            quickAction.setOnActionItemClickListener(null);
        }
        QuickAction quickActionCreateQuickAction = ChatQuickActionFactory.createQuickAction((Activity) this.c, msgItem);
        this.quickAction = quickActionCreateQuickAction;
        quickActionCreateQuickAction.setOnActionItemClickListener(this.actionClickListener);
        this.quickAction.currentTextView = textView;
        this.quickAction.show(textView);
    }

    private void startPlayAudioTimer(TextView textView, MsgItem msgItem) {
        stopPlayAudioTimer();
        this.playAudioTimer = new Timer(ThreadFactoryUtils.timerName("MessagesAdapter-PlayAudio"));
        TimerTask timerTask = new TimerTask() { // from class: com.elex.chatservice.view.MessagesAdapter.10
            @Override // java.util.TimerTask, java.lang.Runnable
            public void run() {
                MsgItem msgItem2;
                if (MessagesAdapter.this.c != null) {
                    MessagesAdapter.access$808(MessagesAdapter.this);
                    if (MessagesAdapter.this.playingTextView == null || MessagesAdapter.this.playingTextView.getTag() == null || (msgItem2 = (MsgItem) MessagesAdapter.this.playingTextView.getTag()) == null || !msgItem2.equals(MessagesAdapter.this.playingMsgItem)) {
                        return;
                    }
                    ((Activity) MessagesAdapter.this.c).runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.MessagesAdapter.10.1
                        @Override // java.lang.Runnable
                        public void run() {
                            try {
                                MessagesAdapter.this.setAudioTextIcon(MessagesAdapter.this.playingMsgItem, MessagesAdapter.this.playingTextView, MessagesAdapter.this.playAudioAnimCout % 3);
                            } catch (Exception e) {
                                LogUtil.printException(e);
                            }
                        }
                    });
                }
            }
        };
        this.playAudioTimerTask = timerTask;
        Timer timer = this.playAudioTimer;
        if (timer != null) {
            timer.schedule(timerTask, 0L, 500L);
            this.playAudioAnimCout = 0;
        }
    }

    private void stopPlayAudioTimer() {
        Timer timer = this.playAudioTimer;
        if (timer != null) {
            timer.cancel();
            this.playAudioTimer.purge();
            this.playAudioTimer = null;
        }
    }

    private int getRealSize(int i) {
        return (int) (((double) ScaleUtil.dip2px(this.c, i)) * ConfigManager.scaleRatio * getScreenCorrectionFactor());
    }

    private boolean needAdjust() {
        return ConfigManager.getInstance().scaleFontandUI && ConfigManager.scaleRatio > 0.0d;
    }

    private void adjustSize(View view) {
        if (view == null || !needAdjust()) {
            return;
        }
        adjustTextSize(view);
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.red_package_image);
        if (imageView != null) {
            int realSize = getRealSize(35);
            LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) imageView.getLayoutParams();
            layoutParams.width = realSize;
            layoutParams.height = realSize;
            imageView.setLayoutParams(layoutParams);
        }
        LinearLayout linearLayout = (LinearLayout) ViewHolderHelper.get(view, R.id.redpackage_layout);
        if (linearLayout != null) {
            int screenWidth = ((int) (ScaleUtil.getScreenWidth() * 0.8f)) - getRealSize(60);
            RelativeLayout.LayoutParams layoutParams2 = (RelativeLayout.LayoutParams) linearLayout.getLayoutParams();
            int i = (screenWidth * 4) / 5;
            if (screenWidth > 700) {
                i = 700;
            }
            layoutParams2.width = i;
            linearLayout.setLayoutParams(layoutParams2);
        }
        LinearLayout linearLayout2 = (LinearLayout) ViewHolderHelper.get(view, R.id.share_layout);
        if (linearLayout2 != null) {
            int screenWidth2 = ((int) (ScaleUtil.getScreenWidth() * 0.8f)) - getRealSize(60);
            RelativeLayout.LayoutParams layoutParams3 = (RelativeLayout.LayoutParams) linearLayout2.getLayoutParams();
            int i2 = (screenWidth2 * 3) / 4;
            if (screenWidth2 > 600) {
                i2 = 600;
            }
            layoutParams3.width = i2;
            linearLayout2.setLayoutParams(layoutParams3);
        }
        ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.share_origin_icon);
        if (imageView2 != null) {
            int realSize2 = getRealSize(15);
            LinearLayout.LayoutParams layoutParams4 = (LinearLayout.LayoutParams) imageView2.getLayoutParams();
            layoutParams4.width = realSize2;
            layoutParams4.height = realSize2;
            imageView2.setLayoutParams(layoutParams4);
        }
        ImageView imageView3 = (ImageView) ViewHolderHelper.get(view, R.id.share_image);
        if (imageView3 != null) {
            int realSize3 = getRealSize(40);
            LinearLayout.LayoutParams layoutParams5 = (LinearLayout.LayoutParams) imageView3.getLayoutParams();
            layoutParams5.width = realSize3;
            layoutParams5.height = realSize3;
            imageView3.setLayoutParams(layoutParams5);
        }
    }

    private void adjustHeadImageContainerSize(View view, MsgItem msgItem) {
        if (view == null || !needAdjust()) {
            return;
        }
        FrameLayout frameLayout = (FrameLayout) ViewHolderHelper.get(view, R.id.headImageContainer);
        if (frameLayout != null) {
            FrameLayout.LayoutParams layoutParams = (FrameLayout.LayoutParams) frameLayout.getLayoutParams();
            int realSize = getRealSize(84);
            layoutParams.width = realSize;
            layoutParams.height = realSize;
            if (!msgItem.isNpcMessage() && msgItem.isKingMsg()) {
                layoutParams.topMargin = getRealSize(5);
            } else {
                layoutParams.topMargin = 0;
            }
            layoutParams.leftMargin = getRealSize(-5);
            frameLayout.setLayoutParams(layoutParams);
        }
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.headImageKingIcon);
        if (imageView != null) {
            FrameLayout.LayoutParams layoutParams2 = (FrameLayout.LayoutParams) imageView.getLayoutParams();
            layoutParams2.width = getRealSize(40);
            layoutParams2.height = getRealSize(17);
            imageView.setLayoutParams(layoutParams2);
        }
        int realSize2 = getRealSize(64);
        int realSize3 = getRealSize(10);
        ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.headImageBg);
        if (imageView2 != null) {
            FrameLayout.LayoutParams layoutParams3 = (FrameLayout.LayoutParams) imageView2.getLayoutParams();
            layoutParams3.width = realSize2;
            layoutParams3.height = realSize2;
            layoutParams3.topMargin = realSize3;
            layoutParams3.leftMargin = realSize3;
            imageView2.setLayoutParams(layoutParams3);
        }
        ImageView imageView3 = (ImageView) ViewHolderHelper.get(view, R.id.privilegeImage);
        if (imageView3 != null) {
            FrameLayout.LayoutParams layoutParams4 = (FrameLayout.LayoutParams) imageView3.getLayoutParams();
            layoutParams4.width = realSize2;
            layoutParams4.height = realSize2;
            layoutParams4.topMargin = realSize3;
            layoutParams4.leftMargin = realSize3;
            imageView3.setLayoutParams(layoutParams4);
        }
        ImageView imageView4 = (ImageView) ViewHolderHelper.get(view, R.id.headImage);
        if (imageView4 != null) {
            FrameLayout.LayoutParams layoutParams5 = (FrameLayout.LayoutParams) imageView4.getLayoutParams();
            int realSize4 = getRealSize(48);
            int realSize5 = getRealSize(18);
            layoutParams5.width = realSize4;
            layoutParams5.height = realSize4;
            layoutParams5.topMargin = realSize5;
            layoutParams5.leftMargin = realSize5;
            imageView4.setLayoutParams(layoutParams5);
        }
        ImageView imageView5 = (ImageView) ViewHolderHelper.get(view, R.id.headFrameImage);
        if (imageView5 != null) {
            FrameLayout.LayoutParams layoutParams6 = (FrameLayout.LayoutParams) imageView5.getLayoutParams();
            int realSize6 = getRealSize(88);
            int realSize7 = getRealSize(-2);
            layoutParams6.width = realSize6;
            layoutParams6.height = realSize6;
            layoutParams6.topMargin = realSize7;
            layoutParams6.leftMargin = realSize7;
            imageView5.setLayoutParams(layoutParams6);
            if (imageView5.getDrawable() != null && (imageView5.getDrawable() instanceof AnimationDrawable)) {
                ((AnimationDrawable) imageView5.getDrawable()).stop();
            }
        }
        ImageView imageView6 = (ImageView) ViewHolderHelper.get(view, R.id.bannerImage);
        if (imageView6 != null) {
            int iDip2px = (int) (((double) ScaleUtil.dip2px(this.c, 21.0f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor());
            int iDip2px2 = (int) (((double) ScaleUtil.dip2px(this.c, 15.0f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor());
            LinearLayout.LayoutParams layoutParams7 = (LinearLayout.LayoutParams) imageView6.getLayoutParams();
            layoutParams7.width = iDip2px;
            layoutParams7.height = iDip2px2;
            imageView6.setLayoutParams(layoutParams7);
        }
    }

    private void adjustTextSize(View view) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.downloadtip);
        if (textView != null) {
            ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
        }
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.newMsgLabel);
        if (textView2 != null) {
            ScaleUtil.adjustTextSize(textView2, ConfigManager.scaleRatio);
        }
        TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.sendDateLabel);
        if (textView3 != null) {
            ScaleUtil.adjustTextSize(textView3, ConfigManager.scaleRatio);
        }
        TextView textView4 = (TextView) ViewHolderHelper.get(view, R.id.messageText_center);
        if (textView4 != null) {
            ScaleUtil.adjustTextSize(textView4, ConfigManager.scaleRatio);
        }
        TextView textView5 = (TextView) ViewHolderHelper.get(view, R.id.messageText);
        if (textView5 != null) {
            ScaleUtil.adjustTextSize(textView5, ConfigManager.scaleRatio);
        }
        TextView textView6 = (TextView) ViewHolderHelper.get(view, R.id.vipLabel);
        if (textView6 != null) {
            ScaleUtil.adjustTextSize(textView6, ConfigManager.scaleRatio);
        }
        TextView textView7 = (TextView) ViewHolderHelper.get(view, R.id.allianceLabel);
        if (textView7 != null) {
            ScaleUtil.adjustTextSize(textView7, ConfigManager.scaleRatio);
        }
        TextView textView8 = (TextView) ViewHolderHelper.get(view, R.id.nameLabel);
        if (textView8 != null) {
            ScaleUtil.adjustTextSize(textView8, ConfigManager.scaleRatio);
        }
        TextView textView9 = (TextView) ViewHolderHelper.get(view, R.id.red_package_title);
        if (textView9 != null) {
            ScaleUtil.adjustTextSize(textView9, ConfigManager.scaleRatio);
        }
        TextView textView10 = (TextView) ViewHolderHelper.get(view, R.id.red_package_content);
        if (textView10 != null) {
            ScaleUtil.adjustTextSize(textView10, ConfigManager.scaleRatio);
        }
        TextView textView11 = (TextView) ViewHolderHelper.get(view, R.id.redpackage_time);
        if (textView11 != null) {
            ScaleUtil.adjustTextSize(textView11, ConfigManager.scaleRatio);
        }
        TextView textView12 = (TextView) ViewHolderHelper.get(view, R.id.share_title);
        if (textView12 != null) {
            ScaleUtil.adjustTextSize(textView12, ConfigManager.scaleRatio);
        }
        TextView textView13 = (TextView) ViewHolderHelper.get(view, R.id.share_detail);
        if (textView13 != null) {
            ScaleUtil.adjustTextSize(textView13, ConfigManager.scaleRatio);
        }
        TextView textView14 = (TextView) ViewHolderHelper.get(view, R.id.newMsgLabel);
        if (textView2 != null) {
            ScaleUtil.adjustTextSize(textView14, ConfigManager.scaleRatio);
        }
        TextView textView15 = (TextView) ViewHolderHelper.get(view, R.id.error_tip);
        if (textView15 != null) {
            ScaleUtil.adjustTextSize(textView15, ConfigManager.scaleRatio);
        }
        TextView textView16 = (TextView) ViewHolderHelper.get(view, R.id.error_tip_menu);
        if (textView16 != null) {
            ScaleUtil.adjustTextSize(textView16, ConfigManager.scaleRatio);
        }
    }

    public void refreshVoiceReadState(View view, MsgItem msgItem) {
        TextView textView;
        if (msgItem.isAudioMessage() && msgItem.isSelfMsg() && (textView = (TextView) ViewHolderHelper.get(view, R.id.audioUnreadText)) != null) {
            if (msgItem.sendState < 1) {
                textView.setVisibility(0);
            } else {
                textView.setVisibility(8);
            }
        }
    }

    public void refreshSendState(View view, MsgItem msgItem) {
        int i;
        int i2;
        int i3;
        int i4;
        ProgressBar progressBar = (ProgressBar) ViewHolderHelper.get(view, R.id.send_progressbar);
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.sendFail_image);
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.error_tip);
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.error_tip_menu);
        if (progressBar == null || imageView == null) {
            return;
        }
        if (msgItem.sendState == 0) {
            if (progressBar.getVisibility() != 0) {
                progressBar.setVisibility(0);
            }
            if (imageView.getVisibility() != 8) {
                imageView.setVisibility(8);
            }
            if (textView != null && textView.getVisibility() != 8) {
                textView.setVisibility(8);
            }
            if (textView2 == null || textView2.getVisibility() == 8) {
                return;
            }
            textView2.setVisibility(8);
            return;
        }
        if (msgItem.sendState == 1) {
            if (progressBar.getVisibility() != 8) {
                progressBar.setVisibility(8);
            }
            if (progressBar.getVisibility() != 0) {
                if (!SwitchUtils.messageLimitDisable && StringUtils.isNotEmpty(msgItem.sendErrorCode) && (msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E100335) || msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E1001001) || msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E1001002) || msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E1001003))) {
                    imageView.setVisibility(8);
                } else {
                    imageView.setVisibility(0);
                }
            }
            if (textView != null) {
                if (SwitchUtils.messageLimitDisable) {
                    if (!StringUtils.isNotEmpty(msgItem.sendErrorCode) || textView.getVisibility() == 0) {
                        return;
                    }
                    textView.setVisibility(0);
                    if (msgItem.sendErrorCode.equals("105201")) {
                        long jCurrentTimeMillis = System.currentTimeMillis();
                        if (msgItem.sendErrorBanTime > jCurrentTimeMillis) {
                            textView.setVisibility(0);
                            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_105201, TimeManager.getBannerTime((int) ((msgItem.sendErrorBanTime - jCurrentTimeMillis) / 1000))));
                            if (textView2 != null) {
                                if (textView2.getVisibility() != 0) {
                                    textView2.setVisibility(0);
                                }
                                String langByKey = LanguageManager.getLangByKey(LanguageKeys.LINK_CHAT_ERROR_CODE_105201);
                                SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(langByKey);
                                spannableStringBuilder.setSpan(new ForegroundColorSpan(Color.rgb(0, 0, 240)), 0, langByKey.length(), 33);
                                spannableStringBuilder.setSpan(new UnderlineSpan(), 0, langByKey.length(), 33);
                                textView2.setText(spannableStringBuilder);
                                textView2.setOnClickListener(this.error_tip_menuClick2);
                                return;
                            }
                            return;
                        }
                        if (textView2 != null) {
                            i4 = 8;
                            if (textView2.getVisibility() != 8) {
                                textView2.setVisibility(8);
                            }
                        } else {
                            i4 = 8;
                        }
                        if (textView == null || textView.getVisibility() == i4) {
                            return;
                        }
                        textView.setVisibility(i4);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_114104)) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_114104));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals("E100195")) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100195));
                        if (textView2 != null) {
                            if (textView2.getVisibility() != 0) {
                                i3 = 0;
                                textView2.setVisibility(0);
                            } else {
                                i3 = 0;
                            }
                            String langByKey2 = LanguageManager.getLangByKey(LanguageKeys.LINK_CHAT_ERROR_CODE_E100195);
                            SpannableStringBuilder spannableStringBuilder2 = new SpannableStringBuilder(langByKey2);
                            spannableStringBuilder2.setSpan(new ForegroundColorSpan(Color.rgb(i3, i3, 240)), i3, langByKey2.length(), 33);
                            spannableStringBuilder2.setSpan(new UnderlineSpan(), i3, langByKey2.length(), 33);
                            textView2.setText(spannableStringBuilder2);
                            textView2.setOnClickListener(this.error_tip_menuClick);
                            return;
                        }
                        return;
                    }
                    if (msgItem.sendErrorCode.equals("E100196")) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100196, "" + ChatServiceController.getChatRestrictLevel()));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals("132408")) {
                        textView.setText(LanguageManager.getLangByKey(msgItem.sendErrorCode));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals(LanguageKeys.USER_MAIL_ERROR_TIP)) {
                        textView.setText(LanguageManager.getLangByKey(msgItem.sendErrorCode));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_132501)) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_132501));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    return;
                }
                if (StringUtils.isNotEmpty(msgItem.sendErrorCode)) {
                    textView.setVisibility(0);
                    if (msgItem.sendErrorCode.equals("105201")) {
                        long jCurrentTimeMillis2 = System.currentTimeMillis();
                        if (msgItem.sendErrorBanTime > jCurrentTimeMillis2) {
                            textView.setVisibility(0);
                            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_105201, TimeManager.getBannerTime((int) ((msgItem.sendErrorBanTime - jCurrentTimeMillis2) / 1000))));
                            if (textView2 != null) {
                                if (textView2.getVisibility() != 0) {
                                    textView2.setVisibility(0);
                                }
                                String langByKey3 = LanguageManager.getLangByKey(LanguageKeys.LINK_CHAT_ERROR_CODE_105201);
                                SpannableStringBuilder spannableStringBuilder3 = new SpannableStringBuilder(langByKey3);
                                spannableStringBuilder3.setSpan(new ForegroundColorSpan(Color.rgb(0, 0, 240)), 0, langByKey3.length(), 33);
                                spannableStringBuilder3.setSpan(new UnderlineSpan(), 0, langByKey3.length(), 33);
                                textView2.setText(spannableStringBuilder3);
                                textView2.setOnClickListener(this.error_tip_menuClick2);
                                return;
                            }
                            return;
                        }
                        if (textView2 != null) {
                            i2 = 8;
                            if (textView2.getVisibility() != 8) {
                                textView2.setVisibility(8);
                            }
                        } else {
                            i2 = 8;
                        }
                        if (textView == null || textView.getVisibility() == i2) {
                            return;
                        }
                        textView.setVisibility(i2);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_114104)) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_114104));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals("E100195")) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100195));
                        if (textView2 != null) {
                            if (textView2.getVisibility() != 0) {
                                i = 0;
                                textView2.setVisibility(0);
                            } else {
                                i = 0;
                            }
                            String langByKey4 = LanguageManager.getLangByKey(LanguageKeys.LINK_CHAT_ERROR_CODE_E100195);
                            SpannableStringBuilder spannableStringBuilder4 = new SpannableStringBuilder(langByKey4);
                            spannableStringBuilder4.setSpan(new ForegroundColorSpan(Color.rgb(i, i, 240)), i, langByKey4.length(), 33);
                            spannableStringBuilder4.setSpan(new UnderlineSpan(), i, langByKey4.length(), 33);
                            textView2.setText(spannableStringBuilder4);
                            textView2.setOnClickListener(this.error_tip_menuClick);
                            return;
                        }
                        return;
                    }
                    if (msgItem.sendErrorCode.equals("E100196")) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100196, "" + ChatServiceController.getChatRestrictLevel()));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals("132408")) {
                        textView.setText(LanguageManager.getLangByKey(msgItem.sendErrorCode));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals(LanguageKeys.USER_MAIL_ERROR_TIP)) {
                        textView.setText(LanguageManager.getLangByKey(msgItem.sendErrorCode));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_132501)) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_132501));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    if (msgItem.sendErrorCode.equals(LanguageKeys.TIP_CHAT_ERROR_CODE_E100335)) {
                        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_CHAT_ERROR_CODE_E100335));
                        if (textView2 == null || textView2.getVisibility() == 8) {
                            return;
                        }
                        textView2.setVisibility(8);
                        return;
                    }
                    textView.setVisibility(8);
                    textView.setText("");
                    if (textView2 == null || textView2.getVisibility() == 8) {
                        return;
                    }
                    textView2.setVisibility(8);
                    return;
                }
                textView.setVisibility(8);
                textView.setText("");
                if (textView2 == null || textView2.getVisibility() == 8) {
                    return;
                }
                textView2.setVisibility(8);
                return;
            }
            return;
        }
        if (msgItem.sendState == 2) {
            if (progressBar.getVisibility() != 8) {
                progressBar.setVisibility(8);
            }
            if (imageView.getVisibility() != 8) {
                imageView.setVisibility(8);
            }
            if (textView != null && textView.getVisibility() != 8) {
                textView.setVisibility(8);
            }
            if (textView2 == null || textView2.getVisibility() == 8) {
                return;
            }
            textView2.setVisibility(8);
        }
    }

    private void addSendStatusTimerAndRefresh(final View view, final MsgItem msgItem) {
        if (msgItem.isSelfMsg()) {
            if (!msgItem.isRedPackageMessage()) {
                refreshSendState(view, msgItem);
            } else {
                ProgressBar progressBar = (ProgressBar) ViewHolderHelper.get(view, R.id.send_progressbar);
                ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.sendFail_image);
                if (progressBar != null && progressBar.getVisibility() != 8) {
                    progressBar.setVisibility(8);
                }
                if (imageView != null && imageView.getVisibility() != 8) {
                    imageView.setVisibility(8);
                }
            }
            final MessageViewHolder viewHolder = ViewHolderHelper.getViewHolder(view);
            if (viewHolder == null) {
                return;
            }
            if ((!msgItem.isSystemMessage() || msgItem.isHornMessage()) && !msgItem.isNearbyLikeMsg()) {
                if (msgItem.sendState == 0) {
                    if (viewHolder.sendTimer == null) {
                        viewHolder.sendTimer = new Timer(ThreadFactoryUtils.timerName("MessagesAdapter-Send"));
                    }
                    if (viewHolder.sendTimerTask != null) {
                        return;
                    }
                    viewHolder.sendTimerTask = new TimerTask() { // from class: com.elex.chatservice.view.MessagesAdapter.13
                        @Override // java.util.TimerTask, java.lang.Runnable
                        public void run() {
                            if (msgItem.sendState == 0) {
                                msgItem.sendState = 1;
                            }
                            if (MessagesAdapter.this.c == null) {
                                return;
                            }
                            ((Activity) MessagesAdapter.this.c).runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.MessagesAdapter.13.1
                                @Override // java.lang.Runnable
                                public void run() {
                                    MessagesAdapter.this.refreshSendState(view, msgItem);
                                    viewHolder.removeSendTimer();
                                }
                            });
                        }
                    };
                    viewHolder.sendTimer.schedule(viewHolder.sendTimerTask, 10000L);
                    return;
                }
                if (viewHolder.sendTimer == null) {
                    return;
                }
                viewHolder.removeSendTimer();
            }
        }
    }

    private void setGifData(View view, MsgItem msgItem) {
        String predefinedEmoj;
        int id;
        GifMovieView gifMovieView = (GifMovieView) ViewHolderHelper.get(view, R.id.gifMovieView);
        if (gifMovieView == null || (predefinedEmoj = StickManager.getPredefinedEmoj(msgItem.msg)) == null || (id = ResUtil.getId(this.c, "drawable", predefinedEmoj)) == 0 || !this.c.getString(id).endsWith(".gif")) {
            return;
        }
        gifMovieView.setMovieResource(id);
    }

    /* JADX WARN: Removed duplicated region for block: B:18:0x0075  */
    /* JADX WARN: Removed duplicated region for block: B:26:0x0098  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private void setPicData(android.view.View r10, com.elex.chatservice.model.MsgItem r11) {
        /*
            Method dump skipped, instruction units count: 277
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.MessagesAdapter.setPicData(android.view.View, com.elex.chatservice.model.MsgItem):void");
    }

    private void setMessageData(final View view, final MsgItem msgItem) {
        final TextView textView = (TextView) ViewHolderHelper.get(view, R.id.messageText);
        if (textView == null) {
            return;
        }
        if (msgItem.isSelfMsg()) {
            setText(textView, msgItem.msg, msgItem, false);
        } else if (msgItem.canShowTranslateMsg()) {
            if (!msgItem.isTipMsg()) {
                setText(textView, msgItem.translateMsg, msgItem, true);
            } else {
                textView.setText(msgItem.translateMsg);
            }
            if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
                TranslateHelper.translate(msgItem, null);
            } else {
                TranslateManager.getInstance().enterTranlateQueue(msgItem);
            }
        } else {
            if (!msgItem.isTipMsg()) {
                setText(textView, msgItem.msg, msgItem, false);
            } else {
                textView.setText(msgItem.msg);
            }
            if (ConfigManager.isAutoTranslateEnable()) {
                if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
                    TranslateHelper.translate(msgItem, new Translate.Listener() { // from class: com.elex.chatservice.view.MessagesAdapter.14
                        @Override // com.elex.chatservice.translate.Translate.Listener
                        public void onTranslateComplete(TranslateEntry translateEntry, TranslateResult translateResult) {
                            msgItem.isTranslating = false;
                            msgItem.isOriginalLangByForce = false;
                            MessagesAdapter.this.notifyDataSetChanged();
                        }

                        @Override // com.elex.chatservice.translate.Translate.Listener
                        public void onTranslateError(TranslateEntry translateEntry) {
                            msgItem.isTranslating = false;
                            MessagesAdapter.this.notifyDataSetChanged();
                        }
                    });
                } else {
                    TranslateManager.getInstance().loadTranslation(msgItem, new TranslateListener() { // from class: com.elex.chatservice.view.MessagesAdapter.15
                        @Override // com.elex.chatservice.util.TranslateListener
                        public void onTranslateFinish(String str) {
                            MessageViewHolder viewHolder = ViewHolderHelper.getViewHolder(view);
                            if (viewHolder != null) {
                                MsgItem msgItem2 = viewHolder.currentMsgItem;
                                if ((msgItem2 == null || msgItem2.equals(msgItem)) && msgItem.canShowTranslateMsg() && !StringUtils.isEmpty(str) && !str.startsWith("{\"code\":{")) {
                                    MessagesAdapter.this.refreshTranslateStateOnUIThread(view, msgItem);
                                    MessagesAdapter.this.setTextOnUIThread(textView, str, msgItem);
                                } else {
                                    MessagesAdapter.this.refreshTranslateStateOnUIThread(view, msgItem);
                                }
                            }
                        }
                    });
                }
            }
        }
        addItemOnClickListener(view, msgItem);
    }

    private void setShareData(View view, MsgItem msgItem) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.share_title);
        if (textView != null) {
            if (StringUtils.isNotEmpty(msgItem.title)) {
                textView.setText(msgItem.title);
            } else {
                textView.setText("");
            }
        }
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.share_image);
        if (imageView != null) {
            if (StringUtils.isNotEmpty(msgItem.icon)) {
                ImageUtil.setDynamicImage(this.c, "share_icon_" + msgItem.icon, imageView);
            } else {
                imageView.setImageDrawable(this.c.getResources().getDrawable(R.drawable.share_icon_default));
            }
        }
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.share_detail);
        if (textView2 != null) {
            textView2.setText(msgItem.description);
        }
        ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.share_origin_icon);
        if (imageView2 != null) {
            if (StringUtils.isNotEmpty(msgItem.sourceLogo)) {
                imageView2.setVisibility(0);
                ImageUtil.setDynamicImage(this.c, msgItem.sourceLogo, imageView2);
            } else {
                imageView2.setVisibility(8);
            }
        }
        TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.share_origin_name);
        if (textView3 != null) {
            if (StringUtils.isNotEmpty(msgItem.sourceName)) {
                imageView2.setVisibility(0);
                textView3.setText(msgItem.sourceName);
            } else {
                textView3.setVisibility(8);
            }
        }
        addItemOnClickListener(view, msgItem);
    }

    private void setRedPackageData(View view, MsgItem msgItem) {
        msgItem.handleRedPackageFinishState();
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.red_package_title);
        if (textView != null) {
            if (StringUtils.isNotEmpty(msgItem.translateMsg)) {
                textView.setText(msgItem.translateMsg);
            } else {
                textView.setText(msgItem.msg);
            }
        }
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.redpackage_time);
        if (textView2 != null) {
            textView2.setText(msgItem.getSendTimeHM());
        }
        TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.red_package_content);
        if (textView3 != null) {
            if (msgItem.isSelfMsg()) {
                textView3.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_RED_PACKAGE_CONTENT_2));
            } else {
                textView3.setText(LanguageManager.getLangByKey("104974"));
            }
        }
        addItemOnClickListener(view, msgItem);
    }

    private void setPlayerData(View view, MsgItem msgItem) {
        if (msgItem == null) {
            return;
        }
        ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.bannerImage);
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.officer_text);
        TextView textView2 = (TextView) ViewHolderHelper.get(view, R.id.nameLabel);
        ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.headImage);
        TextView textView3 = (TextView) ViewHolderHelper.get(view, R.id.vipLabel);
        TextView textView4 = (TextView) ViewHolderHelper.get(view, R.id.allianceLabel);
        ImageView imageView3 = (ImageView) ViewHolderHelper.get(view, R.id.headImageKingIcon);
        ImageView imageView4 = (ImageView) ViewHolderHelper.get(view, R.id.privilegeImage);
        ImageView imageView5 = (ImageView) ViewHolderHelper.get(view, R.id.headFrameImage);
        String str = "";
        if (msgItem.isNpcMessage()) {
            if (textView2 != null) {
                textView2.setText(LanguageManager.getNPCName());
            }
            if (imageView2 != null) {
                ImageUtil.setHeadImage(this.c, "guide_player_icon", imageView2, null);
            }
            if (textView3 != null) {
                textView3.setText("");
            }
            if (textView4 != null) {
                textView4.setText("");
            }
            if (imageView3 != null) {
                imageView3.setVisibility(8);
            }
            if (imageView4 != null) {
                imageView4.setImageDrawable(null);
            }
            if (imageView5 != null) {
                imageView5.setImageDrawable(null);
            }
            if (textView != null) {
                textView.setVisibility(8);
            }
            if (imageView != null) {
                imageView.setVisibility(8);
                return;
            }
            return;
        }
        if (textView3 != null) {
            textView3.setText(msgItem.getVipLabel());
        }
        if (imageView != null) {
            String bannerIcon = msgItem.getBannerIcon();
            if (StringUtils.isNotEmpty(bannerIcon)) {
                imageView.setVisibility(0);
                imageView.setImageDrawable(ImageUtil.getDrawableByResName(this.c, bannerIcon));
            } else {
                imageView.setVisibility(8);
            }
        }
        if (textView4 != null) {
            if (ChatServiceController.getCurrentChannelType() != 1) {
                textView4.setText(msgItem.getAllianceLabel());
            } else {
                textView4.setText("");
            }
        }
        if (textView != null) {
            String officerName = msgItem.getOfficerName();
            if (StringUtils.isNotEmpty(officerName)) {
                textView.setVisibility(0);
                textView.setText(officerName);
                msgItem.initOfficer();
                GradientDrawable gradientDrawable = (GradientDrawable) textView.getBackground();
                if (gradientDrawable != null) {
                    if (msgItem.isPositiveOfficer()) {
                        gradientDrawable.setColor(Color.rgb(ParseException.PUSH_MISCONFIGURED, 155, 196));
                    } else {
                        gradientDrawable.setColor(Color.rgb(203, Opcodes.IINC, 104));
                    }
                }
            } else {
                textView.setVisibility(8);
            }
        }
        if (textView2 != null) {
            String name = msgItem.getName();
            if (ChatServiceController.getCurrentChannelType() == 6) {
                LocalConfig localConfig = ConfigManager.getInstance().getLocalConfig();
                if (localConfig != null && StringUtils.isNotEmpty(localConfig.randomChannelId)) {
                    if (msgItem.getServerId() > 0) {
                        str = "#" + msgItem.getServerId();
                    }
                } else if (msgItem.getSrcServerId() > 0) {
                    str = "#" + msgItem.getSrcServerId();
                }
            } else if (msgItem.getSrcServerId() > 0) {
                str = "#" + msgItem.getSrcServerId();
            }
            if (StringUtils.isNotEmpty(str)) {
                SpannableStringBuilder spannableStringBuilder = new SpannableStringBuilder(name + str);
                int iIndexOf = spannableStringBuilder.toString().indexOf(str);
                spannableStringBuilder.setSpan(new ForegroundColorSpan(Color.rgb(Opcodes.PUTFIELD, 0, 0)), iIndexOf, str.length() + iIndexOf, 33);
                textView2.setText(spannableStringBuilder);
            } else {
                textView2.setText(name);
            }
        }
        if (imageView2 != null) {
            ImageUtil.setHeadImage(this.c, msgItem.getHeadPic(), imageView2, msgItem.getUser());
        }
        if (imageView3 != null) {
            if (msgItem.isKingMsg() && imageView3.getVisibility() != 0) {
                imageView3.setVisibility(0);
            } else if (!msgItem.isKingMsg() && imageView3.getVisibility() != 8) {
                imageView3.setVisibility(8);
            }
        }
        if (imageView4 != null) {
            String gmodResourceName = getGmodResourceName(msgItem.getGmod());
            if (StringUtils.isNotEmpty(gmodResourceName)) {
                imageView4.setImageDrawable(ImageUtil.getDrawableByResName(this.c, gmodResourceName));
            } else {
                imageView4.setImageDrawable(null);
            }
        }
        if (imageView5 != null) {
            if (!SwitchUtils.lordFrameShow) {
                imageView5.setImageDrawable(null);
                return;
            }
            Drawable headFrameDrawable = HeadPicUtil.getHeadFrameDrawable(msgItem.getFramePicName(), msgItem.getFrameCount());
            imageView5.setImageDrawable(headFrameDrawable);
            if (headFrameDrawable == null || !(headFrameDrawable instanceof AnimationDrawable)) {
                return;
            }
            ((AnimationDrawable) headFrameDrawable).start();
        }
    }

    private void addHeadImageOnClickAndTouchListener(View view, final MsgItem msgItem) {
        FrameLayout frameLayout = (FrameLayout) ViewHolderHelper.get(view, R.id.headImageContainer);
        if (frameLayout == null) {
            return;
        }
        frameLayout.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.MessagesAdapter.16
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view2, MotionEvent motionEvent) {
                int action = motionEvent.getAction();
                if (action == 0 || action == 2) {
                    CompatibleApiUtil.getInstance().setButtonAlpha(view2, false);
                } else {
                    CompatibleApiUtil.getInstance().setButtonAlpha(view2, true);
                }
                return false;
            }
        });
        frameLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.17
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (msgItem.isSystemHornMsg() || msgItem.isNpcMessage()) {
                    return;
                }
                if (ChatServiceController.isModContactMode()) {
                    ChatServiceController.doHostAction("showPlayerInfo@mod", msgItem.uid, msgItem.getName(), "", true);
                } else if (ChatServiceController.isDriftingBottleContactMode()) {
                    ChatServiceController.doHostAction("showPlayerInfo@driftingbottle", msgItem.uid, msgItem.getName(), "", true);
                } else {
                    ChatServiceController.doHostAction("showPlayerInfo", msgItem.uid, msgItem.getName(), "", true);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String getBackground(int i) {
        switch (i) {
            case 8:
            case 20:
                return "chatfrom_bg";
            case 9:
            case 21:
                return "chat_horn_right_bg";
            case 10:
            case 22:
                return "chatsystem_right_bg";
            case 11:
            case 23:
                return "king_msg_right_bg";
            case 12:
            case 24:
                return "chat_newyear_right_bg_normal";
            case 13:
            case 25:
                return "chat_svip_right_bg";
            case 14:
            case 26:
                return "chatto_bg";
            case 15:
            case 27:
                return "chat_horn_left_bg";
            case 16:
            case 28:
                return "chatsystem_left_bg";
            case 17:
            case 29:
                return "king_msg_left_bg";
            case 18:
            case 30:
                return "chat_newyear_left_bg_normal";
            case 19:
            case 31:
                return "chat_svip_left_bg";
            case 32:
                return "chat_battle_right_bg";
            case 33:
                return "chat_battle_left_bg";
            default:
                return "";
        }
    }

    private boolean isDynamicTextBg(MsgItem msgItem, int i, int i2, String str) {
        return (i == 0 || i == 6) && StringUtils.isNotEmpty(str) && (i2 == 8 || i2 == 14 || i2 == 20 || i2 == 26 || i2 == 13 || i2 == 19 || i2 == 25 || i2 == 31);
    }

    private void setMessageTextBackground(View view, int i, MsgItem msgItem, int i2) {
        TextView textView;
        if (msgItem == null || view == null || (textView = (TextView) ViewHolderHelper.get(view, R.id.messageText)) == null) {
            return;
        }
        String background = getBackground(i);
        int msgItemType = msgItem.getMsgItemType(this.c);
        String customChatBgNormalName = msgItem.getCustomChatBgNormalName();
        String customChatBgPressedName = msgItem.getCustomChatBgPressedName();
        if (isDynamicTextBg(msgItem, msgItemType, i, customChatBgNormalName) || CommonMessageHelper.hasBubbleImage(msgItem)) {
            textView.setTag(msgItem);
            ImageUtil.setCustomTextNormalBackground(this.c, background, textView, customChatBgNormalName, customChatBgPressedName, msgItem);
            textView.setOnTouchListener(this.messageTouchListener);
        } else {
            try {
                ImageUtil.setBackground(textView, this.c.getResources().getDrawable(ImageUtil.getHeadResId(this.c, background)));
                textView.setOnTouchListener(null);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private void setSendTimeData(View view, MsgItem msgItem) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.sendDateLabel);
        if (textView == null) {
            return;
        }
        if (ChatServiceController.getInstance().isDifferentDate(msgItem, this.items)) {
            if (textView.getVisibility() == 8) {
                textView.setVisibility(0);
            }
            textView.setText(msgItem.getSendTimeToShow());
            if (ChatServiceController.sendTimeTextHeight == 0) {
                ChatServiceController.sendTimeTextHeight = textView.getHeight();
                return;
            }
            return;
        }
        if (textView.getVisibility() == 0) {
            textView.setVisibility(8);
        }
    }

    private void setMemberAttribute(View view, final MsgItem msgItem) {
        final TextView textView = (TextView) ViewHolderHelper.get(view, R.id.attribute_text);
        textView.setText(CrossServiceChatHelper.getMemberAttribute(msgItem, 4));
        textView.setTag(false);
        final ImageView imageView = (ImageView) ViewHolderHelper.get(view, R.id.attribute_button);
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.19
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (((Boolean) textView.getTag()).booleanValue()) {
                    MessagesAdapter.this.collapseMemberAttribute(textView, msgItem);
                    imageView.setImageResource(R.drawable.chat_item_member_attribute_append);
                } else {
                    MessagesAdapter.this.appendMemberAttribute(textView, msgItem);
                    imageView.setImageResource(R.drawable.chat_item_member_attribute_collapse);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void collapseMemberAttribute(TextView textView, MsgItem msgItem) {
        textView.setText(CrossServiceChatHelper.getMemberAttribute(msgItem, 4));
        textView.setTag(false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void appendMemberAttribute(TextView textView, MsgItem msgItem) {
        textView.setText(CrossServiceChatHelper.getMemberAttribute(msgItem));
        textView.setTag(true);
    }

    private void setNewMsgTipData(View view, MsgItem msgItem) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.newMsgLabel);
        if (textView == null) {
            return;
        }
        if (msgItem.firstNewMsgState == 1) {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_NEW_MESSAGE_BELOW));
        } else {
            textView.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_N_NEW_MESSAGE_BELOW, "200"));
        }
    }

    private void setChatRoomTipData(View view, MsgItem msgItem) {
        TextView textView = (TextView) ViewHolderHelper.get(view, R.id.messageText_center);
        if (textView == null) {
            return;
        }
        if (msgItem.isNeedParseDialog()) {
            String extraDialogMsg = msgItem.parseExtraDialogMsg();
            if (StringUtils.isNotEmpty(extraDialogMsg)) {
                textView.setText(extraDialogMsg);
                return;
            }
            return;
        }
        if (msgItem.canShowTranslateMsg()) {
            textView.setText(msgItem.translateMsg);
            if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
                TranslateHelper.translate(msgItem, null);
                return;
            } else {
                TranslateManager.getInstance().enterTranlateQueue(msgItem);
                return;
            }
        }
        textView.setText(msgItem.msg);
        if (SwitchManager.isEnable(Constant.CHAT_TRANSLATE_URL_SWITCH)) {
            TranslateHelper.translate(msgItem, null);
        } else {
            TranslateManager.getInstance().enterTranlateQueue(msgItem);
        }
    }

    private void addOnClickSendStateListener(View view, final MsgItem msgItem) {
        ImageView imageView;
        if (msgItem.isSelfMsg() && (imageView = (ImageView) ViewHolderHelper.get(view, R.id.sendFail_image)) != null) {
            imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.MessagesAdapter.20
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    if (msgItem.sendState != 2) {
                        MenuController.showReSendConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_RESEND), msgItem);
                    }
                }
            });
        }
    }

    private String getGmodResourceName(int i) {
        if (i == 2) {
            return MailManager.CHANNELID_MOD;
        }
        if (i != 3) {
            if (i == 4 || i == 5) {
                return MailManager.CHANNELID_MOD;
            }
            if (i == 11) {
                return "vip_certification";
            }
        } else if (SwitchManager.isEnable(Constant.CHAT_SHOW_GM)) {
            return "cs_gmod_headback";
        }
        return "";
    }

    private View createViewByMessage(int i) {
        int itemViewType;
        try {
            itemViewType = getItemViewType(i);
        } catch (OutOfMemoryError e) {
            e.printStackTrace();
        }
        if (itemViewType != 8 && itemViewType != 9 && itemViewType != 13 && itemViewType != 10 && itemViewType != 11 && itemViewType != 12 && itemViewType != 32) {
            if (itemViewType != 14 && itemViewType != 15 && itemViewType != 19 && itemViewType != 16 && itemViewType != 17 && itemViewType != 18 && itemViewType != 33) {
                if (itemViewType == 0) {
                    return this.inflater.inflate(R.layout.msgitem_gif_send, (ViewGroup) null);
                }
                if (itemViewType == 1) {
                    return this.inflater.inflate(R.layout.msgitem_gif_receive, (ViewGroup) null);
                }
                if (itemViewType == 2) {
                    return this.inflater.inflate(R.layout.msgitem_pic_send, (ViewGroup) null);
                }
                if (itemViewType == 3) {
                    return this.inflater.inflate(R.layout.msgitem_pic_receive, (ViewGroup) null);
                }
                if (itemViewType == 4) {
                    return this.inflater.inflate(R.layout.msgitem_redpackage_send, (ViewGroup) null);
                }
                if (itemViewType == 5) {
                    return this.inflater.inflate(R.layout.msgitem_redpackage_receive, (ViewGroup) null);
                }
                if (itemViewType == 6) {
                    return this.inflater.inflate(R.layout.msgitem_chatroom_tip, (ViewGroup) null);
                }
                if (itemViewType == 7) {
                    return this.inflater.inflate(R.layout.msgitem_newmsg_tip, (ViewGroup) null);
                }
                if (itemViewType != 20 && itemViewType != 21 && itemViewType != 25 && itemViewType != 22 && itemViewType != 23 && itemViewType != 24) {
                    if (itemViewType != 26 && itemViewType != 27 && itemViewType != 31 && itemViewType != 28 && itemViewType != 29 && itemViewType != 30) {
                        if (itemViewType == 34) {
                            return this.inflater.inflate(R.layout.msgitem_share_send, (ViewGroup) null);
                        }
                        if (itemViewType == 35) {
                            return this.inflater.inflate(R.layout.msgitem_share_receive, (ViewGroup) null);
                        }
                        if (itemViewType == 36) {
                            return this.inflater.inflate(R.layout.msgitem_member_attribute, (ViewGroup) null);
                        }
                        return null;
                    }
                    return this.inflater.inflate(R.layout.msgitem_audio_receive, (ViewGroup) null);
                }
                return this.inflater.inflate(R.layout.msgitem_audio_send, (ViewGroup) null);
            }
            return this.inflater.inflate(R.layout.msgitem_message_receive, (ViewGroup) null);
        }
        return this.inflater.inflate(R.layout.msgitem_message_send, (ViewGroup) null);
    }

    private ChatFragmentNew getChatFragment() {
        Context context = this.c;
        if (context == null || !(context instanceof ChatActivity) || ((ChatActivity) context).fragment == null || !(((ChatActivity) this.c).fragment instanceof ChatFragmentNew)) {
            return null;
        }
        return (ChatFragmentNew) ((ChatActivity) this.c).fragment;
    }

    private String convertLineBreak(String str) {
        return str.replace("\n", "<br/>");
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Removed duplicated region for block: B:15:0x0068  */
    /* JADX WARN: Removed duplicated region for block: B:195:0x049e  */
    /* JADX WARN: Removed duplicated region for block: B:59:0x011f  */
    /* JADX WARN: Removed duplicated region for block: B:93:0x01c3 A[PHI: r0
      0x01c3: PHI (r0v35 java.lang.String) = (r0v28 java.lang.String), (r0v30 java.lang.String), (r0v34 java.lang.String), (r0v36 java.lang.String) binds: [B:125:0x028c, B:124:0x0282, B:97:0x01d3, B:92:0x01c1] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public void setText(android.widget.TextView r26, java.lang.String r27, com.elex.chatservice.model.MsgItem r28, boolean r29) {
        /*
            Method dump skipped, instruction units count: 2191
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.MessagesAdapter.setText(android.widget.TextView, java.lang.String, com.elex.chatservice.model.MsgItem, boolean):void");
    }

    private String insertCoordinateLink(String str) {
        return str.replaceAll("(1200|[1][0-1][0-9]{2}|[1-9][0-9]{2}|[1-9][0-9]|[0-9])(:|：|: |： )(1200|[1][0-1][0-9]{2}|[1-9][0-9]{2}|[1-9][0-9]|[0-9])", "<a href='$1,$3'><u> $1:$3 </u></a>");
    }

    public void onJoinAnnounceInvitationSuccess() {
        MsgItem msgItem;
        if (this.joinAnnounceTextView != null && (msgItem = this.joinAnnounceItem) != null) {
            if (msgItem.hasTranslated) {
                setText(this.joinAnnounceTextView, this.joinAnnounceItem.currentText, this.joinAnnounceItem, true);
            } else {
                setText(this.joinAnnounceTextView, this.joinAnnounceItem.currentText, this.joinAnnounceItem, false);
            }
        }
        this.joinAnnounceItem = null;
        this.joinAnnounceTextView = null;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSingleChatCommon(String str, int i) {
        try {
            if (StringUtils.isEmpty(str)) {
                throw new IllegalArgumentException("ActionArgs is null!!!");
            }
            Log.d(TAG, "onSingleChatCommon args:" + str + "post:" + i);
            String[] strArrSplit = str.split("\\|");
            if (strArrSplit.length < 1) {
                throw new IllegalArgumentException("Parse args failed!");
            }
            if (StringUtils.isEmpty(strArrSplit[0]) || !"showGameLink".equals(strArrSplit[0])) {
                throw new IllegalArgumentException("First Args not game link!");
            }
            if (StringUtils.isEmpty(strArrSplit[1])) {
                throw new IllegalArgumentException("ActionArgs is null!");
            }
            Log.d(TAG, "onSingleChatCommon actionArgs:" + strArrSplit[1]);
            ChatServiceController.doHostAction("showGamePopupView", "", String.valueOf(i), strArrSplit[1], false);
        } catch (Exception e) {
            Log.e(TAG, "onSingleChatCommon click failed!", e);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onGoldCoinFountain(String str, int i) {
        if (StringUtils.isNotEmpty(str)) {
            Log.d(TAG, "onGoldCoinFountain args:" + str + "post:" + i);
            try {
                String[] strArrSplit = str.split("\\|");
                if (strArrSplit.length < 1) {
                    throw new IllegalArgumentException("Parse args failed!");
                }
                if (StringUtils.isEmpty(strArrSplit[0]) || !"showGameLink".equals(strArrSplit[0])) {
                    throw new IllegalArgumentException("First Args not game link!");
                }
                if (StringUtils.isEmpty(strArrSplit[1])) {
                    throw new NullPointerException("ActionArgs is null!");
                }
                Log.d(TAG, "onGoldCoinFountain actionArgs:" + strArrSplit[1]);
                ChatServiceController.doHostAction("showGamePopupView", "", String.valueOf(i), strArrSplit[1], false);
                return;
            } catch (Exception e) {
                Log.e(TAG, "onGoldCoinFountain click failed!", e);
                return;
            }
        }
        Log.e(TAG, "onGoldCoinFountain actionArgs is null!");
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onURLClick(View view, String str, int i) {
        this.ignoreClick = true;
        if (MsgItem.isSingleChatCommon(i)) {
            onSingleChatCommon(str, i);
            return;
        }
        if (MsgItem.isGoldCoinFountain(i)) {
            onGoldCoinFountain(str, i);
            return;
        }
        if (MsgItem.isCommonSys(i)) {
            onGoldCoinFountain(str, i);
            return;
        }
        if (i >= 25) {
            String[] strArrSplit = str.split("\\|");
            if (strArrSplit[0].equals("showGameLink")) {
                try {
                    if (strArrSplit.length == 1) {
                        ChatServiceController.doHostAction("showGamePopupView", "", "" + i, "", true);
                    } else if (strArrSplit.length == 2 && StringUtils.isNotEmpty(strArrSplit[1])) {
                        ChatServiceController.doHostAction("showGamePopupView", "", "" + i, strArrSplit[1], true);
                    }
                    return;
                } catch (Exception e) {
                    LogUtil.printException(e);
                    return;
                }
            }
            if (isCoordinateValid(strArrSplit[0]) && isCoordinateValid(strArrSplit[1])) {
                ChatServiceController.doHostAction("gotoCoordinate", strArrSplit[0], strArrSplit[1], "", false);
                return;
            }
            Toast.makeText(this.c, "coordinate (" + strArrSplit[0] + "," + strArrSplit[1] + ") is invalid!", 1).show();
            return;
        }
        String[] strArrSplit2 = str.split(",");
        if (strArrSplit2[0].equals("ShowEquip")) {
            try {
                if (strArrSplit2.length == 2 && StringUtils.isNotEmpty(strArrSplit2[1])) {
                    ChatServiceController.doHostAction("showEquipment", "", "", strArrSplit2[1], true);
                    return;
                }
                return;
            } catch (Exception e2) {
                LogUtil.printException(e2);
                return;
            }
        }
        if (isCoordinateValid(strArrSplit2[0]) && isCoordinateValid(strArrSplit2[1])) {
            ChatServiceController.doHostAction("gotoCoordinate", strArrSplit2[0], strArrSplit2[1], "", false);
            return;
        }
        Toast.makeText(this.c, "coordinate (" + strArrSplit2[0] + "," + strArrSplit2[1] + ") is invalid!", 1).show();
    }

    private class MyURLSpan extends ClickableSpan {
        private int mPost;
        private String mUrl;

        MyURLSpan(String str) {
            this.mPost = 0;
            this.mUrl = str;
        }

        MyURLSpan(String str, int i) {
            this.mUrl = str;
            this.mPost = i;
        }

        @Override // android.text.style.ClickableSpan
        public void onClick(View view) {
            MessagesAdapter.this.onURLClick(view, this.mUrl, this.mPost);
        }
    }

    public boolean isCoordinateValid(String str) {
        return Integer.parseInt(str) >= 0 && Integer.parseInt(str) <= 1200;
    }

    public double getScreenCorrectionFactor() {
        return this.c.getResources().getDisplayMetrics().densityDpi >= 480 ? 0.8d : 1.0d;
    }

    public void copyToClipboard(QuickAction quickAction) {
        MsgItem msgItemFromQuickAction;
        String messageContent;
        if (quickAction.currentTextView == null || !(quickAction.currentTextView instanceof TextView) || (msgItemFromQuickAction = getMsgItemFromQuickAction(quickAction)) == null) {
            return;
        }
        if (CommonMessageHelper.isCommonMessage(msgItemFromQuickAction) || CommonMessageHelper.isGameShare(msgItemFromQuickAction)) {
            messageContent = CommonMessageHelper.getMessageContent(msgItemFromQuickAction);
        } else {
            messageContent = msgItemFromQuickAction.canShowTranslateMsg() ? msgItemFromQuickAction.translateMsg : msgItemFromQuickAction.msg;
        }
        ((ClipboardManager) ((Activity) this.c).getSystemService("clipboard")).setPrimaryClip(ClipData.newPlainText("cok_" + msgItemFromQuickAction.getName() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + msgItemFromQuickAction.getSendTime(), messageContent));
    }

    private CharSequence stripHtml(String str) {
        return Html.fromHtml(str.substring(0, str.lastIndexOf("\n")).replaceAll("\n", "#linebreak#")).toString().replace((char) 65532, ' ').replaceAll("#linebreak#", "\n").trim();
    }

    public void destroy() {
        this.c = null;
        this.inflater = null;
        this.items = null;
        QuickAction quickAction = this.quickAction;
        if (quickAction != null) {
            quickAction.currentTextView = null;
            this.quickAction.setOnActionItemClickListener(null);
        }
        this.actionClickListener = null;
    }

    @Override // android.widget.Adapter
    public int getCount() {
        List<MsgItem> list = this.items;
        if (list != null) {
            return list.size();
        }
        return 0;
    }

    @Override // android.widget.Adapter
    public Object getItem(int i) {
        if (i < 0 || i >= this.items.size()) {
            return null;
        }
        return this.items.get(i);
    }
}
