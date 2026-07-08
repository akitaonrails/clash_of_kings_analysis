package com.elex.timeline.utils;

import com.elex.chatservice.util.LogUtil;
import com.elex.timeline.model.CommentVote;
import com.google.firebase.database.DataSnapshot;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class VoteUtils {
    private static final String TAG = "VoteUtils";

    public static List<CommentVote> wrap(DataSnapshot dataSnapshot) {
        if (dataSnapshot != null) {
            try {
                if (dataSnapshot.exists()) {
                    LogUtil.printVariablesWithFuctionName(3, TAG, "dataSnapshot count:", Integer.valueOf((int) dataSnapshot.getChildrenCount()));
                    ArrayList arrayList = new ArrayList();
                    Iterator<DataSnapshot> it = dataSnapshot.getChildren().iterator();
                    while (it.hasNext()) {
                        CommentVote commentVoteWrap = CommentVote.wrap(it.next());
                        if (commentVoteWrap != null) {
                            arrayList.add(commentVoteWrap);
                        }
                    }
                    return arrayList;
                }
            } catch (Exception e) {
                LogUtil.printVariablesWithFuctionName(3, TAG, "wrap error:", e);
                return new ArrayList();
            }
        }
        throw new IllegalArgumentException("DataSnapshot is null or not exist!!!");
    }
}
