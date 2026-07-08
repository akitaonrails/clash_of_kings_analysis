package com.elex.timeline.utils;

import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.model.TopicTheme;
import com.google.firebase.database.DataSnapshot;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class TopicThemeUtils {
    private static final String TAG = "TopicThemeUtils";

    public static List<TopicTheme> wrap(DataSnapshot dataSnapshot) {
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists()) {
                    LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf((int) dataSnapshot.getChildrenCount()));
                    ArrayList arrayList = new ArrayList();
                    Iterator<DataSnapshot> it = dataSnapshot.getChildren().iterator();
                    while (it.hasNext()) {
                        TopicTheme topicThemeWrap = TopicTheme.wrap(it.next());
                        if (topicThemeWrap != null) {
                            arrayList.add(topicThemeWrap);
                        }
                    }
                    Collections.sort(arrayList, new TopicThemeComparator());
                    return arrayList;
                }
            } catch (Exception e) {
                LogUtil.printVariablesWithFuctionName(6, TAG, e);
                return new ArrayList();
            }
        }
        throw new IllegalArgumentException("DataSnapshot is null or not exist!!!");
    }

    public static List<TopicTheme> wrapValidThemes(List<TopicTheme> list) {
        if (list == null) {
            return new ArrayList();
        }
        ArrayList arrayList = new ArrayList(list.size());
        for (TopicTheme topicTheme : list) {
            if (topicTheme.isValid()) {
                arrayList.add(topicTheme);
            }
        }
        return arrayList;
    }

    private static class TopicThemeComparator implements Comparator<TopicTheme> {
        private TopicThemeComparator() {
        }

        @Override // java.util.Comparator
        public int compare(TopicTheme topicTheme, TopicTheme topicTheme2) {
            if (topicTheme == null) {
                return topicTheme2 == null ? 0 : 1;
            }
            if (topicTheme2 == null) {
                return -1;
            }
            return topicTheme.getShowOrder() - topicTheme2.getShowOrder();
        }
    }
}
