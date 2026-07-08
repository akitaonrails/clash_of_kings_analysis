package com.elex.chatservice.view.lbs;

import android.graphics.Point;
import android.graphics.drawable.Drawable;
import android.location.Location;
import android.location.LocationListener;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.ListView;
import android.widget.RelativeLayout;
import android.widget.TextView;
import android.widget.Toast;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.NearByManager;
import com.elex.chatservice.model.NearByUserInfo;
import com.elex.chatservice.net.WebSocketManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class NearByActivity extends MyActionBarActivity {
    private static boolean dataChanged = false;
    private static int lastScrollX = -1;
    private static int lastScrollY = -1;
    private Button confirmBtn;
    private Button leave_nearby_btn;
    private ListView near_by_listView;
    private RelativeLayout near_by_list_layout;
    private TextView nearby_today_like_num;
    private TextView noBodyTip;
    private Button noBtn;
    private Button open_locationBtn;
    private LinearLayout open_location_layout;
    private TextView open_location_tip;
    private LinearLayout permission_layout;
    private TextView permission_request_tip;
    public NearByAdapter adapter = null;
    private boolean adjustSizeCompleted = false;
    private LocationListener locationListener = new LocationListener() { // from class: com.elex.chatservice.view.lbs.NearByActivity.7
        @Override // android.location.LocationListener
        public void onProviderDisabled(String str) {
        }

        @Override // android.location.LocationListener
        public void onProviderEnabled(String str) {
        }

        @Override // android.location.LocationListener
        public void onStatusChanged(String str, int i, Bundle bundle) {
        }

        @Override // android.location.LocationListener
        public void onLocationChanged(Location location) {
            if (location != null) {
                WebSocketManager.getInstance().uploadLocation(Double.toString(location.getLongitude()), Double.toString(location.getLatitude()));
            }
        }
    };

    public boolean isGpsOpen() {
        return false;
    }

    public boolean isNetworkOpen() {
        return false;
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        ChatServiceController.toggleFullScreen(true, true, this);
        super.onCreate(bundle);
        ((LayoutInflater) getSystemService("layout_inflater")).inflate(R.layout.cs__nearby_list_activity, (ViewGroup) this.fragment_holder, true);
        this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_NEARBY));
        showRightBtn(this.nearby_btn_layout);
        this.showNearbyMsgBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.lbs.NearByActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                NearByManager.getInstance().setEnter_list_type(1);
                LogUtil.trackNearby("nearby_msg_btn_click");
                ServiceInterface.showSecondChannelList(2, MailManager.CHANNELID_NEAR_BY, true);
            }
        });
        this.near_by_listView = (ListView) findViewById(R.id.near_by_listView);
        this.noBodyTip = (TextView) findViewById(R.id.noBodyTip);
        this.nearby_today_like_num = (TextView) findViewById(R.id.nearby_today_like_num);
        if (MailManager.nearbyLikeEnable) {
            this.nearby_today_like_num.setVisibility(0);
            this.nearby_today_like_num.setText(LanguageManager.getLangByKey(LanguageKeys.NEARBY_LIKE_NUM_TEXT, "" + NearByManager.getInstance().getTodayLikeNum()));
        } else {
            this.nearby_today_like_num.setVisibility(8);
        }
        this.noBodyTip.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SEARCH_NEARBY_USER));
        TextView textView = (TextView) findViewById(R.id.permission_request_tip);
        this.permission_request_tip = textView;
        textView.setText(LanguageManager.getLangByKey(LanguageKeys.PERMISSION_EXPLAIN_NEARBY));
        this.permission_layout = (LinearLayout) findViewById(R.id.permission_layout);
        this.open_location_layout = (LinearLayout) findViewById(R.id.open_location_layout);
        this.open_locationBtn = (Button) findViewById(R.id.open_locationBtn);
        TextView textView2 = (TextView) findViewById(R.id.open_location_tip);
        this.open_location_tip = textView2;
        textView2.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_OPEN_LOCATION));
        this.open_locationBtn.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_OPEN_LOCATION));
        this.confirmBtn = (Button) findViewById(R.id.confirmBtn);
        this.noBtn = (Button) findViewById(R.id.noBtn);
        this.confirmBtn.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_YES));
        this.noBtn.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_NO));
        this.near_by_list_layout = (RelativeLayout) findViewById(R.id.near_by_list_layout);
        Button button = (Button) findViewById(R.id.leave_nearby_btn);
        this.leave_nearby_btn = button;
        button.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_CLEAR_LOCATION));
        this.near_by_listView.setDivider(null);
        NearByAdapter nearByAdapter = new NearByAdapter(this);
        this.adapter = nearByAdapter;
        this.near_by_listView.setAdapter((ListAdapter) nearByAdapter);
        Drawable repeatingBG = ImageUtil.getRepeatingBG(this, R.drawable.near_by_bg);
        if (repeatingBG != null) {
            this.fragmentLayout.setBackground(repeatingBG);
        }
        restorePosition();
        refreshView(true);
        this.open_locationBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.lbs.NearByActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (NearByManager.getInstance().isClearLocation()) {
                    NearByActivity.this.uploadLocation();
                } else {
                    LogUtil.trackNearby("nearby_settingLocation");
                    NearByManager.getInstance().gotoLocServiceSettings(NearByActivity.this);
                }
            }
        });
        this.leave_nearby_btn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.lbs.NearByActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MenuController.showClearLocationConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_CLEAR_LOCATION));
            }
        });
        this.confirmBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.lbs.NearByActivity.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                LogUtil.trackNearby("nearby_permission_agree");
                if (PermissionManager.getInstance().checkLocationPermissions()) {
                    NearByManager.getInstance().onPermissionGot();
                }
            }
        });
        this.noBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.lbs.NearByActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                LogUtil.trackNearby("nearby_permission_reject");
            }
        });
        this.fragmentLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.lbs.NearByActivity.6
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                NearByActivity.this.adjustHeight();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshView(boolean z) {
        if (!PermissionManager.isLocationPermissionsAvaiable() && !NearByManager.getInstance().isPermissionGot()) {
            this.open_location_layout.setVisibility(8);
            this.noBodyTip.setVisibility(8);
            this.permission_layout.setVisibility(0);
            this.near_by_list_layout.setVisibility(8);
            return;
        }
        this.permission_layout.setVisibility(8);
        if (!isNetworkOpen() && !isGpsOpen()) {
            this.open_location_layout.setVisibility(0);
            this.noBodyTip.setVisibility(8);
            this.near_by_list_layout.setVisibility(8);
            LogUtil.trackNearby("nearby_system_location_closed");
            return;
        }
        if (!NearByManager.getInstance().isHasUploadLocation() || !NearByManager.getInstance().isHasSearchNearByUser()) {
            if (!NearByManager.getInstance().isHasUploadLocation()) {
                uploadLocation();
            }
            if (!NearByManager.getInstance().isHasSearchNearByUser()) {
                WebSocketManager.getInstance().getNearByUserList();
                this.open_location_layout.setVisibility(8);
                this.noBodyTip.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_SEARCH_NEARBY_USER));
                this.noBodyTip.setVisibility(0);
                this.near_by_list_layout.setVisibility(8);
            }
            LogUtil.trackNearby("nearby_system_location_opened");
            return;
        }
        this.open_location_layout.setVisibility(8);
        LogUtil.trackNearby("nearby_system_location_opened");
        List<NearByUserInfo> nearByUserArray = NearByManager.getInstance().getNearByUserArray();
        if (nearByUserArray == null || nearByUserArray.size() <= 0) {
            this.noBodyTip.setText(LanguageManager.getLangByKey(LanguageKeys.TIP_NEARBY_NO_BODY));
            this.noBodyTip.setVisibility(0);
            this.near_by_list_layout.setVisibility(8);
        } else {
            this.noBodyTip.setVisibility(8);
            this.near_by_list_layout.setVisibility(0);
        }
        if (z) {
            uploadLocation();
        }
    }

    public void uploadLocation() {
        Toast.makeText(this, "没有可用的位置提供器", 0).show();
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        refreshView(false);
        refreshNearbyUnreadCount();
        NearByAdapter nearByAdapter = this.adapter;
        if (nearByAdapter != null) {
            nearByAdapter.refreshNearByData();
        }
    }

    protected void restorePosition() {
        int i = lastScrollX;
        int i2 = lastScrollY;
        if (i != -1) {
            this.near_by_listView.setSelectionFromTop(i, i2);
        }
        lastScrollY = -1;
        lastScrollX = -1;
    }

    public void saveState() {
        if (getCurrentPos() != null) {
            lastScrollX = getCurrentPos().x;
            lastScrollY = getCurrentPos().y;
        }
    }

    protected Point getCurrentPos() {
        ListView listView = this.near_by_listView;
        if (listView == null) {
            return null;
        }
        int firstVisiblePosition = listView.getFirstVisiblePosition();
        View childAt = this.near_by_listView.getChildAt(0);
        return new Point(firstVisiblePosition, childAt != null ? childAt.getTop() - this.near_by_listView.getPaddingTop() : 0);
    }

    public void notifyDataSetChanged() {
        if (ChatServiceController.getNearByListActivity() != null) {
            ChatServiceController.getNearByListActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.view.lbs.NearByActivity.8
                @Override // java.lang.Runnable
                public void run() {
                    NearByActivity.this.refreshView(false);
                    NearByActivity.this.refreshNearbyData();
                }
            });
        }
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            if (this.adjustSizeCompleted) {
                return;
            }
            this.adjustSizeCompleted = true;
        } else {
            if (this.adjustSizeCompleted) {
                return;
            }
            ScaleUtil.adjustTextSize(this.confirmBtn, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.noBtn, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.open_locationBtn, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.noBodyTip, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.open_location_tip, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.permission_request_tip, ConfigManager.scaleRatio);
            ScaleUtil.adjustTextSize(this.nearby_today_like_num, ConfigManager.scaleRatio);
            this.adjustSizeCompleted = true;
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
    }

    public void refreshNearbyData() {
        if (MailManager.nearbyLikeEnable) {
            this.nearby_today_like_num.setVisibility(0);
            this.nearby_today_like_num.setText(LanguageManager.getLangByKey(LanguageKeys.NEARBY_LIKE_NUM_TEXT, "" + NearByManager.getInstance().getTodayLikeNum()));
        } else {
            this.nearby_today_like_num.setVisibility(8);
        }
        NearByAdapter nearByAdapter = this.adapter;
        if (nearByAdapter != null) {
            nearByAdapter.refreshNearByData();
        }
    }
}
