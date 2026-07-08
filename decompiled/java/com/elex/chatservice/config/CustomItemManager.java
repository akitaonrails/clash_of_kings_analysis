package com.elex.chatservice.config;

import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes.dex */
public class CustomItemManager {
    public static final String KEY_ALLIANCE_SYS = "systemMessageAlliance";
    public static final String KEY_BLOCK = "blockList";
    public static final String KEY_CHANNEL_LIST = "channelList";
    public static final String KEY_COUNTRY_SYS = "systemMessageCountry";
    public static final String KEY_FRIEND = "addressBook";
    public static final String KEY_GLOBAL_CHAT = "randomChatGlobal";
    public static final String KEY_LOCAL_CHAT = "randomChatLocal";
    public static final String KEY_MOD = "modMessage";
    public static final String KEY_STRANGER = "strangerMessage";
    public static final String KEY_TIMELINE = "forum";
    private static final String TAG = "CustomItemManager";
    private final List<List<String>> customSort;
    private final List<List<String>> defaultCustomSort;
    private boolean isGlobalEnable;
    private boolean isLocalEnable;

    private static class Instance {
        public static final CustomItemManager instance = new CustomItemManager();

        private Instance() {
        }
    }

    public static CustomItemManager getInstance() {
        return Instance.instance;
    }

    private CustomItemManager() {
        this.customSort = new ArrayList();
        this.defaultCustomSort = new ArrayList();
        initDefaultSort();
    }

    private void initDefaultSort() {
        ArrayList arrayList = new ArrayList();
        arrayList.add(KEY_FRIEND);
        arrayList.add(KEY_BLOCK);
        this.defaultCustomSort.add(arrayList);
        ArrayList arrayList2 = new ArrayList();
        arrayList2.add(KEY_MOD);
        this.defaultCustomSort.add(arrayList2);
        ArrayList arrayList3 = new ArrayList();
        arrayList3.add(KEY_TIMELINE);
        this.defaultCustomSort.add(arrayList3);
        ArrayList arrayList4 = new ArrayList();
        arrayList4.add(KEY_STRANGER);
        arrayList4.add(KEY_COUNTRY_SYS);
        arrayList4.add(KEY_ALLIANCE_SYS);
        arrayList4.add(KEY_GLOBAL_CHAT);
        arrayList4.add(KEY_LOCAL_CHAT);
        arrayList4.add(KEY_CHANNEL_LIST);
        this.defaultCustomSort.add(arrayList4);
        initRandomChatSwitch(this.defaultCustomSort);
    }

    public void setCustomSort(List<List<String>> list) {
        this.customSort.clear();
        this.customSort.addAll(list);
        initRandomChatSwitch(list);
    }

    public List<List<String>> getCustomSort() {
        List<List<String>> list = this.customSort;
        if (list == null || list.isEmpty()) {
            return this.defaultCustomSort;
        }
        return this.customSort;
    }

    private void initRandomChatSwitch(List<List<String>> list) {
        boolean z;
        try {
            Iterator<List<String>> it = list.iterator();
            while (true) {
                z = true;
                if (!it.hasNext()) {
                    break;
                }
                List<String> next = it.next();
                if (next != null && !next.isEmpty()) {
                    for (String str : next) {
                        if (KEY_GLOBAL_CHAT.equals(str)) {
                            this.isGlobalEnable = true;
                        } else if (KEY_LOCAL_CHAT.equals(str)) {
                            this.isLocalEnable = true;
                        }
                    }
                }
            }
            if (!this.isGlobalEnable && !this.isLocalEnable) {
                z = false;
            }
            ChatServiceController.randomChatEnable = z;
        } catch (Exception e) {
            SDKLog.e(TAG, "initRandomChatSwitch", e);
        }
    }

    public boolean isGlobalEnable() {
        return this.isGlobalEnable;
    }

    public boolean isLocalEnable() {
        return this.isLocalEnable;
    }
}
