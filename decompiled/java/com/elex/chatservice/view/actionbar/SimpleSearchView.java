package com.elex.chatservice.view.actionbar;

import android.content.Context;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.AttributeSet;
import android.view.View;
import android.view.inputmethod.InputMethodManager;
import android.widget.EditText;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.SearchView;
import androidx.core.view.MenuItemCompat;
import com.elex.chatservice.util.ResUtil;

/* JADX INFO: loaded from: classes3.dex */
public class SimpleSearchView extends LinearLayout {
    private ImageButton clearButton;
    private InputMethodManager imm;
    private Context mContext;
    private MenuItemCompat.OnActionExpandListener mOnActionExpandListener;
    private SearchView.OnQueryTextListener mQueryTextListener;
    private ImageButton searchButton;
    private EditText searchQuery;

    public SimpleSearchView(Context context) {
        super(context);
        this.mContext = context;
        this.imm = (InputMethodManager) context.getSystemService("input_method");
    }

    public SimpleSearchView(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mContext = context;
        this.imm = (InputMethodManager) context.getSystemService("input_method");
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        this.searchQuery = (EditText) findViewById(ResUtil.getId(this.mContext, "id", "hs__search_query"));
        this.searchButton = (ImageButton) findViewById(ResUtil.getId(this.mContext, "id", "hs__search_button"));
        this.clearButton = (ImageButton) findViewById(ResUtil.getId(this.mContext, "id", "hs__search_query_clear"));
        this.searchButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.actionbar.SimpleSearchView.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SimpleSearchView.this.menuItemExpanded();
            }
        });
        this.searchQuery.addTextChangedListener(new TextWatcher() { // from class: com.elex.chatservice.view.actionbar.SimpleSearchView.2
            @Override // android.text.TextWatcher
            public void afterTextChanged(Editable editable) {
            }

            @Override // android.text.TextWatcher
            public void beforeTextChanged(CharSequence charSequence, int i, int i2, int i3) {
            }

            @Override // android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                if (charSequence.length() > 0) {
                    SimpleSearchView.this.clearButton.setVisibility(0);
                } else {
                    SimpleSearchView.this.clearButton.setVisibility(8);
                }
                SimpleSearchView.this.mQueryTextListener.onQueryTextChange(charSequence.toString());
            }
        });
        this.clearButton.setOnClickListener(new View.OnClickListener() { // from class: com.elex.chatservice.view.actionbar.SimpleSearchView.3
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                SimpleSearchView.this.searchQuery.setText("");
                SimpleSearchView.this.showKeyBoard();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void menuItemExpanded() {
        showKeyBoard();
        this.searchQuery.setVisibility(0);
        this.searchButton.setVisibility(8);
        this.searchQuery.requestFocus();
        this.mOnActionExpandListener.onMenuItemActionExpand(null);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void showKeyBoard() {
        this.searchQuery.requestFocus();
        this.searchQuery.postDelayed(new Runnable() { // from class: com.elex.chatservice.view.actionbar.SimpleSearchView.4
            @Override // java.lang.Runnable
            public void run() {
                SimpleSearchView.this.imm.showSoftInput(SimpleSearchView.this.searchQuery, 0);
            }
        }, 200L);
    }

    private void hideKeyboard() {
        this.searchQuery.clearFocus();
        this.imm.hideSoftInputFromWindow(getWindowToken(), 0);
    }

    public void setQueryTextListener(SearchView.OnQueryTextListener onQueryTextListener) {
        this.mQueryTextListener = onQueryTextListener;
    }

    public void setOnActionExpandListener(MenuItemCompat.OnActionExpandListener onActionExpandListener) {
        this.mOnActionExpandListener = onActionExpandListener;
    }

    public void collapseActionView() {
        hideKeyboard();
        this.searchQuery.setVisibility(8);
        this.clearButton.setVisibility(8);
        this.searchButton.setVisibility(0);
        this.searchQuery.setText("");
        this.mOnActionExpandListener.onMenuItemActionCollapse(null);
    }

    public String getQuery() {
        return this.searchQuery.getText().toString();
    }

    @Override // android.view.ViewGroup, android.view.View
    public void clearFocus() {
        hideKeyboard();
    }
}
