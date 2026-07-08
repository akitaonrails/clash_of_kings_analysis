package com.elex.chatservice.view.recyclerrefreshview;

import android.graphics.Bitmap;
import android.util.Log;
import android.view.View;
import android.view.ViewGroup;
import android.widget.CompoundButton;
import android.widget.ImageView;
import androidx.fragment.app.FragmentActivity;
import androidx.recyclerview.widget.RecyclerView;
import com.bumptech.glide.Glide;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.maskword.MaskWordManager;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.recyclerrefreshview.pulltoswipeview.SwipeMenuLayoutHolder;
import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class RecyclerMsgChannelAdapter extends AbstractRecyclerAdapter {
    public String getChatroomHeadPicFile(String str) {
        return str;
    }

    public void loadMoreAfterDelete() {
    }

    public RecyclerMsgChannelAdapter(AbstractRecyclerActivity abstractRecyclerActivity, int i, String str) {
        super(abstractRecyclerActivity, i, str);
        if (StringUtils.isNotEmpty(str)) {
            LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "channelId+RecyclerMsgChannelAdapter", str);
            if (str.equals(MailManager.CHANNELID_MOD)) {
                ChatServiceController.contactMode = 1;
            } else if (str.equals(MailManager.CHANNELID_DRIFTING_BOTTLE)) {
                ChatServiceController.contactMode = 2;
            } else if (str.equals(MailManager.CHANNELID_NEAR_BY)) {
                ChatServiceController.contactMode = 3;
            }
        }
        reloadData();
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter
    public boolean hasMoreData() {
        return !ServiceInterface.isHandlingGetNewMailMsg && getAllMsgChannels().size() > this.list.size();
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter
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

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter
    public void loadMoreData() {
        if (this.context != null) {
            this.context.selectedAll(false);
        }
        List<ChatChannel> allMsgChannels = getAllMsgChannels();
        Collections.sort(allMsgChannels);
        List<ChatChannel> loadedMsgChannels = getLoadedMsgChannels();
        int size = loadedMsgChannels.size() + 10;
        if (allMsgChannels.size() <= size) {
            size = allMsgChannels.size();
        }
        List<ChatChannel> listSubList = allMsgChannels.subList(0, size);
        for (int i = 0; i < listSubList.size(); i++) {
            ChatChannel chatChannel = listSubList.get(i);
            if (chatChannel != null && !ChannelManager.isChannelInList(chatChannel, loadedMsgChannels)) {
                if (!chatChannel.hasInitLoaded()) {
                    chatChannel.loadMoreMsg();
                }
                if (MaskWordManager.isShowGroupEnable(chatChannel)) {
                    loadedMsgChannels.add(chatChannel);
                }
            }
        }
        if (this.context != null) {
            this.context.notifyLoadMoreCompleted();
        }
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter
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

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter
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
                this.list.addAll(loadedUnreadMsgChannels);
            }
        }
        refreshOrder();
        this.context.setNoMailTipVisible(this.list.size() <= 0);
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter
    public void refreshAdapterList() {
        this.list.clear();
        if (this.context.mailReadStateChecked) {
            List<ChatChannel> loadedUnreadMsgChannels = getLoadedUnreadMsgChannels();
            if (loadedUnreadMsgChannels != null) {
                this.list.addAll(loadedUnreadMsgChannels);
            }
        } else {
            List<ChatChannel> loadedMsgChannels = getLoadedMsgChannels();
            if (loadedMsgChannels != null) {
                this.list.addAll(loadedMsgChannels);
            }
        }
        refreshOrder();
        if (this.context != null) {
            this.context.setNoMailTipVisible(this.list.size() <= 0);
        }
    }

    private List<ChatChannel> getAllMsgChannels() {
        return ChannelManager.getInstance().getAllMsgChannelById(this.channelId);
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

    private List<ChatChannel> getLoadedMsgChannels() {
        return ChannelManager.getInstance().getLoadedChannelListById(this.channelId);
    }

    private List<ChatChannel> getLoadedUnreadMsgChannels() {
        ArrayList arrayList = new ArrayList();
        for (ChatChannel chatChannel : getLoadedMsgChannels()) {
            if (chatChannel != null && chatChannel.isUnread()) {
                arrayList.add(chatChannel);
            }
        }
        return arrayList;
    }

    @Override // androidx.recyclerview.widget.RecyclerView.Adapter
    public int getItemViewType(int i) {
        int itemCount = getItemCount();
        return (itemCount <= 0 || i != itemCount - 1) ? 0 : 1;
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter, androidx.recyclerview.widget.RecyclerView.Adapter
    public RecyclerView.ViewHolder onCreateViewHolder(ViewGroup viewGroup, int i) {
        if (i == 1) {
            return new LoadMoreRecyclerViewHolder(this.inflater.inflate(R.layout.mail_loading_view, viewGroup, false));
        }
        return new MailRecyclerViewHolder(this.inflater.inflate(R.layout.recycler_mail_list_item, viewGroup, false));
    }

    @Override // com.elex.chatservice.view.recyclerrefreshview.AbstractRecyclerAdapter, androidx.recyclerview.widget.RecyclerView.Adapter
    public void onBindViewHolder(RecyclerView.ViewHolder viewHolder, int i) {
        final MailRecyclerViewHolder mailRecyclerViewHolder;
        final ChatChannel chatChannel;
        super.onBindViewHolder(viewHolder, i);
        SwipeMenuLayoutHolder swipeMenuLayoutHolder = (SwipeMenuLayoutHolder) viewHolder;
        if (swipeMenuLayoutHolder == null || swipeMenuLayoutHolder.viewHolder == null) {
            return;
        }
        if (swipeMenuLayoutHolder.viewHolder instanceof LoadMoreRecyclerViewHolder) {
            LoadMoreRecyclerViewHolder loadMoreRecyclerViewHolder = (LoadMoreRecyclerViewHolder) swipeMenuLayoutHolder.viewHolder;
            if (loadMoreRecyclerViewHolder != null) {
                if (hasMoreData() && i > 0 && i == getItemCount() - 1) {
                    loadMoreRecyclerViewHolder.loading_layout.setVisibility(0);
                    return;
                } else {
                    loadMoreRecyclerViewHolder.loading_layout.setVisibility(8);
                    return;
                }
            }
            return;
        }
        if (!(swipeMenuLayoutHolder.viewHolder instanceof MailRecyclerViewHolder) || (mailRecyclerViewHolder = (MailRecyclerViewHolder) swipeMenuLayoutHolder.viewHolder) == null || (chatChannel = (ChatChannel) getItem(i)) == null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "content", chatChannel.contentText, "channelId", chatChannel.channelID, "tableName", chatChannel.getChatTable().getTableName());
        mailRecyclerViewHolder.setContent(chatChannel, chatChannel.nameText, chatChannel.contentText, chatChannel.timeText, this.context.isInEditMode(), MailManager.getColorByChannelId(this.channelId));
        setIcon(chatChannel, mailRecyclerViewHolder.mail_icon);
        if (mailRecyclerViewHolder.mail_checkbox != null) {
            mailRecyclerViewHolder.mail_checkbox.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMsgChannelAdapter.1
                @Override // android.widget.CompoundButton.OnCheckedChangeListener
                public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                    chatChannel.checked = z;
                }
            });
        }
        if (mailRecyclerViewHolder.mail_content_layout != null) {
            mailRecyclerViewHolder.mail_content_layout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMsgChannelAdapter.2
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    if (RecyclerMsgChannelAdapter.this.context.isInEditMode()) {
                        chatChannel.checked = !r2.checked;
                        if (mailRecyclerViewHolder.mail_checkbox != null) {
                            mailRecyclerViewHolder.mail_checkbox.setChecked(chatChannel.checked);
                            return;
                        }
                        return;
                    }
                    RecyclerMsgChannelAdapter.this.context.openItem(chatChannel);
                }
            });
        }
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
                Log.d("", "Glide load image");
                return;
            } else if (AsyncImageLoader.getInstance().isCacheExistForKey(str)) {
                imageView.setImageBitmap(AsyncImageLoader.getInstance().loadBitmapFromCache(str));
                return;
            } else if (isChatroomHeadPicExist(chatChannel.channelID)) {
                imageView.setTag(chatChannel.channelID);
                AsyncImageLoader.getInstance().loadBitmapFromStore(str, new ImageLoaderListener() { // from class: com.elex.chatservice.view.recyclerrefreshview.RecyclerMsgChannelAdapter.3
                    @Override // com.elex.chatservice.image.ImageLoaderListener
                    public void onImageLoaded(Bitmap bitmap) {
                        try {
                            if (imageView.getTag() == null || !(imageView.getTag() instanceof String)) {
                                return;
                            }
                            String str2 = (String) imageView.getTag();
                            if ((!StringUtils.isNotEmpty(str2) || str2.equals(chatChannel.channelID)) && bitmap != null) {
                                ImageUtil.setImageOnUiThread(RecyclerMsgChannelAdapter.this.context, imageView, bitmap);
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
}
