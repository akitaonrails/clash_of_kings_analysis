package com.lee.pullrefresh;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.view.View;

/* JADX INFO: loaded from: classes5.dex */
public class MainActivity extends Activity implements View.OnClickListener {
    @Override // android.app.Activity
    protected void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        setContentView(R.layout.main_pull_refresh_demo);
        findViewById(R.id.listview).setOnClickListener(this);
        findViewById(R.id.webview).setOnClickListener(this);
        findViewById(R.id.scrollview).setOnClickListener(this);
    }

    @Override // android.view.View.OnClickListener
    public void onClick(View view) {
        if (view.getId() == R.id.listview) {
            startActivity(new Intent(this, (Class<?>) PullRefreshListViewActivity.class));
        } else if (view.getId() == R.id.scrollview) {
            startActivity(new Intent(this, (Class<?>) PullRefreshScrollViewActivity.class));
        } else if (view.getId() == R.id.webview) {
            startActivity(new Intent(this, (Class<?>) PullRefreshWebViewActivity.class));
        }
    }
}
