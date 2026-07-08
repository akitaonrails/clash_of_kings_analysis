package com.elex.ecg.chatui.widget;

import android.app.Activity;
import android.app.Dialog;
import android.content.Context;
import android.content.DialogInterface;
import android.util.AttributeSet;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TableLayout;
import com.elex.chatservice.model.LanguageKeys;
import com.elex.chatservice.model.LanguageManager;
import com.elex.ecg.chatui.manager.MessageManager;
import com.elex.ecg.chatui.skin.R;
import com.google.android.material.tabs.TabLayout;
import java.util.ArrayList;
import skin.support.content.res.SkinCompatResources;
import skin.support.design.widget.SkinMaterialTabLayout;

/* JADX INFO: loaded from: classes3.dex */
public class ChatTabLayout extends SkinMaterialTabLayout {
    private static final String TAG = "ChatTabLayout";
    private boolean isPve;
    private final ArrayList<ChatTabItem> mItemList;

    public ChatTabLayout(Context context) {
        super(context);
        this.mItemList = new ArrayList<>();
        this.isPve = false;
    }

    public ChatTabLayout(Context context, AttributeSet attributeSet) {
        super(context, attributeSet);
        this.mItemList = new ArrayList<>();
        this.isPve = false;
    }

    public ChatTabLayout(Context context, AttributeSet attributeSet, int i) {
        super(context, attributeSet, i);
        this.mItemList = new ArrayList<>();
        this.isPve = false;
    }

    @Override // android.view.View
    protected void onFinishInflate() {
        super.onFinishInflate();
        addOnTabSelectedListener(new TabLayout.OnTabSelectedListener() { // from class: com.elex.ecg.chatui.widget.ChatTabLayout.1
            @Override // com.google.android.material.tabs.TabLayout.BaseOnTabSelectedListener
            public void onTabReselected(TabLayout.Tab tab) {
            }

            @Override // com.google.android.material.tabs.TabLayout.BaseOnTabSelectedListener
            public void onTabSelected(TabLayout.Tab tab) {
                if (ChatTabLayout.this.isPve) {
                    return;
                }
                ChatTabLayout.this.setTabSelect(tab, true);
            }

            @Override // com.google.android.material.tabs.TabLayout.BaseOnTabSelectedListener
            public void onTabUnselected(TabLayout.Tab tab) {
                if (ChatTabLayout.this.isPve) {
                    return;
                }
                ChatTabLayout.this.setTabSelect(tab, false);
            }
        });
    }

    public void setTitle(String[] strArr) {
        TabLayout.Tab tabAt;
        if (strArr == null || strArr.length == 0) {
            if (this.mItemList.size() != 0) {
                removeAllTabs();
                return;
            }
            return;
        }
        if (this.mItemList.size() != strArr.length) {
            removeAllTabs();
            addTabs(strArr.length);
        }
        for (int i = 0; i < strArr.length; i++) {
            String[] strArrSplit = strArr[i].split("__");
            if (strArrSplit.length == 2) {
                int i2 = Integer.parseInt(strArrSplit[0]);
                if (this.isPve && i2 != 1 && (tabAt = getTabAt(i)) != null) {
                    tabAt.view.setOnClickListener(new View.OnClickListener() { // from class: com.elex.ecg.chatui.widget.ChatTabLayout$$ExternalSyntheticLambda1
                        @Override // android.view.View.OnClickListener
                        public final void onClick(View view) {
                            this.f$0.m365lambda$setTitle$1$comelexecgchatuiwidgetChatTabLayout(view);
                        }
                    });
                }
                this.mItemList.get(i).setTitle(strArrSplit[1]);
            } else {
                this.mItemList.get(i).setTitle(strArr[i]);
            }
        }
    }

    /* JADX INFO: renamed from: lambda$setTitle$0$com-elex-ecg-chatui-widget-ChatTabLayout, reason: not valid java name */
    /* synthetic */ void m364lambda$setTitle$0$comelexecgchatuiwidgetChatTabLayout() {
        MessageManager.showChatNotice((Activity) getContext(), LanguageManager.getLangByKey(LanguageKeys.KEY_NOTICE_FORBIDDEN_OPERATE_IN_PVE), new MessageManager.OnMessageDialogClickListener() { // from class: com.elex.ecg.chatui.widget.ChatTabLayout.2
            @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
            public void onCancelClick(Dialog dialog) {
            }

            @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
            public void onDialogDismiss(DialogInterface dialogInterface) {
            }

            @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
            public void onDialogShowed(DialogInterface dialogInterface) {
            }

            @Override // com.elex.ecg.chatui.manager.MessageManager.OnMessageDialogClickListener
            public void onOkClick(Dialog dialog) {
                dialog.cancel();
            }
        });
    }

    /* JADX INFO: renamed from: lambda$setTitle$1$com-elex-ecg-chatui-widget-ChatTabLayout, reason: not valid java name */
    /* synthetic */ void m365lambda$setTitle$1$comelexecgchatuiwidgetChatTabLayout(View view) {
        view.post(new Runnable() { // from class: com.elex.ecg.chatui.widget.ChatTabLayout$$ExternalSyntheticLambda0
            @Override // java.lang.Runnable
            public final void run() {
                this.f$0.m364lambda$setTitle$0$comelexecgchatuiwidgetChatTabLayout();
            }
        });
    }

    public void setIndicate(int i, boolean z) {
        if (i < 0 || i >= this.mItemList.size()) {
            return;
        }
        this.mItemList.get(i).setIndicate(z);
    }

    public void setIndicate(int i, CharSequence charSequence, boolean z) {
        if (i < 0 || i >= this.mItemList.size()) {
            return;
        }
        this.mItemList.get(i).setIndicate(charSequence, z);
    }

    public void setTabSelect(TabLayout.Tab tab, boolean z) {
        int color;
        if (tab == null) {
            return;
        }
        if (tab.getCustomView() != null) {
            if (z) {
                color = SkinCompatResources.getColor(getContext(), R.color.ecgnc_bg_tab_select_color);
            } else {
                color = SkinCompatResources.getColor(getContext(), R.color.ecgnc_bg_tab_color);
            }
            tab.getCustomView().setBackgroundColor(color);
        }
        int position = tab.getPosition();
        if (position < 0 || position >= this.mItemList.size()) {
            return;
        }
        this.mItemList.get(position).setTitleSelected(z);
    }

    private void addTabs(int i) {
        this.mItemList.clear();
        for (int i2 = 0; i2 < i; i2++) {
            this.mItemList.add(createChatTabItem());
        }
    }

    private ChatTabItem createChatTabItem() {
        ChatTabItem chatTabItem = (ChatTabItem) LayoutInflater.from(getContext()).inflate(com.elex.ecg.chatui.lib.R.layout.ecg_chatui_fragment_chat_tab_item, (ViewGroup) null);
        chatTabItem.setLayoutParams(new TableLayout.LayoutParams(-1, -1));
        chatTabItem.setBackgroundColor(SkinCompatResources.getColor(getContext(), R.color.ecgnc_bg_tab_color));
        addTab(newTab().setCustomView(chatTabItem));
        return chatTabItem;
    }

    public void setPVE(boolean z) {
        this.isPve = z;
    }
}
