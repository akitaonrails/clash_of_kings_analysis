package net.londatiga.android;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;

/* JADX INFO: loaded from: classes6.dex */
public class ExampleActivity extends Activity {
    @Override // android.app.Activity
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.main_new_quick_action_3d);
        final QuickAction quickActionCreateQuickAction = QuickActionFactory.createQuickAction(this, true, 0);
        ((Button) findViewById(R.id.btn1)).setOnClickListener(new View.OnClickListener() { // from class: net.londatiga.android.ExampleActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                quickActionCreateQuickAction.show(view);
            }
        });
        ((Button) findViewById(R.id.btn2)).setOnClickListener(new View.OnClickListener() { // from class: net.londatiga.android.ExampleActivity.2
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                quickActionCreateQuickAction.show(view);
            }
        });
        ((Button) findViewById(R.id.btn3)).setOnClickListener(new View.OnClickListener() { // from class: net.londatiga.android.ExampleActivity.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                quickActionCreateQuickAction.show(view);
                quickActionCreateQuickAction.setAnimStyle(4);
            }
        });
    }
}
