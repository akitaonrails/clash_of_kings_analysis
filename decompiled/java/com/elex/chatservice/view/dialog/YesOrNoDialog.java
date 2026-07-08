package com.elex.chatservice.view.dialog;

import android.app.Activity;
import android.os.Bundle;
import android.view.MotionEvent;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.Toast;
import com.elex.chatservice.R;
import com.elex.chatservice.util.ResUtil;

/* JADX INFO: loaded from: classes3.dex */
public class YesOrNoDialog extends Activity {
    private LinearLayout layout;

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.cs__confirm_dialog);
        LinearLayout linearLayout = (LinearLayout) findViewById(ResUtil.getId(this, "id", "exit_layout"));
        this.layout = linearLayout;
        linearLayout.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.dialog.YesOrNoDialog.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                Toast.makeText(YesOrNoDialog.this.getApplicationContext(), "提示：点击窗口外部关闭窗口！", 0).show();
            }
        });
    }

    @Override // android.app.Activity
    public boolean onTouchEvent(MotionEvent motionEvent) {
        finish();
        return true;
    }

    public void exitbutton1(View view) {
        finish();
    }

    public void exitbutton0(View view) {
        finish();
    }
}
