package com.elex.timeline.view;

import android.content.Intent;
import android.graphics.Rect;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.View;
import android.view.ViewTreeObserver;
import android.widget.EditText;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.Toast;
import androidx.activity.result.ActivityResult;
import androidx.activity.result.ActivityResultCallback;
import androidx.activity.result.contract.ActivityResultContracts;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.viewpager.widget.ViewPager;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.optc.log.SharePrefrenceUtil;
import com.elex.timeline.R;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.HttpController;
import com.elex.timeline.manager.TimeLineDot;
import com.elex.timeline.manager.TimelineCallback;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.CommentConfig;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.utils.CommonUtils;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.view.adapter.ViewPagerAdapter;
import com.elex.timeline.view.fragment.BaseFragment;
import com.elex.timeline.view.fragment.MainFragment;
import com.elex.timeline.view.fragment.MyCenterFragment;
import com.elex.timeline.widget.alphatabs.AlphaTabsIndicator;
import com.elex.timeline.widget.alphatabs.OnTabChangedListner;
import com.facebook.internal.NativeProtocol;
import java.util.ArrayList;
import java.util.List;
import pub.devrel.easypermissions.EasyPermissions;

/* JADX INFO: loaded from: classes3.dex */
public class MainActivity extends BaseActivity implements EasyPermissions.PermissionCallbacks {
    private static final int REQUEST_IMAGE = 1001;
    private static final String TAG = "MainActivity";
    private ViewPagerAdapter adapter;
    private AlphaTabsIndicator alphaTabsIndicator;
    private View bodyLayout;
    public CommentConfig commentConfig;
    private int currentKeyboardH;
    public EditText editText;
    public LinearLayout edittextbody;
    private long enterTime;
    private List<BaseFragment> fragments;
    public LinearLayoutManager linearLayoutManager;
    private ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener;
    public ImageView sendIv;
    private ViewPager viewpager;

    @Override // pub.devrel.easypermissions.EasyPermissions.PermissionCallbacks
    public void onPermissionsGranted(int i, List<String> list) {
    }

