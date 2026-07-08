package com.gamelumi.sdk.tools;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import android.widget.Toast;
import com.gamelumi.sdk.R;

/* JADX INFO: loaded from: classes3.dex */
public class ToastUtils {
    public static void showToast(Context context, String str) {
        Toast toast = new Toast(context);
        View viewInflate = LayoutInflater.from(context).inflate(R.layout.game100d_include_toast, (ViewGroup) null);
        ((TextView) viewInflate.findViewById(R.id.gamesdk_tv_toast_message)).setText(str);
        toast.setView(viewInflate);
        toast.setDuration(0);
        toast.setGravity(17, 0, 0);
        toast.show();
    }
}
