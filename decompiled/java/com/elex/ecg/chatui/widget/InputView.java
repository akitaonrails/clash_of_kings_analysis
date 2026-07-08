package com.elex.ecg.chatui.widget;

import android.content.Context;
import android.graphics.Rect;
import android.text.TextUtils;
import android.util.AttributeSet;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.view.inputmethod.InputMethodManager;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.ImageView;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.emoj.model.Emoji;
import com.elex.chatservice.verify.VerifiedManager;
import com.elex.ecg.chatui.activity.ChatMainActivity;
import com.elex.ecg.chatui.data.model.IFriend;
import com.elex.ecg.chatui.lib.R;
import com.elex.ecg.chatui.view.emoji.EmojiPanel;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener;
import com.elex.ecg.chatui.view.emoji.listener.OnEmojiSubscribeListener;
import com.elex.ecg.chatui.widget.InputAtTextView;
import com.elex.ecg.chatui.widget.VoiceRecordView;
import java.lang.ref.WeakReference;
import java.util.List;
import skin.support.content.res.SkinCompatResources;
import skin.support.widget.SkinCompatLinearLayout;

/* JADX INFO: loaded from: classes3.dex */
public class InputView extends SkinCompatLinearLayout implements View.OnClickListener {
    private static final int MIN_KEYBOARD_HEIGHT = 300;
    private static final String TAG = "InputView";
    private MyGlobalLayoutListener listener;
    private View mContainerView;
    private EmojiPanel mEmojPanel;
    private View mEmojiLayout;
    private CheckBox mEmojiView;
    private View mHornLayout;
    private boolean mHornMode;
    private CheckBox mHornView;
    private InputAtTextView mInputView;
    private boolean mKeyBoardShow;
    private Listener mListener;
    private ImageView mMessageView;
    private ImageView mRedPackageView;
    private ImageView mVoiceButton;
    private boolean mVoiceMode;
    private VoiceRecordView mVoiceRecordView;

    public interface Listener {
        boolean sendAtMessage(String str, InputAtTextView.EntryList entryList, boolean z);

        void sendEmoj(Emoji emoji);

        boolean sendMessage(String str, boolean z);

        void sendRedPackage();

        void sendVoiceMessage(String str, int i);
    }

    private void onInputClick() {
    }

    public InputView(Context context) {
        super(context);
        this.mKeyBoardShow = false;
        this.mHornMode = false;
        this.mVoiceMode = false;
    }

