package com.elex.chatservice.view;

import android.content.Intent;
import android.graphics.BitmapFactory;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.LayoutInflater;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.AdapterView;
import android.widget.EditText;
import android.widget.GridView;
import android.widget.ListAdapter;
import android.widget.Toast;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.ConfigManager;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.elex.chatservice.view.allianceshare.ImagePagerActivity;
import com.elex.chatservice.view.allianceshare.PopupWindows;
import com.elex.chatservice.view.allianceshare.adapter.PublicGridAdapter;
import com.elex.chatservice.view.allianceshare.model.AllianceShareImageData;
import com.elex.chatservice.view.allianceshare.model.ImageItem;
import com.elex.chatservice.view.allianceshare.util.AllianceShareManager;
import com.elex.chatservice.view.allianceshare.util.IntentConstants;
import java.io.File;
import java.util.ArrayList;
import java.util.Map;
import java.util.Set;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceShareActivity extends MyActionBarActivity {
    public static String currentPhotoPath = "";
    private boolean adjustSizeCompleted = false;
    private PublicGridAdapter mAdapter;
    private PopupWindows popupMenu;
    private EditText share_edittext;
    private GridView share_image_gridview;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        ChatServiceController.toggleFullScreen(false, true, this);
        super.onCreate(bundle);
        ((LayoutInflater) getSystemService("layout_inflater")).inflate(R.layout.cs__alliance_share_fragment, (ViewGroup) this.fragmentLayout, true);
        this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.ALLIANCE_SHARE));
        showRightBtn(null);
        EditText editText = (EditText) findViewById(R.id.share_edittext);
        this.share_edittext = editText;
        editText.setHint(LanguageManager.getLangByKey(LanguageKeys.ALLIANCE_SHARE_HINT) + "...");
        this.share_edittext.addTextChangedListener(new TextWatcher() { // from class: com.elex.chatservice.view.AllianceShareActivity.1
            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
            }

            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                AllianceShareActivity.this.refreshSendState();
                AllianceShareActivity.this.hidePopupMenu();
            }
        });
        this.share_image_gridview = (GridView) findViewById(R.id.share_image_gridview);
        this.fragmentLayout.setOnTouchListener(new View.OnTouchListener() { // from class: com.elex.chatservice.view.AllianceShareActivity.2
            @Override // android.view.View.OnTouchListener
            public boolean onTouch(View view, MotionEvent motionEvent) {
                System.out.println("fragmentLayout.setOnTouchListener");
                AllianceShareActivity.this.hideSoftKeyBoard();
                AllianceShareActivity.this.hidePopupMenu();
                return false;
            }
        });
        initView();
        this.allianceShareSend.setVisibility(0);
        setSendBtnEnable(this.allianceShareSend, false);
        this.allianceShareSend.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.AllianceShareActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                AllianceShareActivity.this.hideSoftKeyBoard();
                if (AllianceShareActivity.this.canPublic()) {
                    String strUploadAllImage = AllianceShareActivity.this.uploadAllImage();
                    System.out.println("id:  type:" + ((Object) 1) + "    msg:" + AllianceShareActivity.this.share_edittext.getText().toString() + "   auth:alliance");
                    JniController.getInstance().excuteJNIVoidMethod("sendAllianceCircleCommand", new Object[]{"", Integer.valueOf(StringUtils.isNotEmpty(strUploadAllImage) ? 2 : 1), AllianceShareActivity.this.share_edittext.getText().toString(), strUploadAllImage, "", "", "", "alliance"});
                    ServiceInterface.showAllianceShareListActivity(AllianceShareActivity.this);
                }
            }
        });
        this.fragmentLayout.getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.chatservice.view.AllianceShareActivity.4
            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                AllianceShareActivity.this.adjustHeight();
            }
        });
    }

    public void adjustHeight() {
        if (!ConfigManager.getInstance().scaleFontandUI) {
            if (this.allianceShareSend.getWidth() == 0 || this.adjustSizeCompleted) {
                return;
            }
            this.adjustSizeCompleted = true;
            return;
        }
        if (this.adjustSizeCompleted || this.allianceShareSend.getWidth() == 0) {
            return;
        }
        this.share_edittext.setTextSize(0, (int) (((double) this.share_edittext.getTextSize()) * ConfigManager.scaleRatio));
        if (!ScaleUtil.isPad()) {
            this.share_image_gridview.setStretchMode(2);
        } else {
            int screenWidth = ScaleUtil.getScreenWidth();
            if (screenWidth > 1080) {
                screenWidth = 1080;
            }
            int iDip2px = (((screenWidth - ScaleUtil.dip2px(10.0f)) - ScaleUtil.dip2px(15.0f)) - (ScaleUtil.dip2px(10.0f) * 3)) / 4;
            this.share_image_gridview.setStretchMode(0);
            this.share_image_gridview.setColumnWidth(iDip2px);
        }
        this.adjustSizeCompleted = true;
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
        System.out.println("AllianceShareActivity onDestroy");
        AllianceShareManager.getInstance().clearSelectedImages();
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        System.out.println("onActivityResult");
        if (i == 65500 && AllianceShareManager.getInstance().getSelectedImageSize() < 9 && i2 == -1 && StringUtils.isNotEmpty(currentPhotoPath)) {
            ImageItem imageItem = new ImageItem();
            imageItem.sourcePath = currentPhotoPath;
            AllianceShareManager.getInstance().putSelectedImage(imageItem.sourcePath, imageItem);
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        System.out.println("AllianceShareFragment onResume");
        super.onResume();
        notifyDataChanged();
        refreshSendState();
    }

    private void notifyDataChanged() {
        this.mAdapter.refreshAdapter();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String uploadAllImage() {
        Map<String, ImageItem> selectedImages = AllianceShareManager.getInstance().getSelectedImages();
        if (selectedImages != null) {
            Set<String> setKeySet = selectedImages.keySet();
            ArrayList arrayList = new ArrayList();
            for (String str : setKeySet) {
                System.out.println("uploadAllImage url:" + str);
                AllianceShareImageData allianceShareImageDataUploadImage = uploadImage(str);
                if (allianceShareImageDataUploadImage != null) {
                    arrayList.add(allianceShareImageDataUploadImage);
                }
            }
            try {
                return JSON.toJSONString(arrayList);
            } catch (JSONException e) {
                e.printStackTrace();
                return "";
            }
        }
        return "";
    }

    public AllianceShareImageData uploadImage(String str) {
        if (StringUtils.isEmpty(str)) {
            Toast.makeText(this, "Could not find the filepath of the selected file", 1).show();
            return null;
        }
        AllianceShareImageData allianceShareImageData = new AllianceShareImageData();
        String str2 = UserManager.getInstance().getCurrentUserId() + System.currentTimeMillis() + ".jpeg";
        String localAllianceShareImagePath = AllianceShareManager.getInstance().getLocalAllianceShareImagePath(str2);
        File fileCompressImage = ImageUtil.compressImage(str, localAllianceShareImagePath);
        if (fileCompressImage != null) {
            AllianceShareManager.getInstance().uploadImage(fileCompressImage, str2);
        }
        BitmapFactory.Options options = new BitmapFactory.Options();
        options.inJustDecodeBounds = true;
        BitmapFactory.decodeFile(localAllianceShareImagePath, options);
        int i = options.outHeight;
        int i2 = options.outWidth;
        allianceShareImageData.setUrl(str2);
        allianceShareImageData.setW("" + i2);
        allianceShareImageData.setH("" + i);
        return allianceShareImageData;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void refreshSendState() {
        if (canPublic()) {
            setSendBtnEnable(this.allianceShareSend, true);
        } else {
            setSendBtnEnable(this.allianceShareSend, false);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean canPublic() {
        return this.share_edittext.getText().length() > 0 || AllianceShareManager.getInstance().getSelectedImages().size() > 0;
    }

    private void initView() {
        PublicGridAdapter publicGridAdapter = new PublicGridAdapter(this);
        this.mAdapter = publicGridAdapter;
        this.share_image_gridview.setAdapter((ListAdapter) publicGridAdapter);
        this.share_image_gridview.setOnItemClickListener(new AdapterView.OnItemClickListener() { // from class: com.elex.chatservice.view.AllianceShareActivity.5
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                AllianceShareActivity.this.hideSoftKeyBoard();
                if (i == AllianceShareManager.getInstance().getSelectedImageSize()) {
                    if (AllianceShareActivity.this.popupMenu == null) {
                        AllianceShareActivity.this.popupMenu = new PopupWindows(AllianceShareActivity.this);
                    }
                    if (AllianceShareActivity.this.popupMenu.isShowing()) {
                        return;
                    }
                    AllianceShareActivity.this.popupMenu.showAtLocation(adapterView, 80, 0, 0);
                    return;
                }
                Intent intent = new Intent(AllianceShareActivity.this, (Class<?>) ImagePagerActivity.class);
                intent.putExtra(IntentConstants.EXTRA_CURRENT_IMG_POSITION, i);
                ServiceInterface.showImagePagerActivity(AllianceShareActivity.this, intent);
            }
        });
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    public void onBackButtonClick() {
        if (canPublic()) {
            MenuController.showExitAllianceShareConfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_ABORT_EDIT), this);
        } else {
            super.onBackButtonClick();
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity
    public void hidePopupMenu() {
        PopupWindows popupWindows = this.popupMenu;
        if (popupWindows != null) {
            popupWindows.dismiss();
        }
    }
}
