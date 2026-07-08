package com.elex.timeline.utils;

import android.text.TextUtils;
import com.elex.chatservice.ndk.ECGUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.view.IDataChangeList;
import com.google.firebase.database.DataSnapshot;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;

/* JADX INFO: loaded from: classes3.dex */
public class CommentUtils {
    public static final String TAG = "CommentUtils";

    public static boolean commentOptEnable() {
        return ECGUtils.timeLineCommentOptEnable();
    }

    public static void onCommentExpandChange(DataSnapshot dataSnapshot, IDataChangeList<CommentItem> iDataChangeList) {
        if (iDataChangeList == null) {
            return;
        }
        iDataChangeList.OnSuccess(expandComment(dataSnapshot));
    }

    public static void onCommentMergeChange(DataSnapshot dataSnapshot, IDataChangeList<CommentItem> iDataChangeList) {
        if (iDataChangeList == null) {
            return;
        }
        iDataChangeList.OnSuccess(mergeComment(dataSnapshot));
    }

    private static ArrayList<CommentItem> expandComment(DataSnapshot dataSnapshot) {
        LogUtil.printVariablesWithFuctionName(3, TAG, new Object[0]);
        ArrayList<CommentItem> arrayListMergeComment = mergeComment(dataSnapshot);
        if (arrayListMergeComment == null || arrayListMergeComment.isEmpty()) {
            return new ArrayList<>();
        }
        ArrayList<CommentItem> arrayList = new ArrayList<>(((int) dataSnapshot.getChildrenCount()) + 1);
        sortChildrenComment(arrayList, arrayListMergeComment, 1);
        LogUtil.printVariablesWithFuctionName(3, TAG, "expandComment count:", Integer.valueOf(arrayList.size()));
        return arrayList;
    }

    private static void sortChildrenComment(ArrayList<CommentItem> arrayList, ArrayList<CommentItem> arrayList2, int i) {
        if (arrayList == null || arrayList2 == null || arrayList2.isEmpty()) {
            return;
        }
        sort(arrayList2, i);
        for (CommentItem commentItem : arrayList2) {
            if (commentItem != null) {
                arrayList.add(commentItem);
                ArrayList<CommentItem> childList = commentItem.getChildList();
                if (childList != null && !childList.isEmpty()) {
                    sortChildrenComment(arrayList, childList, i);
                }
            }
        }
    }

    private static ArrayList<CommentItem> mergeComment(DataSnapshot dataSnapshot) {
        long jCurrentTimeMillis = System.currentTimeMillis();
        if (dataSnapshot == null || !dataSnapshot.exists()) {
            LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot is null or not exist!!!");
            return new ArrayList<>();
        }
        int childrenCount = (int) dataSnapshot.getChildrenCount();
        LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf(childrenCount));
        HashMap map = new HashMap(childrenCount);
        for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
            if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                String key = dataSnapshot2.getKey();
                CommentItem commentItem = (CommentItem) dataSnapshot2.getValue(CommentItem.class);
                commentItem.setId(key);
                map.put(key, commentItem);
            }
        }
        LogUtil.printVariablesWithFuctionName(3, TAG, "commentMap count:", Integer.valueOf(map.size()));
        mergeReplyComment(map);
        mergeParentComment(map);
        LogUtil.printVariablesWithFuctionName(3, TAG, "commentMap merge reply count:", Integer.valueOf(map.size()));
        ArrayList<CommentItem> arrayList = new ArrayList<>(map.size());
        arrayList.addAll(map.values());
        LogUtil.printVariablesWithFuctionName(3, TAG, "merge comment duration:", Long.valueOf(System.currentTimeMillis() - jCurrentTimeMillis));
        return arrayList;
    }

    private static void mergeReplyComment(Map<String, CommentItem> map) {
        if (map == null || map.isEmpty()) {
            return;
        }
        Iterator<Map.Entry<String, CommentItem>> it = map.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, CommentItem> next = it.next();
            if (next != null && next.getValue() != null) {
                CommentItem value = next.getValue();
                if (!TextUtils.isEmpty(value.getReplyToCommentId())) {
                    CommentItem commentItem = map.get(value.getReplyToCommentId());
                    if (commentItem == null) {
                        LogUtil.printVariablesWithFuctionName(3, TAG, "Reply comment not find!!!");
                    } else {
                        ArrayList<CommentItem> childList = commentItem.getChildList();
                        if (childList == null) {
                            childList = new ArrayList<>();
                        }
                        value.setReplyToUserId(commentItem.getCreateUid());
                        childList.add(value);
                        commentItem.setChildList(childList);
                        it.remove();
                    }
                }
            }
        }
    }

    private static void mergeParentComment(Map<String, CommentItem> map) {
        if (map == null || map.isEmpty()) {
            return;
        }
        Iterator<Map.Entry<String, CommentItem>> it = map.entrySet().iterator();
        while (it.hasNext()) {
            Map.Entry<String, CommentItem> next = it.next();
            if (next != null && next.getValue() != null) {
                CommentItem value = next.getValue();
                if (!TextUtils.isEmpty(value.getParentCommentId())) {
                    CommentItem commentItem = map.get(value.getParentCommentId());
                    if (commentItem == null) {
                        LogUtil.printVariablesWithFuctionName(3, TAG, "Parent comment not find!!!");
                    } else {
                        ArrayList<CommentItem> childList = commentItem.getChildList();
                        if (childList == null) {
                            childList = new ArrayList<>();
                        }
                        childList.add(value);
                        commentItem.setChildList(childList);
                        it.remove();
                    }
                }
            }
        }
    }

    public static void sort(ArrayList<CommentItem> arrayList) {
        sort(arrayList, 1);
    }

    public static void sort(ArrayList<CommentItem> arrayList, int i) {
        if (arrayList == null) {
            return;
        }
        Collections.sort(arrayList, i == 1 ? new LastUpdateComparator() : new CreateTimeComparator());
    }

    private static class LastUpdateComparator implements Comparator<CommentItem> {
        private LastUpdateComparator() {
        }

        @Override // java.util.Comparator
        public int compare(CommentItem commentItem, CommentItem commentItem2) {
            if (commentItem == null) {
                return commentItem2 == null ? 0 : -1;
            }
            if (commentItem2 == null || commentItem.getLastUpdateTime() > commentItem2.getLastUpdateTime()) {
                return 1;
            }
            return commentItem.getLastUpdateTime() == commentItem2.getLastUpdateTime() ? 0 : -1;
        }
    }

    private static class CreateTimeComparator implements Comparator<CommentItem> {
        private CreateTimeComparator() {
        }

        @Override // java.util.Comparator
        public int compare(CommentItem commentItem, CommentItem commentItem2) {
            if (commentItem == null) {
                return commentItem2 == null ? 0 : -1;
            }
            if (commentItem2 == null || commentItem.getCreateTime() > commentItem2.getCreateTime()) {
                return 1;
            }
            return commentItem.getCreateTime() == commentItem2.getCreateTime() ? 0 : -1;
        }
    }
}
