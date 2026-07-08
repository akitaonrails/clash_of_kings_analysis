package com.elex.timeline.view;

import android.app.ProgressDialog;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.text.Editable;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.util.Log;
import android.view.View;
import android.widget.AdapterView;
import android.widget.EditText;
import android.widget.GridView;
import android.widget.ImageView;
import android.widget.ListAdapter;
import android.widget.TextView;
import android.widget.Toast;
import androidx.core.content.FileProvider;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.timeline.R;
import com.elex.timeline.manager.FirebaseManager;
import com.elex.timeline.manager.HttpController;
import com.elex.timeline.manager.TimelineCallback;
import com.elex.timeline.manager.UserManager;
import com.elex.timeline.model.PhotoInfo;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.TopicTheme;
import com.elex.timeline.utils.ImageHelper;
import com.elex.timeline.utils.ImageUtil;
import com.elex.timeline.utils.SpanHelper;
import com.elex.timeline.utils.TimeLineLanguageKeys;
import com.elex.timeline.utils.TopicThemeUtils;
import com.elex.timeline.view.adapter.SelectPicAdapetr;
import com.elex.timeline.widget.TopicThemeSelector;
import com.elex.timeline.widget.multi_image_selector.MultiImageSelector;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import java.util.ArrayList;
import java.util.List;
import pub.devrel.easypermissions.EasyPermissions;

/* JADX INFO: loaded from: classes3.dex */
public class ReleaseBbsActivity extends BaseActivity implements EasyPermissions.PermissionCallbacks {
    private static final int REQUEST_CAMERA = 1002;
    private static final int REQUEST_CAMERA_PERMISSION = 1004;
    private static final int REQUEST_IMAGE = 1001;
    private static final int REQUEST_STORAGE_PERMISSION = 1003;
    ImageView addpicimageView;
    ImageView camrea;
    TextView cancel;
    EditText editText;
    private ProgressDialog mDialog;
    private TopicTheme mTopicTheme;
    private ImageView mTopicThemeIcon;
    private int mTopicThemeLength;
    private TopicThemeSelector mTopicThemeList;
    private TextView mTopicThemeName;
    private GridView mgridview;
    private SelectPicAdapetr selectPicAdapetr;
    TextView send;
    private int topicType;
    List<String> path = new ArrayList();
    private TextWatcher mTextWatcher = new TextWatcher() { // from class: com.elex.timeline.view.ReleaseBbsActivity.8
        @Override // android.text.TextWatcher
        public void afterTextChanged(Editable editable) {
        }

        @Override // android.text.TextWatcher
        public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
        }

