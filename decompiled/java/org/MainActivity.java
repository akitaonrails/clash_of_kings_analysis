package org;

import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import com.elex.timeline.manager.FirebaseManager;
import java.util.HashMap;

/* JADX INFO: loaded from: classes6.dex */
public class MainActivity extends Activity {
    WsClient client = null;

    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        String str = "" + System.currentTimeMillis();
        HashMap map = new HashMap();
        map.put("APPID", FirebaseManager.APP_ID);
        map.put("TIME", str);
        map.put("UID", "1380131787000001");
        map.put("SIGN", Utils.stringMD5(Utils.stringMD5("1000011380131787000001") + str));
        Button button = null;
        button.setOnClickListener(new View.OnClickListener() { // from class: org.MainActivity.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                MainActivity.this.connect();
            }
        });
        throw null;
    }

    /* JADX INFO: renamed from: org.MainActivity$2, reason: invalid class name */
    class AnonymousClass2 implements View.OnClickListener {
        AnonymousClass2() {
        }

        @Override // android.view.View.OnClickListener
        public void onClick(View view) {
            if (MainActivity.this.client != null) {
                MainActivity.this.client.close();
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void connect() {
        WsClient wsClient = this.client;
        if (wsClient != null) {
            wsClient.connect();
            new Thread(new Runnable() { // from class: org.MainActivity.3
                @Override // java.lang.Runnable
                public void run() {
                    MainActivity.this.runWS();
                }
            }).start();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void runWS() {
        while (true) {
            try {
                Thread.sleep(8000L);
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
            if (this.client.isOpen) {
                this.client.send("heartbeat");
                if (this.client.isClose) {
                    return;
                }
            }
        }
    }
}
