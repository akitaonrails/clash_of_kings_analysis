package com.elex.chatservice.util;

import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.ChannelListItem;
import com.elex.chatservice.model.mail.MailData;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class SortUtil {
    private static SortUtil instance;

    public static SortUtil getInstance() {
        if (instance == null) {
            instance = new SortUtil();
        }
        return instance;
    }

    public <T> void refreshListOrder(List<T> list, Class<T> cls) {
        int i = ChatServiceController.sortType;
        if (i == 0 || i == 1) {
            sortByTime(list, cls);
        } else {
            sortByTime(list, cls);
        }
    }

    public <T> void sortByTime(List<T> list, Class<T> cls) {
        ArrayList arrayList = new ArrayList();
        for (T t : list) {
            if (t instanceof ChannelListItem) {
                arrayList.add((ChannelListItem) t);
            }
        }
        Collections.sort(arrayList, new SortByTime());
        list.clear();
        addAll(list, cls, arrayList);
    }

    public <T> void sortByRecycleTime(List<T> list, Class<T> cls) {
        ArrayList arrayList = new ArrayList();
        for (T t : list) {
            if (t instanceof ChannelListItem) {
                arrayList.add((ChannelListItem) t);
            }
        }
        Collections.sort(arrayList, new SortByRecycleTime());
        list.clear();
        addAll(list, cls, arrayList);
    }

    private <T> void sortStudioMail(ArrayList<T> arrayList, Class<T> cls) {
        ArrayList arrayList2 = new ArrayList();
        ArrayList arrayList3 = new ArrayList();
        for (T t : arrayList) {
            if (t != null && (t instanceof MailData)) {
                MailData mailData = (MailData) t;
                if (mailData.getType() == 16 && mailData.hasReward()) {
                    arrayList2.add((ChannelListItem) t);
                } else {
                    arrayList3.add((ChannelListItem) t);
                }
            }
        }
        Collections.sort(arrayList2, new SortByTime());
        Collections.sort(arrayList3, new SortByTime());
        arrayList.clear();
        addAll(arrayList, cls, arrayList2);
        addAll(arrayList, cls, arrayList3);
    }

    public <T> void sortByPriority(ArrayList<T> arrayList, Class<T> cls) {
        ArrayList arrayList2 = new ArrayList();
        ArrayList arrayList3 = new ArrayList();
        ArrayList arrayList4 = new ArrayList();
        ArrayList arrayList5 = new ArrayList();
        for (T t : arrayList) {
            if (t instanceof ChannelListItem) {
                ChannelListItem channelListItem = (ChannelListItem) t;
                if (channelListItem.isUnread()) {
                    if (channelListItem.hasReward()) {
                        arrayList2.add(channelListItem);
                    } else {
                        arrayList3.add(channelListItem);
                    }
                } else if (channelListItem.hasReward()) {
                    arrayList4.add(channelListItem);
                } else {
                    arrayList5.add(channelListItem);
                }
            }
        }
        Collections.sort(arrayList2, new SortByTime());
        Collections.sort(arrayList3, new SortByTime());
        Collections.sort(arrayList4, new SortByTime());
        Collections.sort(arrayList5, new SortByTime());
        arrayList.clear();
        addAll(arrayList, cls, arrayList2);
        addAll(arrayList, cls, arrayList3);
        addAll(arrayList, cls, arrayList4);
        addAll(arrayList, cls, arrayList5);
    }

    private <T> void addAll(List<T> list, Class<T> cls, List<ChannelListItem> list2) {
        try {
            for (ChannelListItem channelListItem : list2) {
                if (cls.isInstance(channelListItem)) {
                    list.add(channelListItem);
                }
            }
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    public void refreshNewMailListOrder(List<MailData> list) {
        Collections.sort(list, new SortByTime());
    }

    private class SortByTime implements Comparator<ChannelListItem> {
        private SortByTime() {
        }

        @Override // java.util.Comparator
        public int compare(ChannelListItem channelListItem, ChannelListItem channelListItem2) {
            if (channelListItem.getChannelTime() < channelListItem2.getChannelTime()) {
                return 1;
            }
            return channelListItem.getChannelTime() == channelListItem2.getChannelTime() ? 0 : -1;
        }
    }

    private class SortByRecycleTime implements Comparator<ChannelListItem> {
        private SortByRecycleTime() {
        }

        @Override // java.util.Comparator
        public int compare(ChannelListItem channelListItem, ChannelListItem channelListItem2) {
            if (channelListItem.getRecycleTime() < channelListItem2.getRecycleTime()) {
                return 1;
            }
            return channelListItem.getRecycleTime() == channelListItem2.getRecycleTime() ? 0 : -1;
        }
    }
}
