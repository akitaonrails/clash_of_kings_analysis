package com.elex.chatservice.view;

import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.BaseAdapter;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.RelativeLayout;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.ChannelManager;
import com.elex.chatservice.model.ChatChannel;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserInfo;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.ChatTable;
import com.elex.chatservice.model.viewholder.ViewHolderHelper;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.CrossServiceChatHelper;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.RoundImageView;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.nineoldandroids.view.ViewHelper;
import java.util.ArrayList;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ChatRoomSettingActivity extends MyActionBarActivity {
    private RelativeLayout change_name_layout;
    private TextView chat_room_name;
    private ImageView leave_btn_arrow;
    private RelativeLayout leave_layout;
    private TextView level_text;
    private MemberGridAdapter mAdapter;
    private NewGridView member_grid_view;
    private ImageView name_btn_arrow;
    private TextView name_text;
    private TextView tip_text;
    private boolean adjustSizeCompleted = false;
    private boolean isCreate = false;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        ChatServiceController.toggleFullScreen(false, true, this);
        super.onCreate(bundle);
        LayoutInflater layoutInflater = (LayoutInflater) getSystemService("layout_inflater");
        if (ConfigManager.getInstance().needRTL()) {
            layoutInflater.inflate(R.layout.chat_room_set_fragment_ar, (ViewGroup) this.fragmentLayout, true);
        } else {
            layoutInflater.inflate(R.layout.chat_room_set_fragment, (ViewGroup) this.fragmentLayout, true);
        }
        String userMailTitle = UserManager.getInstance().getCurrentMail().opponentName;
        if (StringUtils.isNotEmpty(userMailTitle) && userMailTitle.length() > 30) {
            userMailTitle = userMailTitle.substring(0, 30) + "...";
        }
        if (ChatServiceController.getCurrentChannelType() == 2) {
            userMailTitle = ChatServiceController.getInstance().getUserMailTitle();
        }
        this.titleLabel.setText(userMailTitle);
        showRightBtn(null);
        this.member_grid_view = (NewGridView) findViewById(R.id.member_grid_view);
        MemberGridAdapter memberGridAdapter = new MemberGridAdapter(this);
        this.mAdapter = memberGridAdapter;
        this.member_grid_view.setAdapter((ListAdapter) memberGridAdapter);
        final boolean zIsCrossServiceGroup = isCrossServiceGroup();
        ImageView imageView = (ImageView) findViewById(R.id.name_btn_arrow);
        this.name_btn_arrow = imageView;
        imageView.setVisibility(zIsCrossServiceGroup ? 4 : 0);
        this.leave_btn_arrow = (ImageView) findViewById(R.id.leave_btn_arrow);
        if (ConfigManager.getInstance().needRTL()) {
            ImageView imageView2 = this.name_btn_arrow;
            if (imageView2 != null) {
                ViewHelper.setRotation(imageView2, 180.0f);
            }
            ImageView imageView3 = this.leave_btn_arrow;
            if (imageView3 != null) {
                ViewHelper.setRotation(imageView3, 180.0f);
            }
        }
        TextView textView = (TextView) findViewById(R.id.name_text);
        this.name_text = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.TEXT_NAME));
        TextView textView2 = (TextView) findViewById(R.id.chat_room_name);
        this.chat_room_name = textView2;
        textView2.setText(userMailTitle);
        RelativeLayout relativeLayout = (RelativeLayout) findViewById(R.id.change_name_layout);
        this.change_name_layout = relativeLayout;
        relativeLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (zIsCrossServiceGroup) {
                    return;
                }
                ServiceInterface.showChatRoomNameModifyActivity(ChatRoomSettingActivity.this);
            }
        });
        RelativeLayout relativeLayout2 = (RelativeLayout) findViewById(R.id.leave_layout);
        this.leave_layout = relativeLayout2;
        relativeLayout2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MenuController.quitChatRoomConfirm(ChatRoomSettingActivity.this, LanguageManager.getLangByKey("105350"));
            }
        });
        TextView textView3 = (TextView) findViewById(R.id.level_text);
        this.level_text = textView3;
        textView3.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_LEVEL_CHAT_ROOM));
        TextView textView4 = (TextView) findViewById(R.id.tip_text);
        this.tip_text = textView4;
        textView4.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_LEVEL_CHAT_ROOM));
        this.fragmentLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.3
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                ChatRoomSettingActivity.this.adjustHeight();
            }
        });
        this.isCreate = true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isCrossServiceGroup() {
        return CrossServiceChatHelper.isCrossServiceGroup(UserManager.getInstance().getCurrentMail().opponentUid);
    }

    public void refreshData() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.4
            @Override // java.lang.Runnable
            public void run() {
                ChatRoomSettingActivity.this.notifyDataChanged();
            }
        });
    }

    public void refreshChatRoomName() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.5
            @Override // java.lang.Runnable
            public void run() {
                String str = UserManager.getInstance().getCurrentMail().opponentName;
                if (StringUtils.isNotEmpty(str) && str.length() > 30) {
                    str = str.substring(0, 30) + "...";
                }
                ChatRoomSettingActivity.this.chat_room_name.setText(str);
            }
        });
    }

    public void refreshTitle() {
        runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.6
            @Override // java.lang.Runnable
            public void run() {
                String str = UserManager.getInstance().getCurrentMail().opponentName;
                if (StringUtils.isNotEmpty(str) && str.length() > 30) {
                    str = str.substring(0, 30) + "...";
                }
                ChatRoomSettingActivity.this.titleLabel.setText(str);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void adjustHeight() {
        if (ConfigManager.getInstance().scaleFontandUI && !this.adjustSizeCompleted) {
            int iDip2px = (int) (((double) ScaleUtil.dip2px(this, 50.0f)) * ConfigManager.scaleRatio * getScreenCorrectionFactor());
            NewGridView newGridView = this.member_grid_view;
            if (newGridView != null) {
                newGridView.setColumnWidth(iDip2px);
            }
            ScaleUtil.adjustTextSize(this.chat_room_name, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.name_text, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.tip_text, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.level_text, ConfigManager.scaleRatio);
            this.adjustSizeCompleted = true;
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        this.isCreate = false;
        super.onPause();
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        if (this.isCreate) {
            return;
        }
        notifyDataChanged();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void notifyDataChanged() {
        MemberGridAdapter memberGridAdapter = this.mAdapter;
        if (memberGridAdapter != null) {
            memberGridAdapter.refreshData();
            this.mAdapter.notifyDataSetChanged();
        }
    }

    public void showMemberSelectActivity() {
        ServiceInterface.showMemberSelectorActivity(this, false);
    }

    class MemberGridAdapter extends BaseAdapter {
        private static final int ITEM_TYPE_ADD = 1;
        private static final int ITEM_TYPE_DEL = 2;
        private static final int ITEM_TYPE_NORMAL = 0;
        private ChatRoomSettingActivity activity;
        private LayoutInflater inflater;
        private List<UserInfo> mDataList = null;
        private boolean isDelState = false;

        @Override // android.widget.Adapter
        public long getItemId(int i) {
            return i;
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getViewTypeCount() {
            return 3;
        }

        public MemberGridAdapter(ChatRoomSettingActivity chatRoomSettingActivity) {
            this.activity = chatRoomSettingActivity;
            this.inflater = (LayoutInflater) chatRoomSettingActivity.getSystemService("layout_inflater");
            refreshData();
        }

        public void refreshData() {
            this.isDelState = false;
            List<UserInfo> list = this.mDataList;
            if (list == null) {
                this.mDataList = new ArrayList();
            } else {
                list.clear();
            }
            boolean zIsCrossServiceGroup = ChatRoomSettingActivity.this.isCrossServiceGroup();
            ChatChannel channel = ChannelManager.getInstance().getChannel(ChatTable.createChatTable(zIsCrossServiceGroup ? 11 : 3, UserManager.getInstance().getCurrentMail().opponentUid));
            if (channel != null && channel.memberUidArray != null && channel.memberUidArray.size() > 0) {
                for (String str : channel.memberUidArray) {
                    if (StringUtils.isNotEmpty(str)) {
                        UserManager.checkUser(str, "", 0);
                        UserInfo user = UserManager.getInstance().getUser(str);
                        if (user != null && !user.isAccountDestroy()) {
                            this.mDataList.add(user);
                        }
                    }
                }
            }
            if (this.mDataList.size() == 0 && UserManager.getInstance().getCurrentUser() != null) {
                this.mDataList.add(UserManager.getInstance().getCurrentUser());
            }
            if (!CrossServiceChatHelper.isCrossServiceGroup(channel)) {
                UserInfo userInfo = new UserInfo();
                userInfo.btnType = 1;
                this.mDataList.add(userInfo);
            }
            String chatRoomFounderByKey = ChannelManager.getInstance().getChatRoomFounderByKey(UserManager.getInstance().getCurrentMail().opponentUid);
            if (this.mDataList.size() > 2 && StringUtils.isNotEmpty(chatRoomFounderByKey) && StringUtils.isNotEmpty(UserManager.getInstance().getCurrentUserId()) && UserManager.getInstance().getCurrentUserId().equals(chatRoomFounderByKey) && !zIsCrossServiceGroup) {
                UserInfo userInfo2 = new UserInfo();
                userInfo2.btnType = 2;
                this.mDataList.add(userInfo2);
            }
        }

        @Override // android.widget.Adapter
        public int getCount() {
            List<UserInfo> list = this.mDataList;
            if (list != null) {
                return list.size();
            }
            return 0;
        }

        @Override // android.widget.Adapter
        public Object getItem(int i) {
            List<UserInfo> list = this.mDataList;
            if (list == null || i < 0 || i >= list.size()) {
                return null;
            }
            return this.mDataList.get(i);
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getItemViewType(int i) {
            UserInfo userInfo;
            if (i < 0 || i >= this.mDataList.size() || (userInfo = this.mDataList.get(i)) == null) {
                return -1;
            }
            return userInfo.btnType;
        }

        private void adjustTextSize(View view) {
            TextView textView = (TextView) ViewHolderHelper.get(view, R.id.name);
            if (textView != null) {
                ScaleUtil.adjustTextSize(textView, ConfigManager.scaleRatio);
            }
        }

        private void adjustSize(View view, int i) {
            ImageView imageView;
            if (view == null || !ConfigManager.getInstance().scaleFontandUI || ConfigManager.scaleRatio <= 0.0d) {
                return;
            }
            adjustTextSize(view);
            int iDip2px = (int) (((double) ScaleUtil.dip2px(this.activity, 50.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            if (i != 0) {
                if ((i == 1 || i == 2) && (imageView = (ImageView) ViewHolderHelper.get(view, R.id.member_btn)) != null) {
                    LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) imageView.getLayoutParams();
                    layoutParams.width = iDip2px;
                    layoutParams.height = iDip2px;
                    imageView.setLayoutParams(layoutParams);
                    return;
                }
                return;
            }
            FrameLayout frameLayout = (FrameLayout) ViewHolderHelper.get(view, R.id.member_head_layout);
            if (frameLayout != null) {
                LinearLayout.LayoutParams layoutParams2 = (LinearLayout.LayoutParams) frameLayout.getLayoutParams();
                layoutParams2.width = iDip2px;
                layoutParams2.height = iDip2px;
                frameLayout.setLayoutParams(layoutParams2);
            }
            int iDip2px2 = (int) (((double) ScaleUtil.dip2px(this.activity, 20.0f)) * ConfigManager.scaleRatio * this.activity.getScreenCorrectionFactor());
            ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.member_single_del_btn);
            if (imageView2 != null) {
                FrameLayout.LayoutParams layoutParams3 = (FrameLayout.LayoutParams) imageView2.getLayoutParams();
                layoutParams3.width = iDip2px2;
                layoutParams3.height = iDip2px2;
                imageView2.setLayoutParams(layoutParams3);
            }
        }

        @Override // android.widget.Adapter
        public View getView(int i, View view, ViewGroup viewGroup) {
            ImageView imageView;
            int itemViewType = getItemViewType(i);
            if (view == null) {
                if (itemViewType == 0) {
                    view = this.inflater.inflate(R.layout.item_chat_room_member, viewGroup, false);
                } else if (itemViewType == 1 || itemViewType == 2) {
                    view = this.inflater.inflate(R.layout.item_chat_room_member_btn, viewGroup, false);
                }
                adjustSize(view, itemViewType);
            }
            final UserInfo userInfo = (UserInfo) getItem(i);
            if (userInfo == null) {
                return view;
            }
            if (itemViewType == 0) {
                ImageUtil.setHeadImage(this.activity, userInfo.headPic, (RoundImageView) ViewHolderHelper.get(view, R.id.headImage), userInfo);
                ImageView imageView2 = (ImageView) ViewHolderHelper.get(view, R.id.member_single_del_btn);
                if (this.isDelState && !userInfo.uid.equals(UserManager.getInstance().getCurrentUserId())) {
                    imageView2.setVisibility(0);
                } else {
                    imageView2.setVisibility(8);
                }
                imageView2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.MemberGridAdapter.1
                    @Override // android.view.View.OnClickListener
                    public void onClick(View view2) {
                        if (ECGUtils.customWebSocketEnable()) {
                            WebSocketManager.getInstance().roomGroupKick(UserManager.getInstance().getCurrentMail().opponentUid, userInfo.uid);
                        } else {
                            JniController.getInstance().excuteJNIVoidMethod("kickChatRoomMember", new Object[]{UserManager.getInstance().getCurrentMail().opponentUid, userInfo.userName, userInfo.uid});
                        }
                    }
                });
                ((TextView) ViewHolderHelper.get(view, R.id.name)).setText(userInfo.userName);
            } else if ((itemViewType == 1 || itemViewType == 2) && (imageView = (ImageView) ViewHolderHelper.get(view, R.id.member_btn)) != null) {
                if (itemViewType == 1) {
                    imageView.setImageDrawable(this.activity.getResources().getDrawable(R.drawable.member_add));
                    imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.MemberGridAdapter.2
                        @Override // android.view.View.OnClickListener
                        public void onClick(View view2) {
                            MemberGridAdapter.this.isDelState = false;
                            MemberGridAdapter.this.activity.showMemberSelectActivity();
                        }
                    });
                } else if (itemViewType == 2) {
                    if (!this.isDelState) {
                        imageView.setImageDrawable(this.activity.getResources().getDrawable(R.drawable.member_del));
                    } else {
                        imageView.setImageDrawable(this.activity.getResources().getDrawable(R.drawable.btn_comfirm));
                    }
                    imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.ChatRoomSettingActivity.MemberGridAdapter.3
                        @Override // android.view.View.OnClickListener
                        public void onClick(View view2) {
                            MemberGridAdapter.this.isDelState = !r2.isDelState;
                            MemberGridAdapter.this.notifyDataSetChanged();
                        }
                    });
                }
            }
            return view;
        }
    }
}