    @Override // com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        TimeLineDot.dotStartTime();
        setContentView(R.layout.activity_main);
        this.enterTime = System.currentTimeMillis();
        this.bodyLayout = findViewById(R.id.viewpager);
        this.edittextbody = (LinearLayout) findViewById(R.id.editTextBodyLl);
        this.editText = (EditText) findViewById(R.id.circleEt);
        this.sendIv = (ImageView) findViewById(R.id.sendIv);
        this.viewpager = (ViewPager) findViewById(R.id.viewpager);
        this.alphaTabsIndicator = (AlphaTabsIndicator) findViewById(R.id.tab_indicator);
        ((ImageButton) findViewById(R.id.fab)).setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.MainActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MainActivity.this.startActivity(new Intent(MainActivity.this.getApplicationContext(), (Class<?>) ReleaseBbsActivity.class));
            }
        });
        initPermission();
        initData();
        if (getPackageName().contains("inner")) {
            HttpController.getInstance().setAppId(FirebaseManager.APP_ID_TEST);
        } else {
            HttpController.getInstance().setAppId(FirebaseManager.APP_ID);
        }
        if (UserManager.getInstance().user == null) {
            finish();
            return;
        }
        if (ECGUtils.timeLineRegulationEnable()) {
            final int i = SharePrefrenceUtil.getInt(getApplicationContext(), "timeline_rule" + UserManager.getInstance().user.getUid(), 0);
            FirebaseManager.getInstance(getApplicationContext()).getRuleVersion(new IDataChange<Integer>() { // from class: com.elex.timeline.view.MainActivity.2
                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(Integer num) {
                    Intent intent = new Intent(MainActivity.this, (Class<?>) PrivatePolicyActivity.class);
                    intent.putExtra("version", num);
                    if (i < num.intValue()) {
                        MainActivity.this.registerForActivityResult(new ActivityResultContracts.StartActivityForResult(), new ActivityResultCallback<ActivityResult>() { // from class: com.elex.timeline.view.MainActivity.2.1
                            @Override // androidx.activity.result.ActivityResultCallback
                            public void onActivityResult(ActivityResult activityResult) {
                                if (activityResult.getResultCode() != -1) {
                                    MainActivity.this.finish();
                                }
                            }
                        }).launch(intent);
                    }
                }
            });
        }
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onResume() {
        super.onResume();
        setViewTreeObserver();
    }

    @Override // androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onPause() {
        super.onPause();
        ViewTreeObserver viewTreeObserver = this.bodyLayout.getViewTreeObserver();
        ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener = this.onGlobalLayoutListener;
        if (onGlobalLayoutListener != null) {
            viewTreeObserver.removeOnGlobalLayoutListener(onGlobalLayoutListener);
        }
    }

    @Override // androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        TimeLineDot.dotEndTime();
    }

    public void updateEditTextBodyVisible(int i, CommentConfig commentConfig) {
        this.commentConfig = commentConfig;
        this.edittextbody.setVisibility(i);
        measureCircleItemHighAndCommentItemOffset(commentConfig);
        if (i == 0) {
            this.editText.requestFocus();
            CommonUtils.showSoftInput(this.editText.getContext(), this.editText);
        } else if (8 == i) {
            CommonUtils.hideSoftInput(this.editText.getContext(), this.editText);
        }
    }

    private void measureCircleItemHighAndCommentItemOffset(CommentConfig commentConfig) {
        if (commentConfig == null) {
            return;
        }
        this.linearLayoutManager.getChildAt(commentConfig.circlePosition - this.linearLayoutManager.findFirstVisibleItemPosition());
    }

    private void setViewTreeObserver() {
        ViewTreeObserver viewTreeObserver = this.bodyLayout.getViewTreeObserver();
        ViewTreeObserver.OnGlobalLayoutListener onGlobalLayoutListener = new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.timeline.view.MainActivity.3
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                Rect rect = new Rect();
                MainActivity.this.bodyLayout.getWindowVisibleDisplayFrame(rect);
                int statusBarHeight = MainActivity.this.getStatusBarHeight();
                int height = MainActivity.this.bodyLayout.getRootView().getHeight();
                if (rect.top != statusBarHeight) {
                    rect.top = statusBarHeight;
                }
                int i = height - (rect.bottom - rect.top);
                if (i == MainActivity.this.currentKeyboardH) {
                    return;
                }
                MainActivity.this.currentKeyboardH = i;
                if (i < 150) {
                    MainActivity.this.updateEditTextBodyVisible(8, null);
                } else {
                    if (MainActivity.this.linearLayoutManager == null || MainActivity.this.commentConfig == null) {
                        return;
                    }
                    MainActivity.this.linearLayoutManager.scrollToPositionWithOffset(MainActivity.this.commentConfig.circlePosition, 0);
                }
            }
        };
        this.onGlobalLayoutListener = onGlobalLayoutListener;
        viewTreeObserver.addOnGlobalLayoutListener(onGlobalLayoutListener);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int getStatusBarHeight() {
        Rect rect = new Rect();
        getWindow().getDecorView().getWindowVisibleDisplayFrame(rect);
        return rect.top;
    }

    private void initPermission() {
        String[] strArr = {"android.permission.WRITE_EXTERNAL_STORAGE", "android.permission.READ_EXTERNAL_STORAGE"};
        if (EasyPermissions.hasPermissions(this, strArr)) {
            return;
        }
        EasyPermissions.requestPermissions(this, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PERMISSION_REQUEST), 100, strArr);
    }

    private void initData() {
        this.fragments = new ArrayList(3);
        MainFragment mainFragment = new MainFragment();
        Bundle bundle = new Bundle();
        bundle.putString("title", "music");
        mainFragment.setArguments(bundle);
        MyCenterFragment myCenterFragment = new MyCenterFragment();
        Bundle bundle2 = new Bundle();
        bundle2.putString("title", NativeProtocol.AUDIENCE_FRIENDS);
        myCenterFragment.setArguments(bundle2);
        this.fragments.add(mainFragment);
        this.fragments.add(myCenterFragment);
        ViewPagerAdapter viewPagerAdapter = new ViewPagerAdapter(getSupportFragmentManager(), this.fragments);
        this.adapter = viewPagerAdapter;
        this.viewpager.setAdapter(viewPagerAdapter);
        this.alphaTabsIndicator.setViewPager(this.viewpager);
        this.alphaTabsIndicator.setOnTabChangedListner(new OnTabChangedListner() { // from class: com.elex.timeline.view.MainActivity.4
            @Override // com.elex.timeline.widget.alphatabs.OnTabChangedListner
            public void onTabSelected(int i) {
                if (i == 1 && (MainActivity.this.fragments.get(1) instanceof MyCenterFragment)) {
                    ((MyCenterFragment) MainActivity.this.fragments.get(1)).refresh();
                }
            }
        });
        this.sendIv.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.MainActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                String strTrim = MainActivity.this.editText.getText().toString().trim();
                if (TextUtils.isEmpty(strTrim)) {
                    Toast.makeText(MainActivity.this, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_COMMENT_EMPTY_TIPS), 0).show();
                    return;
                }
                if (MainActivity.this.commentConfig == null) {
                    return;
                }
                CommentItem commentItem = new CommentItem();
                commentItem.setTopicId(MainActivity.this.commentConfig.topicId);
                commentItem.setCreateUid(UserManager.getInstance().user.getUid());
                commentItem.setCreateTime(System.currentTimeMillis());
                commentItem.setCommentContent(strTrim);
                final int i = MainActivity.this.commentConfig.circlePosition;
                final String str = MainActivity.this.commentConfig.topicId;
                HttpController.getInstance().addComment(commentItem, new TimelineCallback() { // from class: com.elex.timeline.view.MainActivity.5.1
                    @Override // com.elex.timeline.manager.TimelineCallback
                    public void onFailed(int i2, String str2) {
                    }

                    @Override // com.elex.timeline.manager.TimelineCallback
                    public void onFinish() {
                    }

                    @Override // com.elex.timeline.manager.TimelineCallback
                    public void onSuccess(String str2) {
                        MainActivity.this.editText.setText("");
                        MainActivity.this.updateEditTextBodyVisible(8, null);
                        if (MainActivity.this.fragments.get(0) instanceof MainFragment) {
                            ((MainFragment) MainActivity.this.fragments.get(0)).addCommentCallBack(i, str);
                        }
                    }
                });
            }
        });
    }

    @Override // pub.devrel.easypermissions.EasyPermissions.PermissionCallbacks
    public void onPermissionsDenied(int i, List<String> list) {
        Toast.makeText(this, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PERMISSION_REJECT), 1).show();
    }
}