    public InputView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mKeyBoardShow = false;
        this.mHornMode = false;
        this.mVoiceMode = false;
    }

    public InputView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mKeyBoardShow = false;
        this.mHornMode = false;
        this.mVoiceMode = false;
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
        init();
    }

    private void initView() {
        this.mContainerView = findViewById(R.id.ecg_chatui_input_layout);
        this.mVoiceButton = (ImageView) findViewById(R.id.ecg_chatui_input_voice_button);
        this.mVoiceRecordView = (VoiceRecordView) findViewById(R.id.ecg_chatui_input_voice);
        this.mHornLayout = findViewById(R.id.ecg_chatui_input_horn_layout);
        CheckBox checkBox = (CheckBox) findViewById(R.id.ecg_chatui_input_horn);
        this.mHornView = checkBox;
        checkBox.setVisibility(ChatMainActivity.isInPve() ? 8 : 0);
        this.mInputView = (InputAtTextView) findViewById(R.id.ecg_chatui_input_edit);
        this.mRedPackageView = (ImageView) findViewById(R.id.ecg_chatui_input_red_package);
        this.mEmojiLayout = findViewById(R.id.ecg_chatui_input_emoji_layout);
        this.mEmojiView = (CheckBox) findViewById(R.id.ecg_chatui_input_emoji);
        this.mMessageView = (ImageView) findViewById(R.id.ecg_chatui_input_message);
        this.mEmojPanel = (EmojiPanel) findViewById(R.id.ecg_chatui_input_emoj_panel);
    }

    public void onEmojiChanage() {
        EmojiPanel emojiPanel = this.mEmojPanel;
        if (emojiPanel != null) {
            emojiPanel.handleEmojiEvent();
        }
    }

    private void init() {
        this.mVoiceButton.setOnClickListener(this);
        this.mMessageView.setOnClickListener(this);
        this.mHornView.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.widget.InputView$$ExternalSyntheticLambda0
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public final void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                this.f$0.m366lambda$init$0$comelexecgchatuiwidgetInputView(compoundButton, z);
            }
        });
        this.mVoiceRecordView.setVoiceRecordListener(new VoiceRecordView.VoiceRecordListener() { // from class: com.elex.ecg.chatui.widget.InputView.1
            @Override // com.elex.ecg.chatui.widget.VoiceRecordView.VoiceRecordListener
            public void onRecordCancel() {
            }

            @Override // com.elex.ecg.chatui.widget.VoiceRecordView.VoiceRecordListener
            public void onRecordFinish(String str, int i) {
                if (InputView.this.mListener != null) {
                    InputView.this.mListener.sendVoiceMessage(str, i);
                }
            }
        });
        this.mInputView.setOnFocusChangeListener(new View.OnFocusChangeListener() { // from class: com.elex.ecg.chatui.widget.InputView$$ExternalSyntheticLambda1
            @Override // android.view.View.OnFocusChangeListener
            public final void onFocusChange(View view, boolean z) {
                this.f$0.m368lambda$init$2$comelexecgchatuiwidgetInputView(view, z);
            }
        });
        this.mRedPackageView.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.widget.InputView$$ExternalSyntheticLambda2
            @Override // android.view.View.OnClickListener
            public final void onClick(View view) {
                this.f$0.m369lambda$init$3$comelexecgchatuiwidgetInputView(view);
            }
        });
        this.mEmojiView.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { // from class: com.elex.ecg.chatui.widget.InputView$$ExternalSyntheticLambda3
            @Override // android.widget.CompoundButton.OnCheckedChangeListener
            public final void onCheckedChanged(CompoundButton compoundButton, boolean z) {
                this.f$0.m370lambda$init$4$comelexecgchatuiwidgetInputView(compoundButton, z);
            }
        });
        if (EmojiManager.getInstance().isShowEmojiTip()) {
            this.mEmojiView.setButtonDrawable(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecgnc_icon_inputview_emoji_red));
        } else {
            this.mEmojiView.setButtonDrawable(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_inputview_emoji_id));
        }
        this.mEmojPanel.setOnEmojiClickListener(new OnEmojiClickListener() { // from class: com.elex.ecg.chatui.widget.InputView$$ExternalSyntheticLambda4
            @Override // com.elex.ecg.chatui.view.emoji.listener.OnEmojiClickListener
            public final void onEmojiClick(ImageView imageView, Emoji emoji) {
                this.f$0.m371lambda$init$5$comelexecgchatuiwidgetInputView(imageView, emoji);
            }
        });
        this.mEmojPanel.setOnSubscribeListener(new OnEmojiSubscribeListener() { // from class: com.elex.ecg.chatui.widget.InputView$$ExternalSyntheticLambda5
            @Override // com.elex.ecg.chatui.view.emoji.listener.OnEmojiSubscribeListener
            public final void onEmojiSubscribe() {
                this.f$0.m372lambda$init$6$comelexecgchatuiwidgetInputView();
            }
        });
        this.listener = new MyGlobalLayoutListener(this);
        getViewTreeObserver().addOnGlobalLayoutListener(this.listener);
    }

    /* JADX INFO: renamed from: lambda$init$0$com-elex-ecg-chatui-widget-InputView, reason: not valid java name */
    /* synthetic */ void m366lambda$init$0$comelexecgchatuiwidgetInputView(CompoundButton compoundButton, boolean z) {
        onHornCheckedChanged(z);
    }

    /* JADX INFO: renamed from: lambda$init$2$com-elex-ecg-chatui-widget-InputView, reason: not valid java name */
    /* synthetic */ void m368lambda$init$2$comelexecgchatuiwidgetInputView(View view, boolean z) {
        if (!z || VerifiedManager.checkVerified(view.getContext())) {
            return;
        }
        post(new Runnable() { // from class: com.elex.ecg.chatui.widget.InputView$$ExternalSyntheticLambda6
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m367lambda$init$1$comelexecgchatuiwidgetInputView();
            }
        });
    }

    /* JADX INFO: renamed from: lambda$init$1$com-elex-ecg-chatui-widget-InputView, reason: not valid java name */
    /* synthetic */ void m367lambda$init$1$comelexecgchatuiwidgetInputView() {
        m372lambda$init$6$comelexecgchatuiwidgetInputView();
        this.mInputView.clearFocus();
    }

    /* JADX INFO: renamed from: lambda$init$3$com-elex-ecg-chatui-widget-InputView, reason: not valid java name */
    /* synthetic */ void m369lambda$init$3$comelexecgchatuiwidgetInputView(View view) {
        Listener listener;
        if (!VerifiedManager.checkVerified(view.getContext()) || (listener = this.mListener) == null) {
            return;
        }
        listener.sendRedPackage();
    }

    /* JADX INFO: renamed from: lambda$init$4$com-elex-ecg-chatui-widget-InputView, reason: not valid java name */
    /* synthetic */ void m370lambda$init$4$comelexecgchatuiwidgetInputView(CompoundButton compoundButton, boolean z) {
        if (VerifiedManager.checkVerified(compoundButton.getContext())) {
            onEmojiCheckedChanged(z);
        }
    }

    /* JADX INFO: renamed from: lambda$init$5$com-elex-ecg-chatui-widget-InputView, reason: not valid java name */
    /* synthetic */ void m371lambda$init$5$comelexecgchatuiwidgetInputView(ImageView imageView, Emoji emoji) {
        if (emoji.isSupportInput()) {
            EmojiManager.input(this.mInputView, emoji);
            return;
        }
        Listener listener = this.mListener;
        if (listener != null) {
            listener.sendEmoj(emoji);
        }
    }

    public void setEnable(boolean z, boolean z2, boolean z3, boolean z4) {
        int dimension = 0;
        this.mVoiceButton.setVisibility(z ? 0 : 8);
        this.mHornLayout.setVisibility(z2 ? 0 : 8);
        this.mRedPackageView.setVisibility(z3 ? 0 : 8);
        this.mEmojiLayout.setVisibility(z4 ? 0 : 8);
        ViewGroup.LayoutParams layoutParams = this.mInputView.getLayoutParams();
        if (!z && !z2) {
            dimension = (int) getResources().getDimension(com.elex.ecg.chatui.skin.R.dimen.ecg_chatui_actionbar_close_padding_id);
        }
        if (layoutParams instanceof ViewGroup.MarginLayoutParams) {
            ((ViewGroup.MarginLayoutParams) layoutParams).leftMargin = dimension;
        }
        this.mInputView.setLayoutParams(layoutParams);
        ViewGroup.LayoutParams layoutParams2 = this.mVoiceRecordView.getLayoutParams();
        if (layoutParams2 instanceof ViewGroup.MarginLayoutParams) {
            ((ViewGroup.MarginLayoutParams) layoutParams2).leftMargin = dimension;
        }
        this.mVoiceRecordView.setLayoutParams(layoutParams2);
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

    public void setInputAtList(List<InputAtTextView.Entry> list) {
        this.mInputView.setInputAtList(list);
    }

    public void setData(List<IFriend> list) {
        this.mInputView.setData(list);
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == R.id.ecg_chatui_input_voice_button) {
            if (VerifiedManager.checkVerified(view.getContext())) {
                onVoiceClick();
            }
        } else if (view.getId() == R.id.ecg_chatui_input_edit) {
            onInputClick();
        } else if (view.getId() == R.id.ecg_chatui_input_message) {
            onMessageClick();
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
        this.mEmojiView.setChecked(false);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onSoftKeyBoardHide() {
        this.mKeyBoardShow = false;
    }

    private void onVoiceClick() {
        if (this.mVoiceMode) {
            hideVoice();
            postShowSoftKeyBoard();
        } else {
            showVoice();
            hideEmojiPanel();
            postHideSoftKeyBoard();
        }
    }

    public String getText() {
        return this.mInputView.getText().toString();
    }

    public InputAtTextView.EntryList getAtList() {
        return this.mInputView.getAtList();
    }

    private void onMessageClick() {
        String string = this.mInputView.getText().toString();
        if (this.mListener != null) {
            if (this.mInputView.hasAtList()) {
                if (this.mListener.sendAtMessage(string, this.mInputView.getAtList(), this.mHornMode)) {
                    this.mInputView.setText((CharSequence) null);
                    this.mInputView.clearAtList();
                    return;
                }
                return;
            }
            if (this.mListener.sendMessage(string, this.mHornMode)) {
                this.mInputView.setText((CharSequence) null);
                this.mInputView.clearAtList();
            }
        }
    }

    private void onHornCheckedChanged(boolean z) {
        int i;
        if (z) {
            showSoftKeyBoard();
            hideEmojiPanel();
        }
        this.mHornMode = z;
        View view = this.mContainerView;
        if (z) {
            i = com.elex.ecg.chatui.skin.R.color.ecg_chatui_chat_inputview_horn_background_id;
        } else {
            i = com.elex.ecg.chatui.skin.R.color.ecg_chatui_chat_inputview_background_id;
        }
        view.setBackgroundResource(i);
        this.mEmojiLayout.setVisibility(z ? 8 : 0);
    }

    private void onEmojiCheckedChanged(boolean z) {
        if (z) {
            hideVoice();
            m372lambda$init$6$comelexecgchatuiwidgetInputView();
            showEmojiPanel();
        } else {
            hideEmojiPanel();
        }
        if (EmojiManager.getInstance().isShowEmojiTip()) {
            this.mEmojiView.setButtonDrawable(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecgnc_icon_inputview_emoji_red));
        } else {
            this.mEmojiView.setButtonDrawable(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecg_chatui_chat_inputview_emoji_id));
        }
    }

    private void showEmojiPanel() {
        EmojiPanel emojiPanel = this.mEmojPanel;
        if (emojiPanel != null) {
            emojiPanel.setVisibility(0);
        }
        EmojiManager.getInstance().onEmojiClick();
    }

    public void hideEmojiPanel() {
        EmojiPanel emojiPanel = this.mEmojPanel;
        if (emojiPanel != null) {
            emojiPanel.setVisibility(8);
        }
    }

    private void showVoice() {
        this.mVoiceButton.setImageDrawable(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecgnc_icon_inputview_keyword));
        this.mVoiceRecordView.showVoice();
        this.mVoiceMode = true;
    }

    private void hideVoice() {
        this.mVoiceButton.setImageDrawable(SkinCompatResources.getDrawable(getContext(), com.elex.ecg.chatui.skin.R.drawable.ecgnc_icon_inputview_voice));
        this.mVoiceRecordView.hideVoice();
        this.mVoiceMode = false;
    }

    public boolean isSoftKeyBoardShow() {
        return this.mKeyBoardShow;
    }

    public void postHideSoftKeyBoard() {
        post(new Runnable() { // from class: com.elex.ecg.chatui.widget.InputView.2
            @Override // java.lang.Runnable
            public void run() {
                InputView.this.m372lambda$init$6$comelexecgchatuiwidgetInputView();
            }
        });
    }

    /* JADX INFO: renamed from: hideSoftKeyBoard, reason: merged with bridge method [inline-methods] */
    public void m372lambda$init$6$comelexecgchatuiwidgetInputView() {
        InputMethodManager inputMethodManager = (InputMethodManager) getContext().getSystemService("input_method");
        if (inputMethodManager == null || this.mInputView.getWindowToken() == null) {
            return;
        }
        inputMethodManager.hideSoftInputFromWindow(getWindowToken(), 0);
        this.mKeyBoardShow = false;
    }

    public void postShowSoftKeyBoard() {
        post(new Runnable() { // from class: com.elex.ecg.chatui.widget.InputView.3
            @Override // java.lang.Runnable
            public void run() {
                InputView.this.showSoftKeyBoard();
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

    @Override // android.view.ViewGroup, android.view.View
    protected void onDetachedFromWindow() {
        SDKLog.d(TAG, "onDetachedFromWindow");
        getViewTreeObserver().removeOnGlobalLayoutListener(this.listener);
        super.onDetachedFromWindow();
    }

    private static class MyGlobalLayoutListener implements ViewTreeObserver.OnGlobalLayoutListener {
        private WeakReference<InputView> outer;
        private int previousDiff = -1;

        public MyGlobalLayoutListener(InputView inputView) {
            this.outer = new WeakReference<>(inputView);
        }

        @Override // android.view.ViewTreeObserver.OnGlobalLayoutListener
        public void onGlobalLayout() {
            InputView inputView = this.outer.get();
            if (inputView != null) {
                int heightDifference = inputView.getHeightDifference();
                if (this.previousDiff != heightDifference) {
                    if (heightDifference > 300) {
                        inputView.onSoftKeyBoardShow();
                    } else {
                        inputView.onSoftKeyBoardHide();
                    }
                }
                this.previousDiff = heightDifference;
            }
        }
    }
}