        @Override // android.text.TextWatcher
        public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
            if (i3 != 0 || ReleaseBbsActivity.this.mTopicTheme == null || i > ReleaseBbsActivity.this.mTopicThemeLength - 1) {
                return;
            }
            ReleaseBbsActivity.this.clearSelectTopicTheme(charSequence);
        }
    };

    @Override // com.elex.timeline.view.BaseActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.activity_releasebbs);
        this.addpicimageView = (ImageView) findViewById(R.id.add_pic);
        this.camrea = (ImageView) findViewById(R.id.camrea);
        this.mgridview = (GridView) findViewById(R.id.circle_realease_gridview);
        TextView textView = (TextView) findViewById(R.id.cancel);
        this.cancel = textView;
        textView.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_CANCEL));
        TextView textView2 = (TextView) findViewById(R.id.send);
        this.send = textView2;
        textView2.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PUBLISH));
        ((TextView) findViewById(R.id.title)).setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_TOPIC_PUBLISH));
        EditText editText = (EditText) findViewById(R.id.content_edittext);
        this.editText = editText;
        editText.setHint(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PUBLIC_DEFAULT));
        this.editText.addTextChangedListener(this.mTextWatcher);
        TextView textView3 = (TextView) findViewById(R.id.topic_theme_name);
        this.mTopicThemeName = textView3;
        textView3.setText(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_TOPIC_THEME));
        ImageView imageView = (ImageView) findViewById(R.id.topic_theme_icon);
        this.mTopicThemeIcon = imageView;
        imageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.ReleaseBbsActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
            }
        });
        TopicThemeSelector topicThemeSelector = (TopicThemeSelector) findViewById(R.id.topic_theme_list);
        this.mTopicThemeList = topicThemeSelector;
        topicThemeSelector.setThemeSelectListener(new TopicThemeSelector.OnThemeSelectListener() { // from class: com.elex.timeline.view.ReleaseBbsActivity.2
            @Override // com.elex.timeline.widget.TopicThemeSelector.OnThemeSelectListener
            public void onSelect(TopicTheme topicTheme) {
                ReleaseBbsActivity.this.onTopicThemeSelect(topicTheme);
            }
        });
        this.send.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.ReleaseBbsActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ReleaseBbsActivity.this.showDialog(LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_UPLOAD));
                String topicText = ReleaseBbsActivity.this.getTopicText();
                if (TextUtils.isEmpty(topicText)) {
                    ReleaseBbsActivity.this.hideDialog();
                    Toast.makeText(ReleaseBbsActivity.this.getApplicationContext(), LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_EMPTY_TIPS), 0).show();
                    return;
                }
                TimelineItem timelineItem = new TimelineItem();
                timelineItem.setCreateUid(UserManager.getInstance().user.getUid());
                if (ReleaseBbsActivity.this.path == null || ReleaseBbsActivity.this.path.size() == 0) {
                    ReleaseBbsActivity.this.topicType = 1;
                } else {
                    ReleaseBbsActivity.this.topicType = 2;
                }
                timelineItem.setTopicType(ReleaseBbsActivity.this.topicType);
                timelineItem.setText(topicText);
                if (ReleaseBbsActivity.this.mTopicTheme != null) {
                    timelineItem.setThemeId(ReleaseBbsActivity.this.mTopicTheme.getId());
                }
                ReleaseBbsActivity releaseBbsActivity = ReleaseBbsActivity.this;
                timelineItem.setMediaInfo(releaseBbsActivity.sendPicToAws(releaseBbsActivity.path));
                timelineItem.setCreateTime(System.currentTimeMillis());
                if (ECGUtils.timeLineReviewEnable()) {
                    FirebaseManager.getInstance(ReleaseBbsActivity.this.getApplicationContext()).createTopic(timelineItem, new IDataChange() { // from class: com.elex.timeline.view.ReleaseBbsActivity.3.1
                        @Override // com.elex.timeline.view.IDataChange
                        public void OnSuccess(Object obj) {
                            ReleaseBbsActivity.this.hideDialog();
                            Toast.makeText(ReleaseBbsActivity.this, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_UPLOAD_TIPS), 1).show();
                            ReleaseBbsActivity.this.finish();
                        }

                        @Override // com.elex.timeline.view.IDataChange
                        public void OnFailed() {
                            ReleaseBbsActivity.this.hideDialog();
                            ReleaseBbsActivity.this.finish();
                        }
                    });
                } else {
                    HttpController.getInstance().createTopic(timelineItem, new TimelineCallback() { // from class: com.elex.timeline.view.ReleaseBbsActivity.3.2
                        @Override // com.elex.timeline.manager.TimelineCallback
                        public void onSuccess(String str) {
                            Log.e("@@suc", str);
                            ReleaseBbsActivity.this.hideDialog();
                            Toast.makeText(ReleaseBbsActivity.this, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_UPLOAD_SUCCESS), 1).show();
                            ReleaseBbsActivity.this.finish();
                        }

                        @Override // com.elex.timeline.manager.TimelineCallback
                        public void onFailed(int i, String str) {
                            ReleaseBbsActivity.this.finish();
                        }

                        @Override // com.elex.timeline.manager.TimelineCallback
                        public void onFinish() {
                            ReleaseBbsActivity.this.hideDialog();
                        }
                    });
                }
            }
        });
        this.camrea.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.ReleaseBbsActivity.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (ReleaseBbsActivity.this.selectPicAdapetr.picpath == null || ReleaseBbsActivity.this.selectPicAdapetr.picpath.size() >= 9) {
                    return;
                }
                ReleaseBbsActivity.this.pickSystemImage();
            }
        });
        this.cancel.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.ReleaseBbsActivity.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ReleaseBbsActivity.this.finish();
            }
        });
        this.addpicimageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.timeline.view.ReleaseBbsActivity.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (ReleaseBbsActivity.this.selectPicAdapetr.picpath == null || ReleaseBbsActivity.this.selectPicAdapetr.picpath.size() >= 9) {
                    return;
                }
                ReleaseBbsActivity.this.pickImage();
            }
        });
        SelectPicAdapetr selectPicAdapetr = new SelectPicAdapetr(this, this.path);
        this.selectPicAdapetr = selectPicAdapetr;
        this.mgridview.setAdapter((ListAdapter) selectPicAdapetr);
        this.mgridview.setOnItemClickListener(new AdapterView.OnItemClickListener() { // from class: com.elex.timeline.view.ReleaseBbsActivity.7
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                if (i != adapterView.getChildCount() - 1 || i == 9) {
                    return;
                }
                ReleaseBbsActivity.this.pickImage();
            }
        });
        queryTopicThemes();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onTopicThemeSelect(TopicTheme topicTheme) {
        this.mTopicTheme = topicTheme;
        this.mTopicThemeLength = (topicTheme == null || TextUtils.isEmpty(topicTheme.getText())) ? 0 : topicTheme.getText().length();
        SpannableStringBuilder textSpan = SpanHelper.getTextSpan(topicTheme);
        if (textSpan != null) {
            textSpan.append((CharSequence) this.editText.getText());
        }
        this.editText.removeTextChangedListener(this.mTextWatcher);
        this.editText.setText(textSpan);
        this.editText.setSelection(textSpan.length());
        this.editText.addTextChangedListener(this.mTextWatcher);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void clearSelectTopicTheme(CharSequence charSequence) {
        if (charSequence == null) {
            return;
        }
        int i = this.mTopicThemeLength;
        this.editText.removeTextChangedListener(this.mTextWatcher);
        if (charSequence.length() > i) {
            this.editText.setText(charSequence.subSequence(i, charSequence.length()).toString());
        } else {
            this.editText.setText((CharSequence) null);
        }
        this.editText.addTextChangedListener(this.mTextWatcher);
        this.mTopicTheme = null;
        this.mTopicThemeLength = 0;
        this.mTopicThemeList.clearSelect();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String getTopicText() {
        String string = this.editText.getText().toString();
        if (this.mTopicTheme == null) {
            return string;
        }
        int length = string.length();
        int i = this.mTopicThemeLength;
        return length < i ? string : string.substring(i);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showDialog(String str) {
        if (this.mDialog == null) {
            this.mDialog = new ProgressDialog(this);
        }
        this.mDialog.setMessage(str);
        this.mDialog.show();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void hideDialog() {
        ProgressDialog progressDialog = this.mDialog;
        if (progressDialog != null) {
            progressDialog.dismiss();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public ArrayList<PhotoInfo> sendPicToAws(List<String> list) throws Throwable {
        if (list == null || list.isEmpty()) {
            return null;
        }
        ArrayList<PhotoInfo> arrayList = new ArrayList<>();
        for (int i = 0; i < list.size(); i++) {
            PhotoInfo photoInfoSendImageToAws = ImageUtil.sendImageToAws(this, list.get(i));
            if (photoInfoSendImageToAws != null) {
                arrayList.add(photoInfoSendImageToAws);
            }
        }
        return arrayList;
    }

    public void pickImage() {
        String[] strArr = {"android.permission.READ_EXTERNAL_STORAGE"};
        if (EasyPermissions.hasPermissions(this, strArr)) {
            MultiImageSelector.create().showCamera(true).count(9 - this.selectPicAdapetr.picpath.size()).start(this, 1001);
        } else {
            EasyPermissions.requestPermissions(this, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PERMISSION_REQUEST), 1003, strArr);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void pickSystemImage() {
        Uri uriForFile = FileProvider.getUriForFile(this, getPackageName() + ".fileprovider", new File(StorageAdapter.getExternalStorageDirectory(), "/image/image.jpg"));
        Intent intent = new Intent("android.media.action.IMAGE_CAPTURE");
        intent.putExtra("output", uriForFile);
        Log.d("RBA", "create uri: uri=" + uriForFile + ", pn=" + getPackageName());
        startActivityForResult(intent, 1002);
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        if (i == 1001) {
            if (intent != null) {
                ArrayList<String> stringArrayListExtra = intent.getStringArrayListExtra("select_result");
                this.path = stringArrayListExtra;
                if (stringArrayListExtra != null && stringArrayListExtra.size() != 0) {
                    for (int i3 = 0; i3 < this.path.size(); i3++) {
                        this.selectPicAdapetr.picpath.add(this.path.get(i3));
                    }
                }
                this.selectPicAdapetr.notifyDataSetChanged();
                setResult(-1, intent);
                return;
            }
            return;
        }
        if (i == 1002 && i2 == -1) {
            String strSaveImageToFile = ImageHelper.saveImageToFile(this, intent);
            if (strSaveImageToFile == null) {
                Log.d("RBA", "save image: name=null");
                return;
            }
            Log.d("RBA", "save image: name=" + strSaveImageToFile);
            this.selectPicAdapetr.picpath.add(strSaveImageToFile);
            this.selectPicAdapetr.notifyDataSetChanged();
            setResult(-1, intent);
        }
    }

    @Override // pub.devrel.easypermissions.EasyPermissions.PermissionCallbacks
    public void onPermissionsGranted(int i, List<String> list) {
        if (i == 1003) {
            pickImage();
        } else if (i == 1004) {
            pickSystemImage();
        }
    }

    @Override // pub.devrel.easypermissions.EasyPermissions.PermissionCallbacks
    public void onPermissionsDenied(int i, List<String> list) {
        Toast.makeText(this, LanguageManager.getLangByKey(TimeLineLanguageKeys.KEYS_PERMISSION_REJECT), 1).show();
    }

    private void queryTopicThemes() {
        FirebaseManager.getInstance(this).queryTopicThemes(new IDataChange<List<TopicTheme>>() { // from class: com.elex.timeline.view.ReleaseBbsActivity.9
            @Override // com.elex.timeline.view.IDataChange
            public void OnFailed() {
            }

            @Override // com.elex.timeline.view.IDataChange
            public void OnSuccess(List<TopicTheme> list) {
                ReleaseBbsActivity.this.mTopicThemeList.setData(TopicThemeUtils.wrapValidThemes(list));
            }
        });
    }
}
