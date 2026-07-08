package com.elex.chatservice.view.dialog;

import android.app.Activity;
import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.PopupWindow;
import com.elex.chatservice.R;
import net.londatiga.android.PopupWindows;
import net.londatiga.android.QuickAction;

/* JADX INFO: loaded from: classes3.dex */
public class JoinAlliancePopup extends PopupWindows implements PopupWindow.OnDismissListener {
    private Context mContext;
    private boolean mDidAction;
    private OnDismissListener mDismissListener;
    private LayoutInflater mInflater;

    public interface OnActionItemClickListener {
        void onItemClick(QuickAction quickAction, int i, int i2);
    }

    public interface OnDismissListener {
        void onDismiss();
    }

    public JoinAlliancePopup(Context context) {
        super(context);
        this.mContext = context;
        LayoutInflater layoutInflater = (LayoutInflater) context.getSystemService("layout_inflater");
        this.mInflater = layoutInflater;
        this.mRootView = (ViewGroup) layoutInflater.inflate(R.layout.cs__first_alliance_popup, (ViewGroup) null);
        this.mRootView.setLayoutParams(new ViewGroup.LayoutParams(-2, -2));
        setContentView(this.mRootView);
    }

    public void show(View view) {
        preShow();
        this.mDidAction = false;
        view.getLocationOnScreen(new int[2]);
        this.mRootView.measure(-2, -2);
        this.mWindow.showAtLocation(view, 0, this.mWindowManager.getDefaultDisplay().getWidth() / 2, this.mWindowManager.getDefaultDisplay().getWidth() / 2);
    }

    public void setOnDismissListener(OnDismissListener onDismissListener) {
        setOnDismissListener(this);
        this.mDismissListener = onDismissListener;
        WindowManager.LayoutParams attributes = ((Activity) this.mContext).getWindow().getAttributes();
        attributes.alpha = 1.0f;
        ((Activity) this.mContext).getWindow().setAttributes(attributes);
    }

    @Override // net.londatiga.android.PopupWindows, android.widget.PopupWindow.OnDismissListener
    public void onDismiss() {
        OnDismissListener onDismissListener;
        if (this.mDidAction || (onDismissListener = this.mDismissListener) == null) {
            return;
        }
        onDismissListener.onDismiss();
    }
}
