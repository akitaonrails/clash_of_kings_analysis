package com.naver.glink.android.sdk.ui.b;

import android.app.Dialog;
import android.app.DialogFragment;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.widget.RadioGroup;
import android.widget.Toast;
import com.naver.glink.android.sdk.R;
import java.util.Arrays;
import java.util.Iterator;

/* JADX INFO: compiled from: RecordSettingDialog.java */
/* JADX INFO: loaded from: classes5.dex */
public class c extends DialogFragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private a f309a;

    /* JADX INFO: compiled from: RecordSettingDialog.java */
    public interface a {
        void a(com.naver.glink.android.sdk.ui.b.a aVar);
    }

    public static c a() {
        Bundle bundle = new Bundle();
        c cVar = new c();
        cVar.setArguments(bundle);
        return cVar;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        Dialog dialogOnCreateDialog = super.onCreateDialog(bundle);
        dialogOnCreateDialog.getWindow().requestFeature(1);
        dialogOnCreateDialog.getWindow().addFlags(16777216);
        dialogOnCreateDialog.getWindow().addFlags(1024);
        dialogOnCreateDialog.getWindow().setBackgroundDrawable(new ColorDrawable(0));
        return dialogOnCreateDialog;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        super.onStart();
        WindowManager.LayoutParams attributes = getDialog().getWindow().getAttributes();
        attributes.gravity = 81;
        attributes.width = -1;
        attributes.height = -2;
        getDialog().getWindow().setAttributes(attributes);
        getDialog().getWindow().setWindowAnimations(R.style.record_setting_anim);
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.widget_record_setting_layout, viewGroup, false);
    }

    @Override // android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        View viewFindViewById = view.findViewById(R.id.record_setting_ok);
        View viewFindViewById2 = view.findViewById(R.id.record_setting_cancel);
        final RadioGroup radioGroup = (RadioGroup) view.findViewById(R.id.setting_quality_radio_group);
        final RadioGroup radioGroup2 = (RadioGroup) view.findViewById(R.id.setting_resolution_radio_group);
        viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.b.c.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                Iterator it = Arrays.asList("android.permission.WRITE_EXTERNAL_STORAGE").iterator();
                while (it.hasNext()) {
                    if (!com.naver.glink.android.sdk.c.a((String) it.next())) {
                        Toast.makeText(c.this.getActivity(), R.string.record_permission_error, 0).show();
                        c.this.dismiss();
                        return;
                    }
                }
                if (c.this.f309a != null) {
                    c.this.f309a.a(new com.naver.glink.android.sdk.ui.b.a(c.this.b(radioGroup2), c.this.a(radioGroup)));
                }
                c.this.dismiss();
            }
        });
        viewFindViewById2.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.b.c.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                c.this.dismiss();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int a(RadioGroup radioGroup) {
        int checkedRadioButtonId = radioGroup.getCheckedRadioButtonId();
        return checkedRadioButtonId == R.id.rb_quality_low ? com.naver.glink.android.sdk.ui.b.a.d : (checkedRadioButtonId != R.id.rb_quality_std && checkedRadioButtonId == R.id.rb_quality_high) ? com.naver.glink.android.sdk.ui.b.a.f : com.naver.glink.android.sdk.ui.b.a.e;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int b(RadioGroup radioGroup) {
        int checkedRadioButtonId = radioGroup.getCheckedRadioButtonId();
        return checkedRadioButtonId == R.id.rb_resolution_360 ? com.naver.glink.android.sdk.ui.b.a.f300a : checkedRadioButtonId == R.id.rb_resolution_480 ? com.naver.glink.android.sdk.ui.b.a.b : checkedRadioButtonId == R.id.rb_resolution_720 ? com.naver.glink.android.sdk.ui.b.a.c : com.naver.glink.android.sdk.ui.b.a.e;
    }

    @Override // android.app.Fragment
    public void onPause() {
        super.onPause();
    }

    @Override // android.app.Fragment
    public void onViewStateRestored(Bundle bundle) {
        super.onViewStateRestored(bundle);
        if (bundle == null || this.f309a != null) {
            return;
        }
        dismiss();
    }

    @Override // android.app.Fragment
    public void onDestroy() {
        super.onDestroy();
    }

    public void a(a aVar) {
        this.f309a = aVar;
    }
}
