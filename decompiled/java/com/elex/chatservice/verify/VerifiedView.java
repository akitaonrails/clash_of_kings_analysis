package com.elex.chatservice.verify;

import android.content.Context;
import android.text.Editable;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.util.AttributeSet;
import android.view.View;
import android.widget.Button;
import android.widget.CompoundButton;
import android.widget.EditText;
import android.widget.RadioButton;
import android.widget.RelativeLayout;
import com.elex.chatservice.R;

/* JADX INFO: loaded from: classes3.dex */
public class VerifiedView extends RelativeLayout implements CompoundButton.OnCheckedChangeListener, TextWatcher, View.OnClickListener {
    private static final String TAG = "VerifiedView";
    public static final int TYPE_ID_CARD = 0;
    public static final int TYPE_OTHER = 2;
    public static final int TYPE_PASS_PORT = 1;
    private Button mCancelButton;
    private View.OnClickListener mCancelClick;
    private View mCancelDivierView;
    private int mCheckedId;
    private Button mConfirmButton;
    private View.OnClickListener mConfirmClick;
    private RadioButton mIdCardButton;
    private EditText mIdView;
    private EditText mNameView;
    private RadioButton mOtherButton;
    private RadioButton mPassportButton;
    private boolean mProtectFromCheckedChange;

    @Override // android.text.TextWatcher
    public void afterTextChanged(Editable editable) {
    }

    @Override // android.text.TextWatcher
    public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
    }

    public VerifiedView(Context context) {
        super(context);
        this.mCheckedId = -1;
        this.mProtectFromCheckedChange = false;
    }

    public VerifiedView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mCheckedId = -1;
        this.mProtectFromCheckedChange = false;
    }

    public VerifiedView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mCheckedId = -1;
        this.mProtectFromCheckedChange = false;
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        initView();
    }

    private void initView() {
        this.mIdCardButton = (RadioButton) findViewById(R.id.verified_id_card);
        this.mPassportButton = (RadioButton) findViewById(R.id.verified_passport);
        this.mOtherButton = (RadioButton) findViewById(R.id.verified_other);
        this.mNameView = (EditText) findViewById(R.id.verified_name);
        this.mIdView = (EditText) findViewById(R.id.verified_id);
        this.mConfirmButton = (Button) findViewById(R.id.verified_confirm);
        this.mCancelDivierView = findViewById(R.id.verified_cancel_divider);
        this.mCancelButton = (Button) findViewById(R.id.verified_cancel);
        this.mIdCardButton.setOnCheckedChangeListener(this);
        this.mPassportButton.setOnCheckedChangeListener(this);
        this.mOtherButton.setOnCheckedChangeListener(this);
        this.mNameView.addTextChangedListener(this);
        this.mIdView.addTextChangedListener(this);
        this.mConfirmButton.setOnClickListener(this);
        this.mCancelButton.setOnClickListener(this);
        this.mConfirmButton.setClickable(false);
        this.mCheckedId = this.mIdCardButton.getId();
    }

    @Override // android.widget.CompoundButton.OnCheckedChangeListener
    public void onCheckedChanged(CompoundButton compoundButton, boolean z) {
        if (this.mProtectFromCheckedChange) {
            return;
        }
        setCheck(compoundButton, z);
    }

    @Override // android.text.TextWatcher
    public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
        setConfirmButtonEnable();
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        View.OnClickListener onClickListener;
        if (R.id.verified_confirm == view.getId()) {
            View.OnClickListener onClickListener2 = this.mConfirmClick;
            if (onClickListener2 != null) {
                onClickListener2.onClick(view);
                return;
            }
            return;
        }
        if (R.id.verified_cancel != view.getId() || (onClickListener = this.mCancelClick) == null) {
            return;
        }
        onClickListener.onClick(view);
    }

    public void setCancelable(boolean z) {
        this.mCancelDivierView.setVisibility(z ? 0 : 8);
        this.mCancelButton.setVisibility(z ? 0 : 8);
    }

    public void setConfirmClick(View.OnClickListener onClickListener) {
        this.mConfirmClick = onClickListener;
    }

    public void setCancelClick(View.OnClickListener onClickListener) {
        this.mCancelClick = onClickListener;
    }

    public int getType() {
        if (R.id.verified_id_card == this.mCheckedId) {
            return 0;
        }
        return R.id.verified_passport == this.mCheckedId ? 1 : 2;
    }

    public String getName() {
        if (TextUtils.isEmpty(this.mNameView.getText())) {
            return "";
        }
        return this.mNameView.getText().toString();
    }

    public String getIdCard() {
        if (TextUtils.isEmpty(this.mIdView.getText())) {
            return "";
        }
        return this.mIdView.getText().toString();
    }

    private void setCheck(CompoundButton compoundButton, boolean z) {
        this.mProtectFromCheckedChange = true;
        if (this.mCheckedId == compoundButton.getId()) {
            compoundButton.setChecked(true);
        } else {
            setCheckedStateForView(this.mCheckedId, false);
            setCheckedId(compoundButton.getId());
        }
        this.mProtectFromCheckedChange = false;
    }

    private void setCheckedId(int i) {
        this.mCheckedId = i;
    }

    private void setCheckedStateForView(int i, boolean z) {
        View viewFindViewById = findViewById(i);
        if (viewFindViewById == null || !(viewFindViewById instanceof RadioButton)) {
            return;
        }
        ((RadioButton) viewFindViewById).setChecked(z);
    }

    private void setConfirmButtonEnable() {
        if (TextUtils.isEmpty(this.mNameView.getText()) || TextUtils.isEmpty(this.mIdView.getText())) {
            this.mConfirmButton.setClickable(false);
            this.mConfirmButton.setBackgroundResource(R.drawable.btn_grey);
        } else {
            this.mConfirmButton.setClickable(true);
            this.mConfirmButton.setBackgroundResource(R.drawable.btn_green3);
        }
    }
}
