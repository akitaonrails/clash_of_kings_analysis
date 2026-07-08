package net.aihelp.ui.widget;

import android.content.Context;
import android.graphics.Rect;
import android.util.AttributeSet;
import android.view.View;
import androidx.recyclerview.widget.RecyclerView;
import net.aihelp.utils.SoftInputUtil;

/* JADX INFO: loaded from: classes6.dex */
public class AIHelpChatRecyclerView extends RecyclerView {
    public AIHelpChatRecyclerView(Context context) {
        super(context);
    }

    public AIHelpChatRecyclerView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
    }

    public AIHelpChatRecyclerView(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
    }

    @Override // androidx.recyclerview.widget.RecyclerView, android.view.ViewGroup, android.view.View
    protected void onAttachedToWindow() {
        super.onAttachedToWindow();
        addOnScrollListener(new RecyclerView.OnScrollListener() { // from class: net.aihelp.ui.widget.AIHelpChatRecyclerView.1
            @Override // androidx.recyclerview.widget.RecyclerView.OnScrollListener
            public void onScrolled(RecyclerView recyclerView, int i, int i2) {
                super.onScrolled(recyclerView, i, i2);
                if (i2 >= 0 || !AIHelpChatRecyclerView.this.isKeyboardShown()) {
                    return;
                }
                SoftInputUtil.hideSoftInput(AIHelpChatRecyclerView.this.getContext(), AIHelpChatRecyclerView.this);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public boolean isKeyboardShown() {
        View rootView = getRootView();
        Rect rect = new Rect();
        rootView.getWindowVisibleDisplayFrame(rect);
        return ((float) (rootView.getBottom() - rect.bottom)) > rootView.getResources().getDisplayMetrics().density * 100.0f;
    }
}
