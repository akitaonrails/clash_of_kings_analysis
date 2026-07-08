package com.elex.timeline.utils;

import android.text.TextUtils;
import android.util.Log;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.model.SpecialText;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.TopicCollect;
import com.google.firebase.database.DataSnapshot;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class TopicUtils {
    private static final String TAG = "TopicUtils";

    public static int compareLong(long j, long j2) {
        if (j < j2) {
            return -1;
        }
        return j == j2 ? 0 : 1;
    }

    public static List<TopicCollect> wrapTopicCollects(DataSnapshot dataSnapshot) {
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists()) {
                    LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf((int) dataSnapshot.getChildrenCount()));
                    ArrayList arrayList = new ArrayList();
                    Iterator<DataSnapshot> it = dataSnapshot.getChildren().iterator();
                    while (it.hasNext()) {
                        arrayList.add(TopicCollect.wrap(it.next()));
                    }
                    return arrayList;
                }
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
                return new ArrayList();
            }
        }
        throw new IllegalArgumentException("DataSnapshot is null or not exist!!!");
    }

    public static List<TimelineItem> wrap(DataSnapshot dataSnapshot) {
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists()) {
                    LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf((int) dataSnapshot.getChildrenCount()));
                    ArrayList arrayList = new ArrayList();
                    Iterator<DataSnapshot> it = dataSnapshot.getChildren().iterator();
                    while (it.hasNext()) {
                        TimelineItem timelineItemWrap = TimelineItem.wrap(it.next());
                        if (timelineItemWrap != null) {
                            arrayList.add(timelineItemWrap);
                        }
                    }
                    return arrayList;
                }
            } catch (Exception e) {
                Log.e(TAG, "wrap error:", e);
                return new ArrayList();
            }
        }
        throw new IllegalArgumentException("DataSnapshot is null or not exist!!!");
    }

    public static boolean canClick(SpecialText specialText) {
        if (specialText == null || TextUtils.isEmpty(specialText.getCanClickVersion())) {
            return false;
        }
        try {
            return specialText.getCanClickVersion().compareTo(ChatServiceController.getApplicationVersionName()) <= 0;
        } catch (Exception unused) {
            return false;
        }
    }

    public static HashMap<String, TopicCollect> wrapCollectMap(List<TopicCollect> list) {
        HashMap<String, TopicCollect> map = new HashMap<>();
        if (list != null) {
            for (TopicCollect topicCollect : list) {
                if (topicCollect != null && !TextUtils.isEmpty(topicCollect.getTopicId())) {
                    map.put(topicCollect.getTopicId(), topicCollect);
                }
            }
        }
        return map;
    }

    public static void sortTopicCollects(List<TimelineItem> list, final HashMap<String, TopicCollect> map) {
        Collections.sort(list, new Comparator<TimelineItem>() { // from class: com.elex.timeline.utils.TopicUtils.1
            @Override // java.util.Comparator
            public int compare(TimelineItem timelineItem, TimelineItem timelineItem2) {
                return TopicUtils.compare(map, timelineItem, timelineItem2);
            }
        });
    }

    public static int compare(HashMap<String, TopicCollect> map, TimelineItem timelineItem, TimelineItem timelineItem2) {
        if (map == null || map.isEmpty()) {
            return compareLong(timelineItem2.getCreateTime(), timelineItem.getCreateTime());
        }
        return compareLong(map.containsKey(timelineItem2.getId()) ? map.get(timelineItem2.getId()).getTime() : -1L, map.containsKey(timelineItem.getId()) ? map.get(timelineItem.getId()).getTime() : -1L);
    }
}
