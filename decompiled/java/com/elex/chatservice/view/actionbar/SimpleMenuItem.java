package com.elex.chatservice.view.actionbar;

import android.content.Intent;
import android.graphics.drawable.Drawable;
import android.view.ActionProvider;
import android.view.ContextMenu;
import android.view.MenuItem;
import android.view.SubMenu;
import android.view.View;
import androidx.core.view.MenuItemCompat;
import com.elex.chatservice.view.actionbar.SimpleMenuItemCompat;

/* JADX INFO: loaded from: classes3.dex */
public class SimpleMenuItem implements MenuItem {
    private boolean mActionViewExpanded;
    private Drawable mIconDrawable;
    private int mIconResId;
    private final int mItemId;
    private SimpleMenu mMenu;
    private final int mOrder;
    private CharSequence mTitle;
    private CharSequence mTitleCondensed;
    private boolean mVisible;
    private View mActionView = null;
    private MenuItemCompat.OnActionExpandListener mOnActionExpandListener = null;
    private SimpleMenuItemCompat.MenuItemChangedListener mMenuItemChangedListener = null;

    @Override // android.view.MenuItem
    public ActionProvider getActionProvider() {
        return null;
    }

    @Override // android.view.MenuItem
    public char getAlphabeticShortcut() {
        return (char) 0;
    }

    @Override // android.view.MenuItem
    public int getGroupId() {
        return 0;
    }

    @Override // android.view.MenuItem
    public Intent getIntent() {
        return null;
    }

    @Override // android.view.MenuItem
    public ContextMenu.ContextMenuInfo getMenuInfo() {
        return null;
    }

    @Override // android.view.MenuItem
    public char getNumericShortcut() {
        return (char) 0;
    }

    @Override // android.view.MenuItem
    public SubMenu getSubMenu() {
        return null;
    }

    @Override // android.view.MenuItem
    public boolean hasSubMenu() {
        return false;
    }

    @Override // android.view.MenuItem
    public boolean isCheckable() {
        return false;
    }

    @Override // android.view.MenuItem
    public boolean isChecked() {
        return false;
    }

    @Override // android.view.MenuItem
    public boolean isEnabled() {
        return false;
    }

    @Override // android.view.MenuItem
    public MenuItem setActionProvider(ActionProvider actionProvider) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setActionView(int i) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setAlphabeticShortcut(char c) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setCheckable(boolean z) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setChecked(boolean z) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setEnabled(boolean z) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setIntent(Intent intent) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setNumericShortcut(char c) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setOnActionExpandListener(MenuItem.OnActionExpandListener onActionExpandListener) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setOnMenuItemClickListener(MenuItem.OnMenuItemClickListener onMenuItemClickListener) {
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setShortcut(char c, char c2) {
        return this;
    }

    @Override // android.view.MenuItem
    public void setShowAsAction(int i) {
    }

    @Override // android.view.MenuItem
    public MenuItem setShowAsActionFlags(int i) {
        return this;
    }

    public SimpleMenuItem(SimpleMenu simpleMenu, int i, int i2, CharSequence charSequence) {
        this.mMenu = simpleMenu;
        this.mItemId = i;
        this.mOrder = i2;
        this.mTitle = charSequence;
    }

    @Override // android.view.MenuItem
    public int getItemId() {
        return this.mItemId;
    }

    @Override // android.view.MenuItem
    public int getOrder() {
        return this.mOrder;
    }

    @Override // android.view.MenuItem
    public MenuItem setTitle(CharSequence charSequence) {
        this.mTitle = charSequence;
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setTitle(int i) {
        this.mTitle = this.mMenu.getResources().getString(i);
        return this;
    }

    @Override // android.view.MenuItem
    public CharSequence getTitle() {
        return this.mTitle;
    }

    @Override // android.view.MenuItem
    public MenuItem setTitleCondensed(CharSequence charSequence) {
        this.mTitleCondensed = charSequence;
        return this;
    }

    @Override // android.view.MenuItem
    public CharSequence getTitleCondensed() {
        return this.mTitleCondensed;
    }

    @Override // android.view.MenuItem
    public MenuItem setIcon(Drawable drawable) {
        this.mIconResId = 0;
        this.mIconDrawable = drawable;
        return this;
    }

    @Override // android.view.MenuItem
    public MenuItem setIcon(int i) {
        this.mIconDrawable = null;
        this.mIconResId = i;
        return this;
    }

    @Override // android.view.MenuItem
    public Drawable getIcon() {
        Drawable drawable = this.mIconDrawable;
        if (drawable != null) {
            return drawable;
        }
        if (this.mIconResId != 0) {
            return this.mMenu.getResources().getDrawable(this.mIconResId);
        }
        return null;
    }

    @Override // android.view.MenuItem
    public MenuItem setVisible(boolean z) {
        this.mVisible = z;
        SimpleMenuItemCompat.MenuItemChangedListener menuItemChangedListener = this.mMenuItemChangedListener;
        if (menuItemChangedListener != null) {
            menuItemChangedListener.visibilityChanged(z);
        }
        return this;
    }

    @Override // android.view.MenuItem
    public boolean isVisible() {
        return this.mVisible;
    }

    @Override // android.view.MenuItem
    public MenuItem setActionView(View view) {
        this.mActionView = view;
        return this;
    }

    @Override // android.view.MenuItem
    public View getActionView() {
        return this.mActionView;
    }

    @Override // android.view.MenuItem
    public boolean expandActionView() {
        this.mActionViewExpanded = true;
        return true;
    }

    @Override // android.view.MenuItem
    public boolean collapseActionView() {
        this.mActionViewExpanded = false;
        return true;
    }

    @Override // android.view.MenuItem
    public boolean isActionViewExpanded() {
        return this.mActionViewExpanded;
    }

    public MenuItem setOnActionExpandListener(MenuItemCompat.OnActionExpandListener onActionExpandListener) {
        this.mOnActionExpandListener = onActionExpandListener;
        return this;
    }

    public MenuItem setOnMenuItemChangedListener(SimpleMenuItemCompat.MenuItemChangedListener menuItemChangedListener) {
        this.mMenuItemChangedListener = menuItemChangedListener;
        return this;
    }
}
