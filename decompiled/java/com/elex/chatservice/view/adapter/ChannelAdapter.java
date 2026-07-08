package com.elex.chatservice.view.adapter;

import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ImageView;
import androidx.fragment.app.FragmentActivity;
import com.bumptech.glide.Glide;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.gswitch.Constant;
import com.elex.chatservice.gswitch.SwitchManager;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.image.ImageLoaderListener;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.util.BitmapUtil;
import com.elex.chatservice.util.CombineBitmapManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.view.ChannelListActivity;
import com.elex.chatservice.view.ChannelListFragment;
import com.elex.timeline.view.ImagePagerActivity;
import java.io.File;
import java.util.ArrayList;
import java.util.concurrent.ConcurrentHashMap;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChannelAdapter extends AbstractMailListAdapter {
    private ConcurrentHashMap<String, Bitmap> chatroomHeadImages;
    private boolean chatroomHeadImagesLoading;
    private int customPicLoadingCnt;

    public String getChatroomHeadPicFile(String str) {
        return str;
    }

    public ChannelAdapter(ChannelListActivity channelListActivity, ChannelListFragment channelListFragment) {
        super(channelListActivity, channelListFragment);
        this.chatroomHeadImagesLoading = false;
    }

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter, android.widget.Adapter
    public View getView(int i, View view, ViewGroup viewGroup) {
        try {
            view = super.getView(i, view, viewGroup);
            ChatChannel chatChannel = (ChatChannel) getItem(i);
            if (chatChannel != null) {
                LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "channelAdapter", "channelID nameText", chatChannel.nameText, ImagePagerActivity.INTENT_POSITION, Integer.valueOf(i));
                CategoryViewHolder categoryViewHolder = (CategoryViewHolder) view.getTag();
                categoryViewHolder.setContent(this.context, chatChannel, true, null, chatChannel.nameText, chatChannel.contentText, chatChannel.timeText, this.fragment.isInEditMode(), i, (ChatServiceController.isNewMailUIEnable && (this instanceof MsgChannelAdapter)) ? MailManager.getColorByChannelId(((MsgChannelAdapter) this).mChannelId) : 0);
                setIcon(chatChannel, categoryViewHolder.item_icon);
                refreshMenu();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return view;
    }

    private synchronized void setIcon(final ChatChannel chatChannel, final ImageView imageView) {
        UserInfo user;
        if (chatChannel.channelType == 3 || chatChannel.channelType == 11) {
            if (this.chatroomHeadImagesLoading) {
                return;
            }
            if (chatChannel.memberUidArray != null && chatChannel.memberUidArray.size() != 0) {
                String str = getChatroomHeadPicPath() + getChatroomHeadPicFile(chatChannel.channelID);
                if (!chatChannel.isMemberUidChanged) {
                    if (SwitchManager.isEnable(Constant.CHAT_IMAGE_LOAD_OPT)) {
                        Glide.with((FragmentActivity) this.context).load(str).into(imageView);
                    } else if (AsyncImageLoader.getInstance().isCacheExistForKey(str)) {
                        imageView.setImageBitmap(AsyncImageLoader.getInstance().loadBitmapFromCache(str));
                        return;
                    } else if (isChatroomHeadPicExist(chatChannel.channelID)) {
                        imageView.setTag(chatChannel.channelID);
                        AsyncImageLoader.getInstance().loadBitmapFromStore(str, new ImageLoaderListener() { // from class: com.elex.chatservice.view.adapter.ChannelAdapter.1
                            @Override // com.elex.chatservice.image.ImageLoaderListener
                            public void onImageLoaded(Bitmap bitmap) {
                                try {
                                    if (imageView.getTag() == null || !(imageView.getTag() instanceof String)) {
                                        return;
                                    }
                                    String str2 = (String) imageView.getTag();
                                    if ((!StringUtils.isNotEmpty(str2) || str2.equals(chatChannel.channelID)) && bitmap != null) {
                                        ImageUtil.setImageOnUiThread(ChannelAdapter.this.context, imageView, bitmap);
                                    }
                                } catch (Exception e) {
                                    e.printStackTrace();
                                }
                            }
                        });
                        return;
                    }
                }
                this.chatroomHeadImages = new ConcurrentHashMap<>();
                this.customPicLoadingCnt = 0;
                this.chatroomHeadImagesLoading = true;
                ArrayList arrayList = new ArrayList();
                for (int i = 0; i < chatChannel.memberUidArray.size(); i++) {
                    UserInfo user2 = UserManager.getInstance().getUser(chatChannel.memberUidArray.get(i));
                    if (user2 != null) {
                        arrayList.add(user2);
                    }
                    if (arrayList.size() >= 9) {
                        break;
                    }
                }
                imageView.setTag(chatChannel.channelID);
                for (int i2 = 0; i2 < arrayList.size(); i2++) {
                    final UserInfo userInfo = (UserInfo) arrayList.get(i2);
                    Bitmap bitmapDecodeResource = BitmapFactory.decodeResource(this.context.getResources(), ImageUtil.getHeadResId(this.context, userInfo.headPic));
                    if (bitmapDecodeResource != null) {
                        this.chatroomHeadImages.put(userInfo.uid, bitmapDecodeResource);
                    }
                    if (userInfo.isCustomHeadImage()) {
                        this.customPicLoadingCnt++;
                        ImageUtil.getDynamicPic(userInfo.getCustomHeadPicUrl(), userInfo.getCustomHeadPic(), new ImageLoaderListener() { // from class: com.elex.chatservice.view.adapter.ChannelAdapter.2
                            @Override // com.elex.chatservice.image.ImageLoaderListener
                            public void onImageLoaded(Bitmap bitmap) {
                                ChannelAdapter.this.onCustomImageLoaded(chatChannel, userInfo.uid, bitmap, imageView);
                            }
                        });
                    }
                }
                if (this.customPicLoadingCnt == 0) {
                    generateCombinePic(chatChannel, imageView);
                }
            }
            imageView.setImageDrawable(this.context.getResources().getDrawable(R.drawable.mail_pic_flag_31));
            return;
        }
        if (chatChannel.channelType == 2) {
            user = chatChannel.channelShowUserInfo;
        } else {
            user = chatChannel.showItem != null ? chatChannel.showItem.getUser() : null;
        }
        ImageUtil.setHeadImage(this.context, chatChannel.channelIcon, imageView, user);
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Removed duplicated region for block: B:7:0x0010 A[Catch: all -> 0x0015, TRY_LEAVE, TryCatch #0 {, blocks: (B:4:0x0003, B:5:0x0008, B:7:0x0010), top: B:13:0x0003 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public synchronized void onCustomImageLoaded(com.elex.chatservice.model.ChatChannel r2, java.lang.String r3, android.graphics.Bitmap r4, android.widget.ImageView r5) {
        /*
            r1 = this;
            monitor-enter(r1)
            if (r4 == 0) goto L8
            java.util.concurrent.ConcurrentHashMap<java.lang.String, android.graphics.Bitmap> r0 = r1.chatroomHeadImages     // Catch: java.lang.Throwable -> L15
            r0.put(r3, r4)     // Catch: java.lang.Throwable -> L15
        L8:
            int r3 = r1.customPicLoadingCnt     // Catch: java.lang.Throwable -> L15
            int r3 = r3 + (-1)
            r1.customPicLoadingCnt = r3     // Catch: java.lang.Throwable -> L15
            if (r3 != 0) goto L13
            r1.generateCombinePic(r2, r5)     // Catch: java.lang.Throwable -> L15
        L13:
            monitor-exit(r1)
            return
        L15:
            r2 = move-exception
            monitor-exit(r1)     // Catch: java.lang.Throwable -> L15
            throw r2
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.view.adapter.ChannelAdapter.onCustomImageLoaded(com.elex.chatservice.model.ChatChannel, java.lang.String, android.graphics.Bitmap, android.widget.ImageView):void");
    }

    private void generateCombinePic(ChatChannel chatChannel, ImageView imageView) {
        this.chatroomHeadImagesLoading = false;
        ArrayList<Bitmap> arrayList = new ArrayList<>();
        for (String str : this.chatroomHeadImages.keySet()) {
            if (StringUtils.isNotEmpty(str) && this.chatroomHeadImages.get(str) != null) {
                arrayList.add(this.chatroomHeadImages.get(str));
            }
        }
        Bitmap combinedBitmap = CombineBitmapManager.getInstance().getCombinedBitmap(arrayList);
        if (combinedBitmap != null) {
            try {
                if (StringUtils.isNotEmpty(chatChannel.channelID) && getChatroomHeadPicPath() != null) {
                    BitmapUtil.saveMyBitmap(combinedBitmap, getChatroomHeadPicPath(), getChatroomHeadPicFile(chatChannel.channelID));
                    if (chatChannel.isMemberUidChanged) {
                        chatChannel.isMemberUidChanged = false;
                        AsyncImageLoader.removeMemoryCache(getChatroomHeadPicPath() + getChatroomHeadPicFile(chatChannel.channelID));
                    }
                }
            } catch (Exception e) {
                LogUtil.printException(e);
            }
        }
        if (imageView.getTag() == null || !(imageView.getTag() instanceof String)) {
            return;
        }
        String str2 = (String) imageView.getTag();
        if ((!StringUtils.isNotEmpty(str2) || str2.equals(chatChannel.channelID)) && combinedBitmap != null) {
            ImageUtil.setImageOnUiThread(this.context, imageView, combinedBitmap);
        }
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

    @Override // com.elex.chatservice.view.adapter.AbstractMailListAdapter, android.widget.BaseAdapter, android.widget.Adapter
    public int getItemViewType(int i) {
        ChannelListItem item = getItem(i);
        return (item == null || item.isUnread()) ? 2 : 1;
    }
}
