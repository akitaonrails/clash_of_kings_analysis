package com.elex.timeline.view;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import androidx.fragment.app.Fragment;
import androidx.fragment.app.FragmentActivity;
import androidx.fragment.app.FragmentTransaction;
import com.elex.timeline.R;

/* JADX INFO: loaded from: classes3.dex */
public abstract class BaseFragmentActivity extends FragmentActivity {
    public static final String FRAGMENT_CLASSNAME = "fragment_class_name";
    private Fragment fragment;
    private String fragmentClassName;

    public Fragment getFragment() {
        return this.fragment;
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.fragment_layout);
        getWindow().setBackgroundDrawable(null);
        Bundle extras = getIntent().getExtras();
        if (extras == null) {
            return;
        }
        String string = extras.getString(FRAGMENT_CLASSNAME);
        this.fragmentClassName = string;
        if (string != null) {
            Fragment fragmentInstantiate = getSupportFragmentManager().getFragmentFactory().instantiate(getClassLoader(), this.fragmentClassName);
            this.fragment = fragmentInstantiate;
            fragmentInstantiate.setArguments(extras);
            FragmentTransaction fragmentTransactionBeginTransaction = getSupportFragmentManager().beginTransaction();
            fragmentTransactionBeginTransaction.replace(R.id.fragment_content, this.fragment);
            fragmentTransactionBeginTransaction.commit();
        }
    }

    @Override // androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, android.app.Activity
    protected void onActivityResult(int i, int i2, Intent intent) {
        super.onActivityResult(i, i2, intent);
        Fragment fragment = this.fragment;
        if (fragment != null) {
            fragment.onActivityResult(i, i2, intent);
        }
    }

    public static void show(Context context, String str) {
        show(context, str, null, 0);
    }

    public static void show(Context context, String str, Bundle bundle) {
        show(context, str, bundle, 0);
    }

    public static void show(Context context, String str, Bundle bundle, int i) {
        Intent intent = new Intent(context, (Class<?>) BaseFragmentActivity.class);
        if (str != null) {
            intent.putExtra(FRAGMENT_CLASSNAME, str);
        }
        if (bundle != null) {
            intent.putExtras(bundle);
        }
        show(context, intent.getExtras(), i);
    }

    public static void show(Context context, Bundle bundle, int i) {
        Intent intent = new Intent(context, (Class<?>) BaseFragmentActivity.class);
        intent.putExtras(bundle);
        if (i != 0) {
            intent.addFlags(i);
        }
        context.startActivity(intent);
    }
}
