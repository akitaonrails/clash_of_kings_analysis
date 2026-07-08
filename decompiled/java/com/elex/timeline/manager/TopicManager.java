package com.elex.timeline.manager;

import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.model.ThemeTopic;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.TopicCollect;
import com.elex.timeline.model.TopicTheme;
import com.elex.timeline.utils.TopicUtils;
import com.elex.timeline.view.IDataChange;
import com.google.firebase.database.DataSnapshot;
import com.google.firebase.database.DatabaseError;
import com.google.firebase.database.DatabaseReference;
import com.google.firebase.database.Query;
import com.google.firebase.database.ValueEventListener;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class TopicManager {
    private static String TAG = "TopicManager";

    public static int compareLong(long j, long j2) {
        if (j < j2) {
            return -1;
        }
        return j == j2 ? 0 : 1;
    }

    public static void queryTopic(final Context context, String str, final IDataChange<TimelineItem> iDataChange) {
        if (TextUtils.isEmpty(str)) {
            iDataChange.OnFailed();
        } else {
            FirebaseManager.getInstance(context.getApplicationContext()).getTimelineById(str, new IDataChange<TimelineItem>() { // from class: com.elex.timeline.manager.TopicManager.1
                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(final TimelineItem timelineItem) {
                    if (timelineItem == null) {
                        iDataChange.OnFailed();
                    } else if (TextUtils.isEmpty(timelineItem.getThemeId())) {
                        iDataChange.OnSuccess(timelineItem);
                    } else {
                        FirebaseManager.getInstance(context.getApplicationContext()).queryTopicTheme(timelineItem.getThemeId(), new IDataChange<TopicTheme>() { // from class: com.elex.timeline.manager.TopicManager.1.1
                            @Override // com.elex.timeline.view.IDataChange
                            public void OnSuccess(TopicTheme topicTheme) {
                                if (topicTheme != null) {
                                    timelineItem.setTheme(topicTheme);
                                }
                                iDataChange.OnSuccess(timelineItem);
                            }

                            @Override // com.elex.timeline.view.IDataChange
                            public void OnFailed() {
                                iDataChange.OnSuccess(timelineItem);
                            }
                        });
                    }
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                    iDataChange.OnFailed();
                }
            });
        }
    }

    public static void queryUserTopic(final Context context, final String str, final IDataChange<List<TimelineItem>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        if (TextUtils.isEmpty(str)) {
            iDataChange.OnFailed();
        } else {
            FirebaseManager.getInstance(context.getApplicationContext()).queryTopicThemes(new IDataChange<List<TopicTheme>>() { // from class: com.elex.timeline.manager.TopicManager.2
                @Override // com.elex.timeline.view.IDataChange
                public void OnSuccess(List<TopicTheme> list) {
                    TopicManager.queryUserTopic(context, TopicManager.getThemeMap(list), str, iDataChange);
                }

                @Override // com.elex.timeline.view.IDataChange
                public void OnFailed() {
                    TopicManager.queryUserTopic(context, TopicManager.getThemeMap(null), str, iDataChange);
                }
            });
        }
    }

    public static void queryThemeTopic(final Context context, String str, final IDataChange<List<TimelineItem>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        if (TextUtils.isEmpty(str)) {
            iDataChange.OnFailed();
        } else {
            FirebaseDatabaseMgr.getInstance(context).getCommon().child(FirebaseManager.FreeData).child("themeTopic").child(str).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.TopicManager.3
                @Override // com.google.firebase.database.ValueEventListener
                public void onCancelled(DatabaseError databaseError) {
                }

                @Override // com.google.firebase.database.ValueEventListener
                public void onDataChange(DataSnapshot dataSnapshot) {
                    final List<ThemeTopic> listWrap = ThemeTopic.wrap(dataSnapshot);
                    Collections.sort(listWrap, new Comparator<ThemeTopic>() { // from class: com.elex.timeline.manager.TopicManager.3.1
                        @Override // java.util.Comparator
                        public int compare(ThemeTopic themeTopic, ThemeTopic themeTopic2) {
                            return TopicManager.compareLong(themeTopic2.getCreateTime(), themeTopic.getCreateTime());
                        }
                    });
                    final HashMap map = new HashMap(listWrap.size());
                    for (final ThemeTopic themeTopic : listWrap) {
                        TopicManager.queryTopic(context, themeTopic.getTopicId(), new IDataChange<TimelineItem>() { // from class: com.elex.timeline.manager.TopicManager.3.2
                            @Override // com.elex.timeline.view.IDataChange
                            public void OnFailed() {
                            }

                            @Override // com.elex.timeline.view.IDataChange
                            public void OnSuccess(TimelineItem timelineItem) {
                                if (timelineItem != null) {
                                    map.put(themeTopic.getTopicId(), timelineItem);
                                }
                                iDataChange.OnSuccess(TopicManager.mergeList(map, listWrap));
                            }
                        });
                    }
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static List<TimelineItem> mergeList(HashMap<String, TimelineItem> map, List<ThemeTopic> list) {
        ArrayList arrayList = new ArrayList(list.size());
        for (ThemeTopic themeTopic : list) {
            if (map.containsKey(themeTopic.getTopicId())) {
                arrayList.add(map.get(themeTopic.getTopicId()));
            }
        }
        return arrayList;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void queryUserTopic(Context context, final HashMap<String, TopicTheme> map, String str, final IDataChange<List<TimelineItem>> iDataChange) {
        FirebaseDatabaseMgr.getInstance(context).getCommon().child(FirebaseManager.CoreData).child("topic").orderByChild("createUid").equalTo(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.TopicManager.4
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                List<TimelineItem> listWrap = TopicUtils.wrap(dataSnapshot);
                for (TimelineItem timelineItem : listWrap) {
                    if (timelineItem != null && !TextUtils.isEmpty(timelineItem.getThemeId())) {
                        timelineItem.setTheme((TopicTheme) map.get(timelineItem.getThemeId()));
                    }
                }
                iDataChange.OnSuccess(listWrap);
            }
        });
    }

    public static void queryTopic(Context context, String str, int i, IDataChange<List<TimelineItem>> iDataChange) {
        queryTopic(context, str, i, -1L, iDataChange);
    }

    public static void queryTopic(final Context context, final String str, final int i, final long j, final IDataChange<List<TimelineItem>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        FirebaseManager.getInstance(context.getApplicationContext()).queryTopicThemes(new IDataChange<List<TopicTheme>>() { // from class: com.elex.timeline.manager.TopicManager.5
            @Override // com.elex.timeline.view.IDataChange
            public void OnSuccess(List<TopicTheme> list) {
                TopicManager.queryTopic(context, TopicManager.getThemeMap(list), str, i, j, iDataChange);
            }

            @Override // com.elex.timeline.view.IDataChange
            public void OnFailed() {
                TopicManager.queryTopic(context, TopicManager.getThemeMap(null), str, i, j, iDataChange);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static HashMap<String, TopicTheme> getThemeMap(List<TopicTheme> list) {
        HashMap<String, TopicTheme> map = new HashMap<>();
        if (list != null) {
            for (TopicTheme topicTheme : list) {
                if (topicTheme != null && !TextUtils.isEmpty(topicTheme.getId())) {
                    map.put(topicTheme.getId(), topicTheme);
                }
            }
        }
        return map;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void queryTopic(Context context, final HashMap<String, TopicTheme> map, String str, int i, long j, final IDataChange<List<TimelineItem>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        Query topicFirebase = getTopicFirebase(context);
        if (!TextUtils.isEmpty(str)) {
            topicFirebase = topicFirebase.orderByChild(str);
        }
        if (j > 0) {
            topicFirebase = topicFirebase.endAt(j);
        }
        if (i > 0) {
            topicFirebase = topicFirebase.limitToLast(i);
        }
        topicFirebase.addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.TopicManager.6
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                List<TimelineItem> listWrap = TopicUtils.wrap(dataSnapshot);
                for (TimelineItem timelineItem : listWrap) {
                    if (timelineItem != null && !TextUtils.isEmpty(timelineItem.getThemeId())) {
                        timelineItem.setTheme((TopicTheme) map.get(timelineItem.getThemeId()));
                    }
                }
                iDataChange.OnSuccess(listWrap);
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                iDataChange.OnFailed();
            }
        });
    }

    public static void queryFavoTopic(final Context context, final IDataChange<List<TimelineItem>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        String uid = UserManager.getInstance().user.getUid();
        if (TextUtils.isEmpty(uid)) {
            iDataChange.OnFailed();
        } else {
            FirebaseDatabaseMgr.getInstance(context).getCommonFree().child("userCollectTopic").child(uid).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.TopicManager.7
                @Override // com.google.firebase.database.ValueEventListener
                public void onDataChange(DataSnapshot dataSnapshot) {
                    List<TopicCollect> listWrapTopicCollects = TopicUtils.wrapTopicCollects(dataSnapshot);
                    final HashMap<String, TopicCollect> mapWrapCollectMap = TopicUtils.wrapCollectMap(listWrapTopicCollects);
                    final ArrayList arrayList = new ArrayList(listWrapTopicCollects.size());
                    Iterator<TopicCollect> it = listWrapTopicCollects.iterator();
                    while (it.hasNext()) {
                        TopicManager.queryTopic(context, it.next().getTopicId(), new IDataChange<TimelineItem>() { // from class: com.elex.timeline.manager.TopicManager.7.1
                            @Override // com.elex.timeline.view.IDataChange
                            public void OnFailed() {
                            }

                            @Override // com.elex.timeline.view.IDataChange
                            public void OnSuccess(TimelineItem timelineItem) {
                                if (timelineItem != null) {
                                    arrayList.add(timelineItem);
                                    TopicUtils.sortTopicCollects(arrayList, mapWrapCollectMap);
                                    iDataChange.OnSuccess(arrayList);
                                }
                            }
                        });
                    }
                }

                @Override // com.google.firebase.database.ValueEventListener
                public void onCancelled(DatabaseError databaseError) {
                    iDataChange.OnFailed();
                }
            });
        }
    }

    public static void queryTopicByUser(Context context, String str, final IDataChange<Boolean> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        final String uid = UserManager.getInstance().user.getUid();
        if (TextUtils.isEmpty(uid)) {
            iDataChange.OnFailed();
        } else {
            FirebaseDatabaseMgr.getInstance(context).getCommonFree().child("topicBeCollected").child(str).child(uid).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.TopicManager.8
                @Override // com.google.firebase.database.ValueEventListener
                public void onDataChange(DataSnapshot dataSnapshot) {
                    boolean z = dataSnapshot != null && dataSnapshot.exists() && uid.equals(dataSnapshot.getKey());
                    LogUtil.printVariablesWithFuctionName(3, TopicManager.TAG, "queryTopicByUser result:", Boolean.valueOf(z));
                    iDataChange.OnSuccess(Boolean.valueOf(z));
                }

                @Override // com.google.firebase.database.ValueEventListener
                public void onCancelled(DatabaseError databaseError) {
                    iDataChange.OnFailed();
                }
            });
        }
    }

    private static DatabaseReference getTopicFirebase(Context context) {
        return FirebaseDatabaseMgr.getInstance(context).getCommon().child(FirebaseManager.CoreData).child("topic");
    }
}
