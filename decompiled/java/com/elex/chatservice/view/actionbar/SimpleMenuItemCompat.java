package com.elex.chatservice.view.actionbar;

import android.view.MenuItem;
import android.view.View;
import androidx.core.view.MenuItemCompat;

/* JADX INFO: loaded from: classes3.dex */
public class SimpleMenuItemCompat {
    private static boolean isAboveICS = true;

    public interface MenuItemActions {
        boolean menuItemCollapsed();

        boolean menuItemExpanded();
    }

    public interface MenuItemChangedListener {
        void visibilityChanged(boolean z);
    }

    public interface QueryTextActions {
        boolean queryTextChanged(String str);

        boolean queryTextSubmitted(String str);
    }

    public static View getActionView(MenuItem menuItem) {
        if (menuItem instanceof SimpleMenuItem) {
            return ((SimpleMenuItem) menuItem).getActionView();
        }
        return MenuItemCompat.getActionView(menuItem);
    }
}
