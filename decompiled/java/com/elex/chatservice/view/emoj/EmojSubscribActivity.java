package com.elex.chatservice.view.emoj;

import android.graphics.Point;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ListAdapter;
import android.widget.ListView;
import com.elex.chatservice.R;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.view.actionbar.MyActionBarActivity;

/* JADX INFO: loaded from: classes3.dex */
public class EmojSubscribActivity extends MyActionBarActivity {
    private static int lastScrollX = -1;
    private static int lastScrollY = -1;
    public EmojSubscribAdapter adapter = null;
    private ListView emoj_listView;

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, androidx.activity.ComponentActivity, androidx.core.app.ComponentActivity, android.app.Activity
    protected void onCreate(Bundle bundle) {
        ChatServiceController.toggleFullScreen(true, true, this);
        super.onCreate(bundle);
        ((LayoutInflater) getSystemService("layout_inflater")).inflate(R.layout.emoj_subscrib_list_activity, (ViewGroup) this.fragment_holder, true);
        this.titleLabel.setText(LanguageManager.getLangByKey(LanguageKeys.TITLE_EXEPRESSION));
        showRightBtn(null);
        ListView listView = (ListView) findViewById(R.id.emoj_listView);
        this.emoj_listView = listView;
        listView.setDivider(null);
        EmojSubscribAdapter emojSubscribAdapter = new EmojSubscribAdapter(this);
        this.adapter = emojSubscribAdapter;
        this.emoj_listView.setAdapter((ListAdapter) emojSubscribAdapter);
        ImageUtil.setYRepeatingBG(this, this.fragmentLayout, R.drawable.mail_list_bg);
        restorePosition();
    }

    public void notifyDataSetChanged() {
        EmojSubscribAdapter emojSubscribAdapter = this.adapter;
        if (emojSubscribAdapter != null) {
            emojSubscribAdapter.notifyDataSetChanged();
        }
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    public void onResume() {
        super.onResume();
        EmojSubscribAdapter emojSubscribAdapter = this.adapter;
        if (emojSubscribAdapter != null) {
            emojSubscribAdapter.refreshEmojListData();
        }
    }

    protected void restorePosition() {
        int i = lastScrollX;
        int i2 = lastScrollY;
        if (i != -1) {
            this.emoj_listView.setSelectionFromTop(i, i2);
        }
        lastScrollY = -1;
        lastScrollX = -1;
    }

    public void saveState() {
        if (getCurrentPos() != null) {
            lastScrollX = getCurrentPos().x;
            lastScrollY = getCurrentPos().y;
        }
    }

    protected Point getCurrentPos() {
        ListView listView = this.emoj_listView;
        if (listView == null) {
            return null;
        }
        int firstVisiblePosition = listView.getFirstVisiblePosition();
        View childAt = this.emoj_listView.getChildAt(0);
        return new Point(firstVisiblePosition, childAt != null ? childAt.getTop() - this.emoj_listView.getPaddingTop() : 0);
    }

    @Override // com.elex.chatservice.view.actionbar.MyActionBarActivity, androidx.fragment.app.FragmentActivity, android.app.Activity
    protected void onDestroy() {
        super.onDestroy();
    }
}
