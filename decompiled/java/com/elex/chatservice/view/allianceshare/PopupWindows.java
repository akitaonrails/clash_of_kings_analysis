package com.elex.chatservice.view.allianceshare;

import android.app.Activity;
import android.graphics.drawable.ColorDrawable;
import android.view.View;
import android.view.animation.AnimationUtils;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.PopupWindow;
import android.widget.RelativeLayout;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.MenuController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.util.PermissionManager;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;
import com.elex.chatservice.view.allianceshare.model.AllianceShareComment;

/* JADX INFO: loaded from: classes3.dex */
public class PopupWindows extends PopupWindow {
    private AllianceShareComment comment;
    private Activity mActivity;

    public PopupWindows(Activity activity) {
        this.mActivity = activity;
        View viewInflate = View.inflate(activity, R.layout.item_popupwindow, null);
        viewInflate.startAnimation(AnimationUtils.loadAnimation(this.mActivity, R.anim.fade_in));
        ((LinearLayout) viewInflate.findViewById(R.id.ll_popup)).startAnimation(AnimationUtils.loadAnimation(this.mActivity, R.anim.push_bottom_in));
        setWidth(-1);
        setHeight(-2);
        setFocusable(true);
        setOutsideTouchable(true);
        setBackgroundDrawable(new ColorDrawable(0));
        setContentView(viewInflate);
        update();
        Button button = (Button) viewInflate.findViewById(R.id.item_popupwindows_camera);
        Button button2 = (Button) viewInflate.findViewById(R.id.item_popupwindows_Photo);
        Button button3 = (Button) viewInflate.findViewById(R.id.item_popupwindows_cancel);
        button.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_TAKE_PHOTO));
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.PopupWindows.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (PermissionManager.getInstance().checkAllianceSharePermissions(PopupWindows.this.mActivity)) {
                    PopupWindows.this.dismiss();
                }
            }
        });
        button2.setText(LanguageManager.getLangByKey(LanguageKeys.BTN_UPLOAD_PHOTO));
        button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.PopupWindows.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                ServiceInterface.showImageBucketActivity(PopupWindows.this.mActivity);
                PopupWindows.this.dismiss();
            }
        });
        button3.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        button3.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.PopupWindows.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                PopupWindows.this.dismiss();
            }
        });
        ((RelativeLayout) viewInflate.findViewById(R.id.alliancesharepopuplayout)).setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.PopupWindows.4
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                PopupWindows.this.dismiss();
            }
        });
    }

    public PopupWindows(MyActionBarActivity myActionBarActivity, final AllianceShareComment allianceShareComment, final String str) {
        this.mActivity = myActionBarActivity;
        this.comment = allianceShareComment;
        View viewInflate = View.inflate(myActionBarActivity, R.layout.coment_popupwindow, null);
        viewInflate.startAnimation(AnimationUtils.loadAnimation(this.mActivity, R.anim.fade_in));
        ((LinearLayout) viewInflate.findViewById(R.id.ll_popup)).startAnimation(AnimationUtils.loadAnimation(this.mActivity, R.anim.push_bottom_in));
        setWidth(-1);
        setHeight(-2);
        setFocusable(true);
        setOutsideTouchable(true);
        setBackgroundDrawable(new ColorDrawable(0));
        setContentView(viewInflate);
        Button button = (Button) viewInflate.findViewById(R.id.comment_del_btn);
        Button button2 = (Button) viewInflate.findViewById(R.id.item_popupwindows_cancel);
        button.setText(LanguageManager.getLangByKey("115890"));
        button.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.PopupWindows.5
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MenuController.showAllianceShareCommentDeleteComfirm(LanguageManager.getLangByKey(LanguageKeys.TIP_DELETE_COMMENT), allianceShareComment, str);
                PopupWindows.this.dismiss();
            }
        });
        button2.setText(LanguageManager.getLangByKey("cancel_btn_label"));
        button2.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.PopupWindows.6
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                PopupWindows.this.dismiss();
            }
        });
        ((RelativeLayout) viewInflate.findViewById(R.id.commentpopuplayout)).setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.allianceshare.PopupWindows.7
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                PopupWindows.this.dismiss();
            }
        });
    }
}
