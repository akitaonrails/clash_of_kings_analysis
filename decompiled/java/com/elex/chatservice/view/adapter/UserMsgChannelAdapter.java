package com.elex.chatservice.view.adapter;

import android.graphics.Bitmap;
import android.text.TextUtils;
import android.view.View;
import android.view.ViewGroup;
import android.widget.CompoundButton;
import android.widget.ImageView;
import androidx.fragment.app.FragmentActivity;
import com.bumptech.glide.Glide;
import com.elex.chatservice.R;
import com.elex.chatservice.chatui.helper.LastMessageHelper;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.BlackListChannelListItem;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.MsgItem;
import com.elex.chatservice.model.TimeManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.util.ChannelUtils;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.SortUtil;
import com.elex.chatservice.view.AbstractBaseActivity;
import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class UserMsgChannelAdapter extends AbstractBaseAdapter {
    public static final int VIEW_TYPE_DELETE = 1;
    public static final int VIEW_TYPE_NONE = 0;
    public static final int VIEW_TYPE_READ_AND_DELETE = 2;
    private boolean mBlackList;

    public String getChatroomHeadPicFile(String str) {
        return str;
    }

    public UserMsgChannelAdapter(AbstractBaseActivity abstractBaseActivity, int i, String str) {
        super(abstractBaseActivity, i, str);
        LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "channelId+UserMsgChannelAdapter", str);
        if (StringUtils.isNotEmpty(str)) {
            if (str.equals(MailManager.CHANNELID_MOD)) {
                ChatServiceController.contactMode = 1;
            } else if (str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
                ChatServiceController.contactMode = 2;
            } else if (str.equals(MailManager.CHANNELID_NEAR_BY)) {
                ChatServiceController.contactMode = 3;
            }
        }
        this.mBlackList = abstractBaseActivity.isBlackList();
        reloadData();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public void notifyDataSetChangedOnUI() {
        if (this.context == null) {
            return;
        }
        this.context.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    UserMsgChannelAdapter.this.notifyDataSetChanged();
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public void refreshOrder() {
        if (this.channelId.equals(MailManager.CHANNELID_MOD) && this.list != null && this.list.size() > 0) {
            dealModData();
        }
        SortUtil.getInstance().refreshListOrder(this.list, ChannelListItem.class);
        notifyDataSetChangedOnUI();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public boolean hasMoreData() {
        return !ServiceInterface.isHandlingGetNewMailMsg && getAllMsgChannels().size() > this.list.size();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public boolean hasMoreUnreadData() {
        if (ServiceInterface.isHandlingGetNewMailMsg) {
            return false;
        }
        int i = 0;
        for (ChatChannel chatChannel : getAllMsgChannels()) {
            if (chatChannel != null && chatChannel.isUnread()) {
                i++;
            }
        }
        return i > this.list.size();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public void loadMoreData() {
        if (this.context != null) {
            this.context.selectedAll(false);
        }
        List<ChatChannel> allMsgChannels = getAllMsgChannels();
        Collections.sort(allMsgChannels);
        List<ChatChannel> loadedMessageChannels = getLoadedMessageChannels();
        int size = loadedMessageChannels.size() + 10;
        int i = 0;
        for (int i2 = 0; i2 < allMsgChannels.size(); i2++) {
            ChatChannel chatChannel = allMsgChannels.get(i2);
            if (chatChannel != null && !ChannelManager.isChannelInList(chatChannel, loadedMessageChannels)) {
                if (!chatChannel.hasInitLoaded()) {
                    chatChannel.loadMoreMsg();
                }
                if (MaskWordManager.isShowGroupEnable(chatChannel)) {
                    loadedMessageChannels.add(chatChannel);
                    i++;
                }
            }
            if (i >= size) {
                break;
            }
        }
        if (this.context != null) {
            this.context.notifyLoadMoreCompleted();
        }
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public synchronized void loadMoreUnreadData() {
        List<ChatChannel> allUnreadMsgChannels = getAllUnreadMsgChannels();
        List<ChatChannel> loadedUnreadMsgChannels = getLoadedUnreadMsgChannels();
        int size = loadedUnreadMsgChannels.size() + 10;
        if (allUnreadMsgChannels.size() <= size) {
            size = allUnreadMsgChannels.size();
        }
        List<ChatChannel> listSubList = allUnreadMsgChannels.subList(0, size);
        for (int i = 0; i < listSubList.size(); i++) {
            ChatChannel chatChannel = listSubList.get(i);
            if (chatChannel != null && !ChannelManager.isChannelInList(chatChannel, loadedUnreadMsgChannels)) {
                if (!chatChannel.hasInitLoaded()) {
                    chatChannel.loadMoreMsg();
                }
                loadedUnreadMsgChannels.add(chatChannel);
            }
        }
        if (this.context != null) {
            this.context.onLoadMoreComplete();
        }
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public void reloadData() {
        if (this.list == null) {
            this.list = new ArrayList();
        } else {
            this.list.clear();
        }
        if (!this.context.mailReadStateChecked) {
            List<ChatChannel> loadedMsgChannels = getLoadedMsgChannels();
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "loadedMsgChannels.size()", Integer.valueOf(loadedMsgChannels.size()));
            if (loadedMsgChannels.size() == 0) {
                LogUtil.printVariables(4, LogUtil.TAG_VIEW, "    初次加载");
                loadMoreData();
            } else {
                LogUtil.printVariables(4, LogUtil.TAG_VIEW, "    重新加载");
                initBlackListItem(false);
                this.list.addAll(loadedMsgChannels);
                List<ChatChannel> allMsgChannels = getAllMsgChannels();
                if (loadedMsgChannels.size() < 10 && loadedMsgChannels.size() < allMsgChannels.size()) {
                    loadMoreData();
                }
            }
        } else {
            List<ChatChannel> loadedUnreadMsgChannels = getLoadedUnreadMsgChannels();
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_VIEW, "loadedUnreadMsgChannels.size()", Integer.valueOf(loadedUnreadMsgChannels.size()));
            if (loadedUnreadMsgChannels.size() == 0) {
                LogUtil.printVariables(4, LogUtil.TAG_VIEW, "    初次加载");
                loadMoreUnreadData();
            } else {
                LogUtil.printVariables(4, LogUtil.TAG_VIEW, "    重新加载");
                initBlackListItem(true);
                this.list.addAll(loadedUnreadMsgChannels);
            }
        }
        dealAccountDestoryedMsg();
        refreshOrder();
        if (this.context != null) {
            this.context.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.2
                @Override // java.lang.Runnable
                public void run() {
                    UserMsgChannelAdapter.this.context.setNoMailTipVisible(UserMsgChannelAdapter.this.list.size() <= 0);
                }
            });
        }
    }

    private void dealAccountDestoryedMsg() {
        if (this.list.isEmpty()) {
            return;
        }
        ArrayList arrayList = new ArrayList();
        for (ChannelListItem channelListItem : this.list) {
            if (channelListItem instanceof ChatChannel) {
                UserInfo user = UserManager.getInstance().getUser(ChannelManager.getInstance().getActualUidFromChannelId(((ChatChannel) channelListItem).channelID));
                if (user != null && user.isAccountDestroy()) {
                    arrayList.add(channelListItem);
                }
            }
        }
        if (arrayList.isEmpty()) {
            return;
        }
        this.list.removeAll(arrayList);
    }

    private void dealModData() {
        if (SwitchManager.isEnable(Constant.CHAT_MOD_OPT_TOGGLE) || UserManager.getInstance().getCurrentUser().isGmod() || this.list.isEmpty()) {
            return;
        }
        ArrayList arrayList = new ArrayList();
        for (int i = 0; i < this.list.size(); i++) {
            ChannelListItem channelListItem = this.list.get(i);
            if (channelListItem instanceof ChatChannel) {
                ChatChannel chatChannel = (ChatChannel) channelListItem;
                if (chatChannel.channelShowUserInfo != null && !chatChannel.channelShowUserInfo.isGmod()) {
                    arrayList.add(chatChannel);
                }
            }
        }
        if (arrayList.size() > 0) {
            this.list.removeAll(arrayList);
            notifyDataSetChanged();
        }
    }

    private void initBlackListItem(boolean z) {
        List<ChatChannel> allMsgChannels;
        if (this.channelId.equals("message") && ECGUtils.chatWhiteEnable() && !this.mBlackList) {
            if (z) {
                allMsgChannels = ChannelUtils.getAllUnreadMsgChannels(this.channelId, true);
            } else {
                allMsgChannels = ChannelUtils.getAllMsgChannels(this.channelId, true);
            }
            if (allMsgChannels == null || allMsgChannels.isEmpty()) {
                return;
            }
            this.list.add(new BlackListChannelListItem(this.channelId, this.channelType));
        }
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public void refreshAdapterList() {
        this.list.clear();
        if (this.context.mailReadStateChecked) {
            List<ChatChannel> loadedUnreadMsgChannels = getLoadedUnreadMsgChannels();
            initBlackListItem(true);
            if (loadedUnreadMsgChannels != null) {
                this.list.addAll(loadedUnreadMsgChannels);
            }
        } else {
            List<ChatChannel> loadedMsgChannels = getLoadedMsgChannels();
            initBlackListItem(false);
            if (loadedMsgChannels != null) {
                this.list.addAll(loadedMsgChannels);
            }
        }
        refreshOrder();
        if (this.context != null) {
            this.context.runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.3
                @Override // java.lang.Runnable
                public void run() {
                    UserMsgChannelAdapter.this.context.setNoMailTipVisible(UserMsgChannelAdapter.this.list.size() <= 0);
                }
            });
        }
    }

    private List<ChatChannel> getAllMsgChannels() {
        if (!ECGUtils.chatWhiteEnable()) {
            return ChannelManager.getInstance().getAllMsgChannelById(this.channelId);
        }
        return ChannelUtils.getAllMsgChannels(this.channelId, this.mBlackList);
    }

    private List<ChatChannel> getAllUnreadMsgChannels() {
        ArrayList arrayList = new ArrayList();
        List<ChatChannel> allMsgChannels = getAllMsgChannels();
        Collections.sort(allMsgChannels);
        for (ChatChannel chatChannel : allMsgChannels) {
            if (chatChannel != null && chatChannel.isUnread()) {
                arrayList.add(chatChannel);
            }
        }
        return arrayList;
    }

    private List<ChatChannel> getLoadedMessageChannels() {
        return ChannelManager.getInstance().getLoadedChannelListById(this.channelId);
    }

    private List<ChatChannel> getLoadedMsgChannels() {
        if (!ECGUtils.chatWhiteEnable()) {
            return ChannelManager.getInstance().getLoadedChannelListById(this.channelId);
        }
        return ChannelUtils.getLoadedMsgChannels(this.channelId, this.mBlackList);
    }

    private List<ChatChannel> getLoadedUnreadMsgChannels() {
        ArrayList arrayList = new ArrayList();
        try {
            for (ChatChannel chatChannel : getLoadedMsgChannels()) {
                if (chatChannel != null && chatChannel.isUnread()) {
                    arrayList.add(chatChannel);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return arrayList;
    }

    @Override // android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "position:" + i);
        ChannelListItem channelListItem = (ChannelListItem) getItem(i);
        if (channelListItem == null) {
            return 0;
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "position:" + i + ", isUnread:" + channelListItem.isUnread());
        return channelListItem.isUnread() ? 2 : 1;
    }

    public void setIcon(final ChatChannel chatChannel, final ImageView imageView) {
        UserInfo user;
        if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            if (chatChannel.memberUidArray == null || chatChannel.memberUidArray.size() == 0) {
                imageView.setImageDrawable(this.context.getResources().getDrawable(R.drawable.mail_pic_flag_31));
                return;
            }
            if (chatChannel.chatRoomBitmap != null) {
                imageView.setImageBitmap(chatChannel.chatRoomBitmap);
                return;
            }
            String str = getChatroomHeadPicPath() + getChatroomHeadPicFile(chatChannel.channelID);
            if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
                Glide.with((FragmentActivity) this.context).load(str).into(imageView);
                return;
            }
            if (AsyncImageLoader.getInstance().isCacheExistForKey(str)) {
                imageView.setImageBitmap(AsyncImageLoader.getInstance().loadBitmapFromCache(str));
                return;
            } else if (isChatroomHeadPicExist(chatChannel.channelID)) {
                imageView.setTag(chatChannel.channelID);
                AsyncImageLoader.getInstance().loadBitmapFromStore(str, new ImageLoaderListener() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.4
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        try {
                            if (imageView.getTag() == null || !(imageView.getTag() instanceof String)) {
                                return;
                            }
                            String str2 = (String) imageView.getTag();
                            if ((!StringUtils.isNotEmpty(str2) || str2.equals(chatChannel.channelID)) && bitmap != null) {
                                ImageUtil.setImageOnUiThread(UserMsgChannelAdapter.this.context, imageView, bitmap);
                            }
                        } catch (Exception e) {
                            e.printStackTrace();
                        }
                    }
                });
                return;
            } else {
                imageView.setImageDrawable(this.context.getResources().getDrawable(R.drawable.mail_pic_flag_31));
                return;
            }
        }
        if (chatChannel.channelType == 2) {
            user = chatChannel.channelShowUserInfo;
        } else {
            user = chatChannel.showItem != null ? chatChannel.showItem.getUser() : null;
        }
        ImageUtil.setHeadImage(this.context, chatChannel.channelIcon, imageView, user);
    }

    public String getChatroomHeadPicPath() {
        if (this.context == null) {
            return null;
        }
        return DBHelper.getHeadDirectoryPath(this.context) + "chatroom/";
    }

    public String getOldChatroomHeadPicFile(String str) {
        return str + ".png";
    }

    public boolean isChatroomHeadPicExist(String str) {
        try {
            File file = new File(getChatroomHeadPicPath() + getOldChatroomHeadPicFile(str));
            if (file.exists()) {
                file.delete();
            }
        } catch (Exception unused) {
        }
        StringBuilder sb = new StringBuilder();
        sb.append(getChatroomHeadPicPath());
        sb.append(getChatroomHeadPicFile(str));
        return new File(sb.toString()).exists();
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter, android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        final MailContentViewHolder mailContentViewHolder;
        if (view == null) {
            view = View.inflate(this.context, R.layout.recycler_mail_list_item, null);
            mailContentViewHolder = new MailContentViewHolder(view);
            view.setTag(mailContentViewHolder);
        } else {
            mailContentViewHolder = (MailContentViewHolder) view.getTag();
        }
        View view2 = view;
        if (mailContentViewHolder != null) {
            if (ECGUtils.chatWhiteEnable()) {
                ChannelListItem channelListItem = (ChannelListItem) getItem(i);
                if (channelListItem instanceof BlackListChannelListItem) {
                    return getViewForBL(i, view2, viewGroup, mailContentViewHolder, (BlackListChannelListItem) channelListItem);
                }
            }
            final ChatChannel chatChannel = (ChatChannel) getItem(i);
            if (chatChannel != null) {
                String langByKey = chatChannel.nameText;
                if (chatChannel.isUserChatChannel()) {
                    String actualUidFromChannelId = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                    String nameStr = UserManager.getInstance().getNameStr(actualUidFromChannelId);
                    if (StringUtils.isNotEmpty(actualUidFromChannelId) && chatChannel.nameText.endsWith(actualUidFromChannelId)) {
                        chatChannel.refreshRenderData();
                    }
                    langByKey = nameStr;
                }
                if (chatChannel.channelType == 2) {
                    String actualUidFromChannelId2 = ChannelManager.getInstance().getActualUidFromChannelId(chatChannel.channelID);
                    String currentUserId = UserManager.getInstance().getCurrentUserId();
                    if (!TextUtils.isEmpty(actualUidFromChannelId2) && actualUidFromChannelId2.equals(currentUserId)) {
                        langByKey = LanguageManager.getLangByKey(LanguageKeys.TIP_ALLIANCE);
                    }
                }
                String str = langByKey;
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "content", chatChannel.contentText, "channelId", chatChannel.channelID, "tableName", chatChannel.getChatTable().getTableName());
                int colorByChannelId = MailManager.getColorByChannelId(this.channelId);
                MsgItem lastMessage = LastMessageHelper.getLastMessage(chatChannel);
                if (lastMessage != null) {
                    if (lastMessage.createTime > 0) {
                        mailContentViewHolder.setContent(chatChannel, str, chatChannel.contentText, TimeManager.getReadableTime(lastMessage.createTime), this.context.isInEditMode(), colorByChannelId);
                    } else {
                        mailContentViewHolder.setContent(chatChannel, str, chatChannel.contentText, TimeManager.getReadableTime(lastMessage.sendLocalTime), this.context.isInEditMode(), colorByChannelId);
                    }
                } else {
                    mailContentViewHolder.setContent(chatChannel, str, chatChannel.contentText, chatChannel.timeText, this.context.isInEditMode(), colorByChannelId);
                }
                setIcon(chatChannel, mailContentViewHolder.mail_icon);
                if (mailContentViewHolder.mail_checkbox != null) {
                    mailContentViewHolder.mail_checkbox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.5
                        @Override // android.widget.CompoundButton.OnCheckedChangeListener
                        public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                            chatChannel.checked = z;
                        }
                    });
                }
                if (mailContentViewHolder.mail_content_layout != null) {
                    mailContentViewHolder.mail_content_layout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.6
                        @Override // android.view.View.OnClickListener
                        public void onClick(View view3) {
                            if (UserMsgChannelAdapter.this.context.isInEditMode()) {
                                chatChannel.checked = !r2.checked;
                                if (mailContentViewHolder.mail_checkbox != null) {
                                    mailContentViewHolder.mail_checkbox.setChecked(chatChannel.checked);
                                    return;
                                }
                                return;
                            }
                            UserMsgChannelAdapter.this.context.openItem(chatChannel);
                        }
                    });
                }
            }
        }
        return view2;
    }

    private View getViewForBL(int i, View view, ViewGroup viewGroup, final MailContentViewHolder mailContentViewHolder, final BlackListChannelListItem blackListChannelListItem) {
        if (mailContentViewHolder != null) {
            mailContentViewHolder.setContent(blackListChannelListItem, LanguageManager.getLangByKey("101744"), R.drawable.fans_event_icon, this.context.isInEditMode());
            if (mailContentViewHolder.mail_checkbox != null) {
                mailContentViewHolder.mail_checkbox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.7
                    @Override // android.widget.CompoundButton.OnCheckedChangeListener
                    public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                        blackListChannelListItem.checked = z;
                    }
                });
            }
            if (mailContentViewHolder.mail_content_layout != null) {
                mailContentViewHolder.mail_content_layout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.adapter.UserMsgChannelAdapter.8
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view2) {
                        if (UserMsgChannelAdapter.this.context.isInEditMode()) {
                            blackListChannelListItem.checked = !r2.checked;
                            if (mailContentViewHolder.mail_checkbox != null) {
                                mailContentViewHolder.mail_checkbox.setChecked(blackListChannelListItem.checked);
                                return;
                            }
                            return;
                        }
                        UserMsgChannelAdapter.this.context.openItem(blackListChannelListItem);
                    }
                });
            }
        }
        return view;
    }

    @Override // com.elex.chatservice.view.adapter.AbstractBaseAdapter
    public void refreshMenu() {
        if (this.context.isInEditMode()) {
            this.context.getListView().smoothCloseMenu();
            this.context.getListView().setSwipEnable(false);
        } else {
            this.context.getListView().setSwipEnable(true);
        }
    }
}
