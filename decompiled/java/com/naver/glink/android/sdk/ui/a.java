package com.naver.glink.android.sdk.ui;

import android.app.AlertDialog;
import android.app.Dialog;
import android.app.DialogFragment;
import android.app.FragmentManager;
import android.content.DialogInterface;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.text.TextUtils;
import com.naver.glink.android.sdk.R;

/* JADX INFO: compiled from: AlertDialogFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class a extends DialogFragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final String f167a = "com.naver.glink.ARG_MESSAGE";
    public static final String b = "com.naver.glink.ARG_POSITIVE_NAME";
    public static final String c = "com.naver.glink.ARG_NEGATIVE_NAME";
    private AbstractDialogInterfaceOnClickListenerC0079a d;

    private static String a() {
        return com.naver.glink.android.sdk.c.a(R.string.confirm);
    }

    private static String b() {
        return com.naver.glink.android.sdk.c.a(R.string.cancel);
    }

    public static void a(FragmentManager fragmentManager, String str, AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
        a(fragmentManager, str, a(), b(), abstractDialogInterfaceOnClickListenerC0079a);
    }

    public static void a(FragmentManager fragmentManager, String str, String str2, String str3, AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
        a aVarA = a(str, str2, str3);
        aVarA.a(abstractDialogInterfaceOnClickListenerC0079a);
        aVarA.show(fragmentManager, (String) null);
    }

    public static void a(FragmentManager fragmentManager, String str) {
        a(str, a(), (String) null).show(fragmentManager, (String) null);
    }

    public static void b(FragmentManager fragmentManager, String str, AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
        a aVarA = a(str, a(), (String) null);
        aVarA.a(abstractDialogInterfaceOnClickListenerC0079a);
        aVarA.show(fragmentManager, (String) null);
    }

    public static a a(String str, String str2, String str3) {
        a aVar = new a();
        Bundle bundle = new Bundle();
        bundle.putString(f167a, str);
        bundle.putString(b, str2);
        bundle.putString(c, str3);
        aVar.setArguments(bundle);
        return aVar;
    }

    public void a(AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
        this.d = abstractDialogInterfaceOnClickListenerC0079a;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        AlertDialog.Builder message = new AlertDialog.Builder(getActivity(), android.R.style.Theme.Holo.Light.Dialog).setMessage(getArguments().getString(f167a));
        String string = getArguments().getString(b);
        if (!TextUtils.isEmpty(string)) {
            message.setPositiveButton(string, this.d);
        }
        String string2 = getArguments().getString(c);
        if (!TextUtils.isEmpty(string2)) {
            message.setNegativeButton(string2, this.d);
        }
        return message.create();
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        getDialog().getWindow().setBackgroundDrawable(new ColorDrawable(0));
        super.onStart();
    }

    @Override // android.app.DialogFragment, android.content.DialogInterface.OnDismissListener
    public void onDismiss(DialogInterface dialogInterface) {
        super.onDismiss(dialogInterface);
        AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a = this.d;
        if (abstractDialogInterfaceOnClickListenerC0079a != null) {
            abstractDialogInterfaceOnClickListenerC0079a.a(dialogInterface);
        }
    }

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: AlertDialogFragment.java */
    public static abstract class AbstractDialogInterfaceOnClickListenerC0079a implements DialogInterface.OnClickListener {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private AbstractDialogInterfaceOnClickListenerC0079a f168a;
        private boolean b = false;

        public AbstractDialogInterfaceOnClickListenerC0079a() {
        }

        public AbstractDialogInterfaceOnClickListenerC0079a(AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a) {
            this.f168a = abstractDialogInterfaceOnClickListenerC0079a;
        }

        @Override // android.content.DialogInterface.OnClickListener
        public void onClick(DialogInterface dialogInterface, int i) {
            AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a = this.f168a;
            if (abstractDialogInterfaceOnClickListenerC0079a != null) {
                abstractDialogInterfaceOnClickListenerC0079a.onClick(dialogInterface, i);
            }
            if (i == -1) {
                a(dialogInterface, i);
            }
            if (i == -2) {
                b(dialogInterface, i);
            }
            if (this.b) {
                return;
            }
            this.b = true;
            b(dialogInterface);
        }

        public void a(DialogInterface dialogInterface, int i) {
            AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a = this.f168a;
            if (abstractDialogInterfaceOnClickListenerC0079a != null) {
                abstractDialogInterfaceOnClickListenerC0079a.a(dialogInterface, i);
            }
        }

        public void b(DialogInterface dialogInterface, int i) {
            AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a = this.f168a;
            if (abstractDialogInterfaceOnClickListenerC0079a != null) {
                abstractDialogInterfaceOnClickListenerC0079a.b(dialogInterface, i);
            }
        }

        public void a(DialogInterface dialogInterface) {
            AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a = this.f168a;
            if (abstractDialogInterfaceOnClickListenerC0079a != null) {
                abstractDialogInterfaceOnClickListenerC0079a.a(dialogInterface);
            }
            if (this.b) {
                return;
            }
            this.b = true;
            b(dialogInterface);
        }

        public void b(DialogInterface dialogInterface) {
            if (this.b) {
                return;
            }
            AbstractDialogInterfaceOnClickListenerC0079a abstractDialogInterfaceOnClickListenerC0079a = this.f168a;
            if (abstractDialogInterfaceOnClickListenerC0079a != null) {
                abstractDialogInterfaceOnClickListenerC0079a.b(dialogInterface);
            }
            this.b = true;
        }
    }
}
