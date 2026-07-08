package com.elex.timeline.view;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.View;
import android.widget.AdapterView;
import android.widget.Button;
import android.widget.GridView;
import android.widget.ListAdapter;
import android.widget.TextView;
import android.widget.Toast;
import com.elex.chatservice.model.LanguageManager;
import com.elex.timeline.R;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.HttpController;
import com.elex.timeline.manager.ImagerManager;
import com.elex.timeline.manager.TimeLineDot;
import com.elex.timeline.manager.TimelineCallback;
import com.elex.timeline.manager.TopicManager;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.HeadBox;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.UpdatePersonInfo;
import com.elex.timeline.model.User;
import com.elex.timeline.utils.AvatarBoxUtils;
import com.elex.timeline.utils.CommonUtils;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.view.adapter.AvatarSelectAdapter;
import com.elex.timeline.widget.PhotoView;
import java.util.HashMap;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class AvatarSelectActivity extends BaseActivity {
    private AvatarSelectAdapter mAdapter;
    private PhotoView mAvatarBoxView;
    private GridView mAvatarGrid;
    private TextView mAvatarNameView;
    private Button mAvatarUsrBtn;
    private HeadBox mChoiceBox;
    public MyTitleBar mTitleBar;

    @Override // com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.activity_avatar_select);
        TimeLineDot.dotEnterAvatarBoxActivity();
        initTitleBar();
        this.mAvatarGrid = (GridView) findViewById(R.id.avatar_box_grid);
        this.mAvatarBoxView = (PhotoView) findViewById(R.id.avatar_box_img);
        this.mAvatarNameView = (TextView) findViewById(R.id.avatar_box_name);
        this.mAvatarUsrBtn = (Button) findViewById(R.id.avatar_user_btn);
        AvatarSelectAdapter avatarSelectAdapter = new AvatarSelectAdapter(this);
        this.mAdapter = avatarSelectAdapter;
        this.mAvatarGrid.setAdapter((ListAdapter) avatarSelectAdapter);
        this.mAvatarGrid.setOnItemClickListener(new AdapterView.OnItemClickListener() { // from class: com.elex.timeline.view.AvatarSelectActivity.1
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                AvatarSelectActivity.this.choiceAvatarBox(i, true);
            }
        });
        this.mAvatarUsrBtn.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.AvatarSelectActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (AvatarSelectActivity.this.mChoiceBox == null || AvatarSelectActivity.this.mChoiceBox.isUse()) {
                    return;
                }
                if (AvatarSelectActivity.this.mChoiceBox.isLock()) {
                    if (AvatarSelectActivity.this.mChoiceBox.canClick()) {
                        AvatarSelectActivity avatarSelectActivity = AvatarSelectActivity.this;
                        avatarSelectActivity.jumpToTopic(avatarSelectActivity.mChoiceBox);
                        return;
                    }
                    return;
                }
                AvatarSelectActivity avatarSelectActivity2 = AvatarSelectActivity.this;
                avatarSelectActivity2.updateUserAvatarBox(avatarSelectActivity2.mChoiceBox);
            }
        });
        ImagerManager.getInstance().load(this, 0, CommonUtils.getHeadPic(UserManager.getInstance().user), this.mAvatarBoxView.getAvatarView(), R.drawable.default_headphoto);
        queryData();
    }

    @Override // androidx.appcompat.app.AppCompatActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void choiceAvatarBox(List<HeadBox> list) {
        if (list == null || list.isEmpty()) {
            return;
        }
        for (int i = 0; i < list.size(); i++) {
            HeadBox headBox = list.get(i);
            if (headBox != null && headBox.isUse()) {
                choiceAvatarBox(i, false);
                return;
            }
        }
        choiceAvatarBox(0, false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void choiceAvatarBox(int i, boolean z) {
        HeadBox item = this.mAdapter.getItem(i);
        if (item == null) {
            return;
        }
        AvatarBoxUtils.load(this, this.mAvatarBoxView.getFrameView(), item.getImagePath());
        this.mAvatarNameView.setText(item.getBoxName());
        this.mAvatarUsrBtn.setText(item.getButtonText());
        if (item.isLock()) {
            this.mAvatarUsrBtn.setClickable(item.canClick());
        } else {
            this.mAvatarUsrBtn.setClickable(!item.isUse());
        }
        if (z) {
            this.mChoiceBox = item;
            this.mAdapter.setChoice(i);
        }
    }

    private void initTitleBar() {
        MyTitleBar myTitleBar = (MyTitleBar) findViewById(R.id.main_title_bar);
        this.mTitleBar = myTitleBar;
        myTitleBar.setLeftImageResource(R.drawable.back);
        this.mTitleBar.setLeftClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.AvatarSelectActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                AvatarSelectActivity.this.finish();
            }
        });
        this.mTitleBar.setTitle(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_HEAD_BOX));
    }

    private void queryData() {
        FirebaseManager.getInstance(this).queryAvatarBox(new IDataChange<List<HeadBox>>() { // from class: com.elex.timeline.view.AvatarSelectActivity.4
            @Override // com.elex.timeline.view.IDataChange
            public void OnSuccess(List<HeadBox> list) {
                AvatarSelectActivity.this.mAdapter.update(list);
                AvatarSelectActivity.this.choiceAvatarBox(list);
            }

            @Override // com.elex.timeline.view.IDataChange
            public void OnFailed() {
                AvatarSelectActivity.this.mAdapter.update(null);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void jumpToTopic(HeadBox headBox) {
        if (headBox == null) {
            return;
        }
        if (TextUtils.isEmpty(headBox.getTopicId())) {
            String clickButtonTips = headBox.getClickButtonTips();
            if (TextUtils.isEmpty(clickButtonTips)) {
                return;
            }
            Toast.makeText(this, clickButtonTips, 1).show();
            return;
        }
        TopicManager.queryTopic(this, headBox.getTopicId(), new IDataChange<TimelineItem>() { // from class: com.elex.timeline.view.AvatarSelectActivity.5
            @Override // com.elex.timeline.view.IDataChange
            public void OnFailed() {
            }

            @Override // com.elex.timeline.view.IDataChange
            public void OnSuccess(TimelineItem timelineItem) {
                if (timelineItem != null) {
                    DetailActivity.showActivity(AvatarSelectActivity.this, timelineItem);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void updateUserAvatarBox(final HeadBox headBox) {
        User user;
        if (headBox == null || TextUtils.isEmpty(headBox.getImagePath()) || (user = UserManager.getInstance().user) == null || TextUtils.isEmpty(user.getUid())) {
            return;
        }
        HashMap map = new HashMap();
        map.put("headBoxImagePath", headBox.getImagePath());
        UpdatePersonInfo updatePersonInfo = new UpdatePersonInfo();
        updatePersonInfo.setUid(user.getUid());
        updatePersonInfo.setUserInfoMap(map);
        TimeLineDot.doSelectAvatarBox(headBox.getBoxId());
        HttpController.getInstance().updateUser(updatePersonInfo, new TimelineCallback() { // from class: com.elex.timeline.view.AvatarSelectActivity.6
            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFailed(int i, String str) {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onFinish() {
            }

            @Override // com.elex.timeline.manager.TimelineCallback
            public void onSuccess(String str) {
                UserManager.getInstance().user.settHeadBoxImagePath(headBox.getImagePath());
                AvatarSelectActivity.this.mAdapter.notifyDataSetChanged();
                AvatarSelectActivity.this.mAvatarUsrBtn.setText(headBox.getButtonText());
                if (headBox.isLock()) {
                    AvatarSelectActivity.this.mAvatarUsrBtn.setClickable(headBox.canClick());
                } else {
                    AvatarSelectActivity.this.mAvatarUsrBtn.setClickable(!headBox.isUse());
                }
            }
        });
    }

    public static void showActivity(Context context) {
        context.startActivity(new Intent(context, (Class<?>) AvatarSelectActivity.class));
    }
}
