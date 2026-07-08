package com.elex.chatservice.chatui.dialog;

import android.app.Dialog;
import android.content.Context;
import android.content.DialogInterface;
import android.graphics.drawable.ColorDrawable;
import android.text.TextUtils;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.BaseAdapter;
import android.widget.Button;
import android.widget.CompoundButton;
import android.widget.GridView;
import android.widget.LinearLayout;
import android.widget.ListAdapter;
import android.widget.RadioButton;
import android.widget.TextView;
import com.elex.chatservice.R;
import com.elex.chatservice.util.ScaleUtil;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class CustomDialog extends Dialog {
    private static final String TAG = "CustomDialog";
    private View mButtonLayout;
    private TextView mContentView;
    private GridView mGridView;
    private Button mLeftButton;
    private View mLeftLayout;
    private View.OnClickListener mLeftListener;
    private Button mRightButton;
    private View mRightLayout;
    private View.OnClickListener mRightListener;
    private View mRootLayout;
    private View mTitleLayout;
    private TextView mTitleView;

    public CustomDialog(Context context) {
        super(context);
    }

    public CustomDialog(Context context, int i) {
        super(context, i);
    }

    protected CustomDialog(Context context, boolean z, DialogInterface.OnCancelListener onCancelListener) {
        super(context, z, onCancelListener);
    }

    @Override // android.app.Dialog
    public void show() {
        super.show();
        initDialogView();
    }

    private void initDialogView() {
        Window window = getWindow();
        if (window == null) {
            return;
        }
        View viewInflate = View.inflate(getContext(), R.layout.ecg_chatui_custom_dialog_layout, null);
        window.setContentView(viewInflate);
        window.setBackgroundDrawable(new ColorDrawable());
        window.setLayout(-1, -1);
        this.mRootLayout = viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_layout);
        this.mTitleLayout = viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_title_layout);
        this.mTitleView = (TextView) viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_title);
        this.mContentView = (TextView) viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_content);
        this.mGridView = (GridView) viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_item_layout);
        this.mButtonLayout = viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_button_layout);
        this.mLeftLayout = viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_left_button_layout);
        this.mLeftButton = (Button) viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_left_button);
        this.mRightLayout = viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_right_button_layout);
        this.mRightButton = (Button) viewInflate.findViewById(R.id.ecg_chatui_custom_dialog_right_button);
        this.mLeftButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.chatui.dialog.CustomDialog.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (CustomDialog.this.mLeftListener != null) {
                    CustomDialog.this.mLeftListener.onClick(view);
                }
                CustomDialog.this.dismiss();
            }
        });
        this.mRightButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.chatui.dialog.CustomDialog.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                if (CustomDialog.this.mRightListener != null) {
                    CustomDialog.this.mRightListener.onClick(view);
                }
                CustomDialog.this.dismiss();
            }
        });
    }

    public void setTitle(String str, String str2) {
        if (TextUtils.isEmpty(str)) {
            this.mTitleLayout.setVisibility(8);
        } else {
            this.mTitleView.setText(str);
            this.mTitleLayout.setVisibility(0);
        }
        setContent(str2);
    }

    public void setContent(String str) {
        LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) this.mContentView.getLayoutParams();
        if (this.mTitleLayout.getVisibility() == 0) {
            layoutParams.topMargin = ScaleUtil.dip2px(getContext(), 20.0f);
        } else {
            layoutParams.topMargin = ScaleUtil.dip2px(getContext(), 40.0f);
        }
        this.mContentView.setLayoutParams(layoutParams);
        if (TextUtils.isEmpty(str)) {
            this.mContentView.setVisibility(8);
        } else {
            this.mContentView.setText(str);
            this.mContentView.setVisibility(0);
        }
    }

    public void setItemList(List<CustomItem> list) {
        if (list == null || list.isEmpty()) {
            this.mGridView.setVisibility(8);
            return;
        }
        this.mGridView.setAdapter((ListAdapter) new CustomAdapter(getContext(), list));
        this.mGridView.setVisibility(0);
    }

    public void setButton(boolean z) {
        this.mButtonLayout.setVisibility(z ? 0 : 8);
    }

    public void setLeftButton(boolean z) {
        this.mLeftLayout.setVisibility(z ? 0 : 8);
    }

    public void setLeftButton(String str, boolean z, View.OnClickListener onClickListener) {
        this.mLeftButton.setText(str);
        this.mLeftListener = onClickListener;
        this.mLeftButton.setClickable(z);
        this.mLeftButton.setBackgroundResource(z ? R.drawable.btn_green3 : R.drawable.btn_grey);
        this.mLeftLayout.setVisibility(0);
    }

    public void setRightButton(boolean z) {
        this.mRightLayout.setVisibility(z ? 0 : 8);
    }

    public void setRightButton(String str, boolean z, View.OnClickListener onClickListener) {
        this.mRightButton.setText(str);
        this.mRightListener = onClickListener;
        this.mRightButton.setClickable(z);
        this.mRightButton.setBackgroundResource(z ? R.drawable.btn_green3 : R.drawable.btn_grey);
        this.mRightLayout.setVisibility(0);
    }

    public static class CustomItem {
        private boolean checked;
        private CompoundButton.OnCheckedChangeListener listener;
        private String title;

        public CustomItem(String str) {
            this(str, false);
        }

        public CustomItem(String str, boolean z) {
            this(str, z, null);
        }

        public CustomItem(String str, boolean z, CompoundButton.OnCheckedChangeListener onCheckedChangeListener) {
            this.title = str;
            this.checked = z;
            this.listener = onCheckedChangeListener;
        }
    }

    public class CustomAdapter extends BaseAdapter {
        private Context context;
        private List<CustomItem> itemList;

        @Override // android.widget.Adapter
        public long getItemId(int i) {
            return i;
        }

        public CustomAdapter(Context context, List<CustomItem> list) {
            this.context = context;
            this.itemList = list;
        }

        @Override // android.widget.Adapter
        public int getCount() {
            List<CustomItem> list = this.itemList;
            if (list == null) {
                return 0;
            }
            return list.size();
        }

        @Override // android.widget.Adapter
        public Object getItem(int i) {
            List<CustomItem> list = this.itemList;
            if (list == null) {
                return null;
            }
            return list.get(i);
        }

        @Override // android.widget.Adapter
        public View getView(int i, View view, ViewGroup viewGroup) {
            final ViewHolder viewHolder;
            if (view == null) {
                view = View.inflate(this.context, R.layout.ecg_chatui_custom_dialog_layout_item, null);
                viewHolder = new ViewHolder();
                viewHolder.radioButton = (RadioButton) view.findViewById(R.id.ecg_chatui_custom_dialog_item);
                view.setTag(viewHolder);
            } else {
                viewHolder = (ViewHolder) view.getTag();
            }
            final CustomItem customItem = this.itemList.get(i);
            if (customItem != null) {
                viewHolder.radioButton.setText(customItem.title);
                viewHolder.radioButton.setChecked(customItem.checked);
                viewHolder.radioButton.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.chatservice.chatui.dialog.CustomDialog.CustomAdapter.1
                    @Override // android.widget.CompoundButton.OnCheckedChangeListener
                    public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                        viewHolder.radioButton.setChecked(z);
                        if (customItem.listener != null) {
                            customItem.listener.onCheckedChanged(compoundButton, z);
                        }
                    }
                });
            }
            return view;
        }

        class ViewHolder {
            RadioButton radioButton;

            ViewHolder() {
            }
        }
    }
}
