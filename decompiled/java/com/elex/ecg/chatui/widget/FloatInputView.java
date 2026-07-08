package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.graphics.Rect;
import android.graphics.drawable.ColorDrawable;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewTreeObserver;
import android.view.inputmethod.InputMethodManager;
import android.widget.AdapterView;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.LinearLayout;
import android.widget.ListPopupWindow;
import android.widget.PopupWindow;
import androidx.core.view.ViewCompat;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.model.PresetStatement;
import com.elex.ecg.chatui.adapter.PresetStatementAdapter;
import com.elex.ecg.chatui.language.LanguageKey;
import com.elex.ecg.chatui.language.LanguageManager;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.widget.InputAtTextView;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class FloatInputView extends LinearLayout implements View.OnClickListener {
    private static final int MIN_KEYBOARD_HEIGHT = 300;
    private static final String TAG = "FloatInputView";
    private PresetStatementAdapter mAdapter;
    private View mContainerView;
    private FloatInputTextView mInputView;
    private boolean mKeyBoardShow;
    private Listener mListener;
    private Button mMessageView;
    private CompoundButton.OnCheckedChangeListener mOnCheckedChangeListener;
    private PopupWindow.OnDismissListener mOnDismissListener;
    private AdapterView.OnItemClickListener mOnItemClickListener;
    private List<PresetStatement> mPresetStatementList;
    private ListPopupWindow mPresetStatementPopup;
    private CheckBox mPresetStatementView;

    public interface Listener {
        boolean sendAtMessage(String str, InputAtTextView.EntryList entryList, boolean z);

        void sendEmoj(Emoji emoji);

        boolean sendMessage(String str, boolean z);

        void sendPresetStatement(PresetStatement presetStatement);

        void sendRedPackage();

        void sendVoiceMessage(String str, int i);
    }

    public FloatInputView(Context context) {
        super(context);
        this.mKeyBoardShow = false;
        this.mOnItemClickListener = new AdapterView.OnItemClickListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.1
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                SDKLog.d(FloatInputView.TAG, "OnItemClickListener");
                FloatInputView.this.onPresetStatementSelect(i);
                FloatInputView.this.hidePresetStatementWindow();
            }
        };
        this.mOnCheckedChangeListener = new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.2
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                SDKLog.d(FloatInputView.TAG, "onCheckedChanged isChecked:" + z);
                if (z) {
                    FloatInputView.this.showPresetStatementWindow();
                }
            }
        };
        this.mOnDismissListener = new PopupWindow.OnDismissListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.3
            @Override // android.widget.PopupWindow.OnDismissListener
            public void onDismiss() {
                SDKLog.d(FloatInputView.TAG, "onDismiss");
                FloatInputView.this.setPresetStatementCheckedDelayed();
            }
        };
    }

    public FloatInputView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mKeyBoardShow = false;
        this.mOnItemClickListener = new AdapterView.OnItemClickListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.1
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i, long j) {
                SDKLog.d(FloatInputView.TAG, "OnItemClickListener");
                FloatInputView.this.onPresetStatementSelect(i);
                FloatInputView.this.hidePresetStatementWindow();
            }
        };
        this.mOnCheckedChangeListener = new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.2
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                SDKLog.d(FloatInputView.TAG, "onCheckedChanged isChecked:" + z);
                if (z) {
                    FloatInputView.this.showPresetStatementWindow();
                }
            }
        };
        this.mOnDismissListener = new PopupWindow.OnDismissListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.3
            @Override // android.widget.PopupWindow.OnDismissListener
            public void onDismiss() {
                SDKLog.d(FloatInputView.TAG, "onDismiss");
                FloatInputView.this.setPresetStatementCheckedDelayed();
            }
        };
    }

    public FloatInputView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mKeyBoardShow = false;
        this.mOnItemClickListener = new AdapterView.OnItemClickListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.1
            @Override // android.widget.AdapterView.OnItemClickListener
            public void onItemClick(AdapterView<?> adapterView, View view, int i2, long j) {
                SDKLog.d(FloatInputView.TAG, "OnItemClickListener");
                FloatInputView.this.onPresetStatementSelect(i2);
                FloatInputView.this.hidePresetStatementWindow();
            }
        };
        this.mOnCheckedChangeListener = new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.2
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                SDKLog.d(FloatInputView.TAG, "onCheckedChanged isChecked:" + z);
                if (z) {
                    FloatInputView.this.showPresetStatementWindow();
                }
            }
        };
        this.mOnDismissListener = new PopupWindow.OnDismissListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.3
            @Override // android.widget.PopupWindow.OnDismissListener
            public void onDismiss() {
                SDKLog.d(FloatInputView.TAG, "onDismiss");
                FloatInputView.this.setPresetStatementCheckedDelayed();
            }
        };
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
        init();
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == R.id.ecg_chatui_float_input_message) {
            onMessageClick();
        }
    }

    @Override // android.view.View, android.view.KeyEvent.Callback
    public boolean onKeyDown(int i, KeyEvent keyEvent) {
        if (this.mPresetStatementPopup.onKeyDown(i, keyEvent)) {
            return true;
        }
        return super.onKeyDown(i, keyEvent);
    }

    private void initView() {
        this.mContainerView = findViewById(R.id.ecg_chatui_float_input_layout);
        this.mPresetStatementView = (CheckBox) findViewById(R.id.ecg_chatui_float_input_pre_stat);
        this.mInputView = (FloatInputTextView) findViewById(R.id.ecg_chatui_float_input_edit);
        this.mMessageView = (Button) findViewById(R.id.ecg_chatui_float_input_message);
        this.mPresetStatementView.setText(LanguageManager.getLangKey(LanguageKey.KEY_PRESET));
        this.mMessageView.setText(LanguageManager.getLangKey(LanguageKey.KEY_SEND));
    }

    private void init() {
        this.mPresetStatementView.setOnCheckedChangeListener(this.mOnCheckedChangeListener);
        this.mMessageView.setOnClickListener(this);
        this.mPresetStatementView.postDelayed(new Runnable() { // from class: com.elex.ecg.chatui.widget.FloatInputView.4
            @Override // java.lang.Runnable
            public void run() {
                FloatInputView.this.mPresetStatementView.setChecked(true);
                FloatInputView.this.showPresetStatementWindow();
            }
        }, 0L);
        getViewTreeObserver().addOnGlobalLayoutListener(new ViewTreeObserver.OnGlobalLayoutListener() { // from class: com.elex.ecg.chatui.widget.FloatInputView.5
            private int previousDiff = -1;

            @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
            public void onGlobalLayout() {
                int heightDifference = FloatInputView.this.getHeightDifference();
                if (this.previousDiff != heightDifference) {
                    if (heightDifference > 300) {
                        FloatInputView.this.onSoftKeyBoardShow();
                    } else {
                        FloatInputView.this.onSoftKeyBoardHide();
                    }
                }
                this.previousDiff = heightDifference;
            }
        });
    }

    public void setInputEnable(boolean z) {
        this.mInputView.setEnabled(z);
        this.mMessageView.setEnabled(z);
    }

    public void setInputHint(CharSequence charSequence) {
        this.mInputView.setHint(charSequence);
    }

    public void setInputText(CharSequence charSequence) {
        int length = TextUtils.isEmpty(charSequence) ? 0 : charSequence.length();
        this.mInputView.setText(charSequence);
        this.mInputView.setSelection(length);
    }

    public void setPresetStatementList(List<PresetStatement> list) {
        this.mPresetStatementList = list;
        PresetStatementAdapter presetStatementAdapter = this.mAdapter;
        if (presetStatementAdapter != null) {
            presetStatementAdapter.setData(list);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int getHeightDifference() {
        Rect rect = new Rect();
        getWindowVisibleDisplayFrame(rect);
        return getRootView().getHeight() - rect.bottom;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSoftKeyBoardShow() {
        this.mKeyBoardShow = true;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSoftKeyBoardHide() {
        this.mKeyBoardShow = false;
    }

    public String getText() {
        return this.mInputView.getText().toString();
    }

    private void onMessageClick() {
        String string = this.mInputView.getText().toString();
        Listener listener = this.mListener;
        if (listener == null || !listener.sendMessage(string, false)) {
            return;
        }
        this.mInputView.setText((CharSequence) null);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showPresetStatementWindow() {
        SDKLog.d(TAG, "showPresetStatementWindow");
        if (this.mAdapter == null) {
            this.mAdapter = new PresetStatementAdapter(getContext(), this.mPresetStatementList);
        }
        if (this.mPresetStatementPopup == null) {
            ListPopupWindow listPopupWindow = new ListPopupWindow(getContext());
            this.mPresetStatementPopup = listPopupWindow;
            listPopupWindow.setAnchorView(this);
            this.mPresetStatementPopup.setBackgroundDrawable(new ColorDrawable(ViewCompat.MEASURED_STATE_MASK));
            this.mPresetStatementPopup.setModal(true);
            this.mPresetStatementPopup.setAdapter(this.mAdapter);
            this.mPresetStatementPopup.setOnItemClickListener(this.mOnItemClickListener);
            this.mPresetStatementPopup.setOnDismissListener(this.mOnDismissListener);
        }
        this.mPresetStatementPopup.show();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void hidePresetStatementWindow() {
        SDKLog.d(TAG, "hidePresetStatementWindow");
        ListPopupWindow listPopupWindow = this.mPresetStatementPopup;
        if (listPopupWindow != null) {
            listPopupWindow.dismiss();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onPresetStatementSelect(int i) {
        Listener listener;
        PresetStatement item = this.mAdapter.getItem(i);
        if (item == null || (listener = this.mListener) == null) {
            return;
        }
        listener.sendPresetStatement(item);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void setPresetStatementCheckedDelayed() {
        CheckBox checkBox = this.mPresetStatementView;
        if (checkBox != null) {
            checkBox.postDelayed(new Runnable() { // from class: com.elex.ecg.chatui.widget.FloatInputView.6
                @Override // java.lang.Runnable
                public void run() {
                    if (FloatInputView.this.mPresetStatementView == null || !FloatInputView.this.mPresetStatementView.isChecked()) {
                        return;
                    }
                    FloatInputView.this.mPresetStatementView.setOnCheckedChangeListener(null);
                    FloatInputView.this.mPresetStatementView.setChecked(false);
                    FloatInputView.this.mPresetStatementView.setOnCheckedChangeListener(FloatInputView.this.mOnCheckedChangeListener);
                }
            }, 50L);
        }
    }

    public boolean isSoftKeyBoardShow() {
        return this.mKeyBoardShow;
    }

    public void postHideSoftKeyBoard() {
        post(new Runnable() { // from class: com.elex.ecg.chatui.widget.FloatInputView.7
            @Override // java.lang.Runnable
            public void run() {
                FloatInputView.this.hideSoftKeyBoard();
            }
        });
    }

    public void hideSoftKeyBoard() {
        InputMethodManager inputMethodManager = (InputMethodManager) getContext().getSystemService("input_method");
        if (inputMethodManager == null || this.mInputView.getWindowToken() == null) {
            return;
        }
        inputMethodManager.hideSoftInputFromWindow(getWindowToken(), 0);
        this.mKeyBoardShow = false;
    }

    public void postShowSoftKeyBoard() {
        post(new Runnable() { // from class: com.elex.ecg.chatui.widget.FloatInputView.8
            @Override // java.lang.Runnable
            public void run() {
                FloatInputView.this.showSoftKeyBoard();
            }
        });
    }

    public void showSoftKeyBoard() {
        InputMethodManager inputMethodManager = (InputMethodManager) getContext().getSystemService("input_method");
        if (inputMethodManager != null) {
            this.mInputView.requestFocus();
            inputMethodManager.showSoftInput(this.mInputView, 0);
            this.mKeyBoardShow = true;
        }
    }

    public void setListener(Listener listener) {
        this.mListener = listener;
    }
}
