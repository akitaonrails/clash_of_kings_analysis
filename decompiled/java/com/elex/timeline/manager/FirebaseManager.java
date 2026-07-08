package com.elex.timeline.manager;

import android.content.Context;
import android.text.TextUtils;
import com.elex.chatservice.util.LogUtil;
import com.elex.optc.log.Utils;
import com.elex.timeline.model.ChannelInfo;
import com.elex.timeline.model.CommentItem;
import com.elex.timeline.model.HeadBox;
import com.elex.timeline.model.MsgInfo;
import com.elex.timeline.model.TimelineItem;
import com.elex.timeline.model.TopicTheme;
import com.elex.timeline.model.TopiclikeItem;
import com.elex.timeline.model.User;
import com.elex.timeline.utils.AvatarBoxUtils;
import com.elex.timeline.utils.CommentUtils;
import com.elex.timeline.utils.GsonUtil;
import com.elex.timeline.utils.TopicThemeUtils;
import com.elex.timeline.view.IDataChange;
import com.elex.timeline.view.IDataChangeList;
import com.elex.timeline.view.fragment.TimelineFragment;
import com.google.firebase.database.DataSnapshot;
import com.google.firebase.database.DatabaseError;
import com.google.firebase.database.DatabaseReference;
import com.google.firebase.database.ValueEventListener;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import org.apache.http.cookie.ClientCookie;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: loaded from: classes3.dex */
public class FirebaseManager {
    public static final String APP_ID = "100001";
    public static final String APP_ID_TEST = "111111";
    public static final String CoreData = "coreData";
    public static final String FreeData = "freeData";
    public static final String ObserveNodeData = "observeNode";
    private static FirebaseManager instance;
    private DatabaseReference communityFireBase;
    private DatabaseReference configFireBase;
    private DatabaseReference openFireBase;

    private FirebaseManager(Context context) {
        this.communityFireBase = null;
        this.configFireBase = null;
        this.openFireBase = null;
        this.communityFireBase = FirebaseDatabaseMgr.getInstance(context).getCommon();
        this.configFireBase = FirebaseDatabaseMgr.getInstance(context).getConfig();
        this.openFireBase = FirebaseDatabaseMgr.getInstance(context).getOpen();
    }

    public static FirebaseManager getInstance(Context context) {
        if (instance == null) {
            synchronized (FirebaseManager.class) {
                if (instance == null) {
                    instance = new FirebaseManager(context);
                }
            }
        }
        return instance;
    }

    public DatabaseReference getCommunityFireBase() {
        return this.communityFireBase;
    }

    public void getCommentList(String str, final IDataChangeList<CommentItem> iDataChangeList) {
        getCommunityFireBase().child(CoreData).child(ClientCookie.COMMENT_ATTR).orderByChild(TimeLineDot.TOPIC_ID).equalTo(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.1
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (CommentUtils.commentOptEnable()) {
                    CommentUtils.onCommentMergeChange(dataSnapshot, iDataChangeList);
                    return;
                }
                if (dataSnapshot.exists()) {
                    final ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                            CommentItem commentItem = (CommentItem) GsonUtil.fromJson(dataSnapshot2, CommentItem.class);
                            commentItem.setId(dataSnapshot2.getKey());
                            if (TextUtils.isEmpty(commentItem.getParentCommentId()) && TextUtils.isEmpty(commentItem.getReplyToCommentId())) {
                                arrayList.add(commentItem);
                            }
                        }
                    }
                    for (int i = 0; i < arrayList.size(); i++) {
                        CommentItem commentItem2 = (CommentItem) arrayList.get(i);
                        FirebaseManager.this.getCommentChildrenListForSingle(commentItem2, commentItem2.getId(), new IDataChangeList<CommentItem>() { // from class: com.elex.timeline.manager.FirebaseManager.1.1
                            @Override // com.elex.timeline.view.IDataChangeList
                            public void OnSuccess(ArrayList<CommentItem> arrayList2) {
                                if (iDataChangeList != null) {
                                    iDataChangeList.OnSuccess(arrayList);
                                }
                            }

                            @Override // com.elex.timeline.view.IDataChangeList
                            public void OnFailed() {
                                if (iDataChangeList != null) {
                                    iDataChangeList.OnSuccess(arrayList);
                                }
                            }
                        });
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getUidLike(String str, final IDataChangeList<TopiclikeItem> iDataChangeList) {
        getCommunityFireBase().child(CoreData).child("likeOfTopic").orderByChild("createUid").equalTo(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.2
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot != null) {
                    ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                            arrayList.add((TopiclikeItem) GsonUtil.fromJson(dataSnapshot2, TopiclikeItem.class));
                        }
                    }
                    IDataChangeList iDataChangeList2 = iDataChangeList;
                    if (iDataChangeList2 != null) {
                        iDataChangeList2.OnSuccess(arrayList);
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getUser(String str, final IDataChange<User> iDataChange) {
        if (str == null) {
            return;
        }
        getCommunityFireBase().child(CoreData).child("user").child(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.3
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                LogUtil.printVariablesWithFuctionName(3, LogUtil.TAG_DEBUG, "onDataChange");
                if (dataSnapshot == null || dataSnapshot.getValue() == null) {
                    return;
                }
                User user = (User) GsonUtil.fromJson(dataSnapshot, User.class);
                if (dataSnapshot.getKey() != null && user != null) {
                    user.setUid(dataSnapshot.getKey());
                }
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnSuccess(user);
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnFailed();
                }
            }
        });
    }

    public void getUserForSingle(String str, final IDataChange<User> iDataChange) {
        if (str == null) {
            return;
        }
        getCommunityFireBase().child(CoreData).child("user").child(str).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.4
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot == null || dataSnapshot.getValue() == null) {
                    return;
                }
                User user = (User) GsonUtil.fromJson(dataSnapshot, User.class);
                if (dataSnapshot.getKey() != null && user != null) {
                    user.setUid(dataSnapshot.getKey());
                }
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnSuccess(user);
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnFailed();
                }
            }
        });
    }

    public void getTimelineById(String str, final IDataChange<TimelineItem> iDataChange) {
        getCommunityFireBase().child(CoreData).child("topic").child(str).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.5
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                TimelineItem timelineItemWrap = TimelineItem.wrap(dataSnapshot);
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnSuccess(timelineItemWrap);
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnFailed();
                }
            }
        });
    }

    public void getTimelineCommentCountById(String str, final IDataChange<Integer> iDataChange) {
        getCommunityFireBase().child(CoreData).child("topic").child(str).child("commentCount").addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.6
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                IDataChange iDataChange2;
                if (dataSnapshot == null || dataSnapshot.getValue() == null || (iDataChange2 = iDataChange) == null) {
                    return;
                }
                iDataChange2.OnSuccess((Integer) dataSnapshot.getValue(Integer.class));
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnFailed();
                }
            }
        });
    }

    public void getCommentChildrenList(String str, final IDataChangeList<CommentItem> iDataChangeList) {
        getCommunityFireBase().child(CoreData).child(ClientCookie.COMMENT_ATTR).orderByChild("parentCommentId").equalTo(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.7
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (CommentUtils.commentOptEnable()) {
                    CommentUtils.onCommentExpandChange(dataSnapshot, iDataChangeList);
                    return;
                }
                if (dataSnapshot.exists()) {
                    ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                            CommentItem commentItem = (CommentItem) GsonUtil.fromJson(dataSnapshot2, CommentItem.class);
                            commentItem.setId(dataSnapshot2.getKey());
                            arrayList.add(commentItem);
                        }
                    }
                    IDataChangeList iDataChangeList2 = iDataChangeList;
                    if (iDataChangeList2 != null) {
                        iDataChangeList2.OnSuccess(arrayList);
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getCommentChildrenListForSingle(final CommentItem commentItem, String str, final IDataChangeList<CommentItem> iDataChangeList) {
        getCommunityFireBase().child(CoreData).child(ClientCookie.COMMENT_ATTR).orderByChild("parentCommentId").equalTo(str).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.8
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                ArrayList<CommentItem> arrayList = new ArrayList<>();
                if (!dataSnapshot.exists()) {
                    IDataChangeList iDataChangeList2 = iDataChangeList;
                    if (iDataChangeList2 != null) {
                        iDataChangeList2.OnSuccess(arrayList);
                        return;
                    }
                    return;
                }
                for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                    if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                        CommentItem commentItem2 = (CommentItem) GsonUtil.fromJson(dataSnapshot2, CommentItem.class);
                        commentItem2.setId(dataSnapshot2.getKey());
                        arrayList.add(commentItem2);
                    }
                }
                commentItem.setChildList(arrayList);
                IDataChangeList iDataChangeList3 = iDataChangeList;
                if (iDataChangeList3 != null) {
                    iDataChangeList3.OnSuccess(arrayList);
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getUserFansList(String str, final IDataChangeList<User> iDataChangeList) {
        if (str == null) {
            return;
        }
        getCommunityFireBase().child(FreeData).child("userFans").child(str).orderByChild("createtime").addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.9
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot.exists()) {
                    final ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null) {
                            arrayList.add(dataSnapshot2.getKey());
                        }
                    }
                    final ArrayList arrayList2 = new ArrayList();
                    for (final int i = 0; i < arrayList.size(); i++) {
                        FirebaseManager.this.getUser((String) arrayList.get(i), new IDataChange<User>() { // from class: com.elex.timeline.manager.FirebaseManager.9.1
                            @Override // com.elex.timeline.view.IDataChange
                            public void OnFailed() {
                            }

                            @Override // com.elex.timeline.view.IDataChange
                            public void OnSuccess(User user) {
                                arrayList2.add(user);
                                if (i != arrayList.size() - 1 || iDataChangeList == null) {
                                    return;
                                }
                                iDataChangeList.OnSuccess(arrayList2);
                            }
                        });
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getUserFlollwsList(String str, final IDataChangeList<User> iDataChangeList) {
        if (str == null) {
            return;
        }
        getCommunityFireBase().child(FreeData).child("userFollow").child(str).orderByChild("createtime").addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.10
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot.exists()) {
                    final ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null) {
                            arrayList.add(dataSnapshot2.getKey());
                        }
                    }
                    final ArrayList arrayList2 = new ArrayList();
                    for (final int i = 0; i < arrayList.size(); i++) {
                        FirebaseManager.this.getUserForSingle((String) arrayList.get(i), new IDataChange<User>() { // from class: com.elex.timeline.manager.FirebaseManager.10.1
                            @Override // com.elex.timeline.view.IDataChange
                            public void OnFailed() {
                            }

                            @Override // com.elex.timeline.view.IDataChange
                            public void OnSuccess(User user) {
                                arrayList2.add(user);
                                if (i != arrayList.size() - 1 || iDataChangeList == null) {
                                    return;
                                }
                                iDataChangeList.OnSuccess(arrayList2);
                            }
                        });
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getUserlikemeList(String str, final IDataChangeList<User> iDataChangeList) {
        if (str == null) {
            return;
        }
        getCommunityFireBase().child(FreeData).child("userBeLike").child(str).orderByChild("createtime").addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.11
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot.exists()) {
                    final ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null) {
                            arrayList.add(dataSnapshot2.getKey());
                        }
                    }
                    final ArrayList arrayList2 = new ArrayList();
                    for (final int i = 0; i < arrayList.size(); i++) {
                        FirebaseManager.this.getUser((String) arrayList.get(i), new IDataChange<User>() { // from class: com.elex.timeline.manager.FirebaseManager.11.1
                            @Override // com.elex.timeline.view.IDataChange
                            public void OnFailed() {
                            }

                            @Override // com.elex.timeline.view.IDataChange
                            public void OnSuccess(User user) {
                                arrayList2.add(user);
                                if (i != arrayList.size() - 1 || iDataChangeList == null) {
                                    return;
                                }
                                iDataChangeList.OnSuccess(arrayList2);
                            }
                        });
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getChannelInfoList(final IDataChangeList<ChannelInfo> iDataChangeList) {
        getCommunityFireBase().child(FreeData).child("messageChannel").child(UserManager.getInstance().user.getUid()).orderByChild("createtime").addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.12
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot.exists()) {
                    ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                            ChannelInfo channelInfo = (ChannelInfo) GsonUtil.fromJson(dataSnapshot2, ChannelInfo.class);
                            channelInfo.setChannelId(dataSnapshot2.getKey());
                            arrayList.add(channelInfo);
                        }
                    }
                    IDataChangeList iDataChangeList2 = iDataChangeList;
                    if (iDataChangeList2 != null) {
                        iDataChangeList2.OnSuccess(arrayList);
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getWhoSeeMeList(String str, final IDataChangeList<User> iDataChangeList) {
        if (str == null) {
            return;
        }
        getCommunityFireBase().child(FreeData).child("userBeVisit").child(str).orderByChild("createtime").addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.13
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot.exists()) {
                    final ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null) {
                            arrayList.add(dataSnapshot2.getKey());
                        }
                    }
                    final ArrayList arrayList2 = new ArrayList();
                    for (final int i = 0; i < arrayList.size(); i++) {
                        FirebaseManager.this.getUser((String) arrayList.get(i), new IDataChange<User>() { // from class: com.elex.timeline.manager.FirebaseManager.13.1
                            @Override // com.elex.timeline.view.IDataChange
                            public void OnFailed() {
                            }

                            @Override // com.elex.timeline.view.IDataChange
                            public void OnSuccess(User user) {
                                arrayList2.add(user);
                                if (i != arrayList.size() - 1 || iDataChangeList == null) {
                                    return;
                                }
                                iDataChangeList.OnSuccess(arrayList2);
                            }
                        });
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getMyCommentList(String str, final IDataChangeList<CommentItem> iDataChangeList) {
        getCommunityFireBase().child(FreeData).child("userBeComment").child(str).orderByValue().addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.14
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot.exists()) {
                    final ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                            FirebaseManager.this.getCommunityFireBase().child(FirebaseManager.CoreData).child(ClientCookie.COMMENT_ATTR).child(dataSnapshot2.getKey()).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.14.1
                                @Override // com.google.firebase.database.ValueEventListener
                                public void onCancelled(DatabaseError databaseError) {
                                }

                                @Override // com.google.firebase.database.ValueEventListener
                                public void onDataChange(DataSnapshot dataSnapshot3) {
                                    CommentItem commentItem = (CommentItem) GsonUtil.fromJson(dataSnapshot3, CommentItem.class);
                                    commentItem.setId(dataSnapshot3.getKey());
                                    arrayList.add(commentItem);
                                    if (iDataChangeList != null) {
                                        iDataChangeList.OnSuccess(arrayList);
                                    }
                                }
                            });
                        }
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getMyReplyCommentList(String str, final IDataChangeList<CommentItem> iDataChangeList) {
        getCommunityFireBase().child(FreeData).child("userComment").child(str).orderByValue().addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.15
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot.exists()) {
                    final ArrayList arrayList = new ArrayList();
                    for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                        if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                            FirebaseManager.this.getCommunityFireBase().child(FirebaseManager.CoreData).child(ClientCookie.COMMENT_ATTR).child(dataSnapshot2.getKey()).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.15.1
                                @Override // com.google.firebase.database.ValueEventListener
                                public void onCancelled(DatabaseError databaseError) {
                                }

                                @Override // com.google.firebase.database.ValueEventListener
                                public void onDataChange(DataSnapshot dataSnapshot3) {
                                    CommentItem commentItem = (CommentItem) GsonUtil.fromJson(dataSnapshot3, CommentItem.class);
                                    commentItem.setId(dataSnapshot3.getKey());
                                    arrayList.add(commentItem);
                                    if (iDataChangeList != null) {
                                        iDataChangeList.OnSuccess(arrayList);
                                    }
                                }
                            });
                        }
                    }
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChangeList iDataChangeList2 = iDataChangeList;
                if (iDataChangeList2 != null) {
                    iDataChangeList2.OnFailed();
                }
            }
        });
    }

    public void getMessageList(String str, int i, final IDataChangeList<MsgInfo> iDataChangeList) {
        getCommunityFireBase().child(FreeData).child("messageIdList").child(UserManager.getInstance().user.getUid()).child(str).orderByValue().limitToLast(i).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.16
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                ArrayList arrayList = new ArrayList();
                for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                    if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                        arrayList.add(dataSnapshot2.getKey());
                    }
                }
                final ArrayList arrayList2 = new ArrayList();
                for (int i2 = 0; i2 < arrayList.size(); i2++) {
                    FirebaseManager.this.getCommunityFireBase().child(FirebaseManager.CoreData).child("message").child((String) arrayList.get(i2)).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.16.1
                        @Override // com.google.firebase.database.ValueEventListener
                        public void onCancelled(DatabaseError databaseError) {
                        }

                        @Override // com.google.firebase.database.ValueEventListener
                        public void onDataChange(DataSnapshot dataSnapshot3) {
                            arrayList2.add((MsgInfo) GsonUtil.fromJson(dataSnapshot3, MsgInfo.class));
                            if (iDataChangeList != null) {
                                iDataChangeList.OnSuccess(arrayList2);
                            }
                        }
                    });
                }
            }
        });
    }

    public void getMessageListMore(String str, int i, long j, final IDataChangeList<MsgInfo> iDataChangeList) {
        getCommunityFireBase().child(FreeData).child("messageIdList").child(UserManager.getInstance().user.getUid()).child(str).orderByValue().limitToLast(i).endAt(j).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.17
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                final ArrayList arrayList = new ArrayList();
                for (DataSnapshot dataSnapshot2 : dataSnapshot.getChildren()) {
                    if (dataSnapshot2 != null && dataSnapshot2.getValue() != null) {
                        arrayList.add(dataSnapshot2.getKey());
                    }
                }
                final ArrayList arrayList2 = new ArrayList();
                for (final int i2 = 0; i2 < arrayList.size(); i2++) {
                    FirebaseManager.this.getCommunityFireBase().child(FirebaseManager.CoreData).child("message").child((String) arrayList.get(i2)).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.17.1
                        @Override // com.google.firebase.database.ValueEventListener
                        public void onCancelled(DatabaseError databaseError) {
                        }

                        @Override // com.google.firebase.database.ValueEventListener
                        public void onDataChange(DataSnapshot dataSnapshot3) {
                            arrayList2.add((MsgInfo) GsonUtil.fromJson(dataSnapshot3, MsgInfo.class));
                            if (i2 != arrayList.size() - 1 || iDataChangeList == null) {
                                return;
                            }
                            iDataChangeList.OnSuccess(arrayList2);
                        }
                    });
                }
            }
        });
    }

    public void isMyFollow(String str, final IDataChange<Boolean> iDataChange) {
        getCommunityFireBase().child(FreeData).child("userFollow").child(UserManager.getInstance().user.getUid()).child(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.18
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot == null || dataSnapshot.getValue() == null) {
                    IDataChange iDataChange2 = iDataChange;
                    if (iDataChange2 != null) {
                        iDataChange2.OnSuccess(false);
                        return;
                    }
                    return;
                }
                IDataChange iDataChange3 = iDataChange;
                if (iDataChange3 != null) {
                    iDataChange3.OnSuccess(true);
                }
            }
        });
    }

    public void isMyFans(String str, final IDataChange<Boolean> iDataChange) {
        getCommunityFireBase().child(FreeData).child("userFans").child(UserManager.getInstance().user.getUid()).child(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.19
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot == null || dataSnapshot.getValue() == null) {
                    IDataChange iDataChange2 = iDataChange;
                    if (iDataChange2 != null) {
                        iDataChange2.OnSuccess(false);
                        return;
                    }
                    return;
                }
                IDataChange iDataChange3 = iDataChange;
                if (iDataChange3 != null) {
                    iDataChange3.OnSuccess(true);
                }
            }
        });
    }

    public void isMyLike(String str, final IDataChange<Boolean> iDataChange) {
        getCommunityFireBase().child(FreeData).child("userLikeUser").child(UserManager.getInstance().user.getUid()).child(str).addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.20
            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                if (dataSnapshot == null || dataSnapshot.getValue() == null) {
                    IDataChange iDataChange2 = iDataChange;
                    if (iDataChange2 != null) {
                        iDataChange2.OnSuccess(false);
                        return;
                    }
                    return;
                }
                IDataChange iDataChange3 = iDataChange;
                if (iDataChange3 != null) {
                    iDataChange3.OnSuccess(true);
                }
            }
        });
    }

    public String getFirebaseUrl(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://forumdb111111.firebaseio.com/";
        }
        return "https://forumdb100001.firebaseio.com/";
    }

    public String getConfigFirebaseUrl(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://forumdbconfig111111.firebaseio.com/";
        }
        return "https://forumdbconfig100001.firebaseio.com/";
    }

    public String getOpenFirebaseUrl(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://forumdbopen111111.firebaseio.com/";
        }
        return "https://forumdbopen100001.firebaseio.com/";
    }

    public void createTopic(TimelineItem timelineItem, final IDataChange iDataChange) {
        HashMap map = new HashMap();
        map.put(TimeLineDot.URL_PATH, TimeLineDot.TOPIC_CREATE);
        if (timelineItem != null && !TextUtils.isEmpty(timelineItem.getThemeId())) {
            map.put(TimeLineDot.THEME_ID, timelineItem.getThemeId());
        }
        TimeLineDot.dot(map);
        this.openFireBase.child("topic").push().setValue((Object) timelineItem, new DatabaseReference.CompletionListener() { // from class: com.elex.timeline.manager.FirebaseManager.21
            @Override // com.google.firebase.database.DatabaseReference.CompletionListener
            public void onComplete(DatabaseError databaseError, DatabaseReference databaseReference) {
                if (databaseError == null) {
                    IDataChange iDataChange2 = iDataChange;
                    if (iDataChange2 != null) {
                        iDataChange2.OnSuccess(null);
                        return;
                    }
                    return;
                }
                IDataChange iDataChange3 = iDataChange;
                if (iDataChange3 != null) {
                    iDataChange3.OnFailed();
                }
            }
        });
    }

    public void getRuleVersion(final IDataChange<Integer> iDataChange) {
        this.configFireBase.child("regulation/version").addValueEventListener(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.22
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                IDataChange iDataChange2;
                if (dataSnapshot == null || dataSnapshot.getValue() == null || (iDataChange2 = iDataChange) == null) {
                    return;
                }
                iDataChange2.OnSuccess((Integer) dataSnapshot.getValue(Integer.class));
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                IDataChange iDataChange2 = iDataChange;
                if (iDataChange2 != null) {
                    iDataChange2.OnFailed();
                }
            }
        });
    }

    public void queryAvatarBox(final IDataChange<List<HeadBox>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        this.configFireBase.child("headBox").addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.23
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                final List<HeadBox> listWrap = AvatarBoxUtils.wrap(dataSnapshot);
                User user = UserManager.getInstance().user;
                if (user != null && !TextUtils.isEmpty(user.getUid()) && listWrap != null && !listWrap.isEmpty()) {
                    FirebaseManager.this.queryUserAvatarBoxes(UserManager.getInstance().user.getUid(), new IDataChange<HashMap<String, String>>() { // from class: com.elex.timeline.manager.FirebaseManager.23.1
                        @Override // com.elex.timeline.view.IDataChange
                        public void OnSuccess(HashMap<String, String> map) {
                            iDataChange.OnSuccess(AvatarBoxUtils.merger(listWrap, map));
                        }

                        @Override // com.elex.timeline.view.IDataChange
                        public void OnFailed() {
                            iDataChange.OnFailed();
                        }
                    });
                } else {
                    iDataChange.OnSuccess(listWrap);
                }
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                iDataChange.OnFailed();
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void queryUserAvatarBoxes(final String str, final IDataChange<HashMap<String, String>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        if (TextUtils.isEmpty(str)) {
            iDataChange.OnFailed();
        }
        getCommunityFireBase().child(FreeData).child("headBoxList").child(str).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.24
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                iDataChange.OnSuccess(AvatarBoxUtils.wrapUserAvatarBoxs(str, dataSnapshot));
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                iDataChange.OnFailed();
            }
        });
    }

    public void queryTopicThemes(final IDataChange<List<TopicTheme>> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        this.communityFireBase.child(CoreData).child("theme").addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.25
            @Override // com.google.firebase.database.ValueEventListener
            public void onDataChange(DataSnapshot dataSnapshot) {
                iDataChange.OnSuccess(TopicThemeUtils.wrap(dataSnapshot));
            }

            @Override // com.google.firebase.database.ValueEventListener
            public void onCancelled(DatabaseError databaseError) {
                iDataChange.OnFailed();
            }
        });
    }

    public void queryTopicTheme(String str, final IDataChange<TopicTheme> iDataChange) {
        if (iDataChange == null) {
            return;
        }
        if (TextUtils.isEmpty(str)) {
            iDataChange.OnFailed();
        } else {
            this.communityFireBase.child(CoreData).child("theme").child(str).addListenerForSingleValueEvent(new ValueEventListener() { // from class: com.elex.timeline.manager.FirebaseManager.26
                @Override // com.google.firebase.database.ValueEventListener
                public void onDataChange(DataSnapshot dataSnapshot) {
                    iDataChange.OnSuccess(TopicTheme.wrap(dataSnapshot));
                }

                @Override // com.google.firebase.database.ValueEventListener
                public void onCancelled(DatabaseError databaseError) {
                    iDataChange.OnFailed();
                }
            });
        }
    }

    public void setRegulationVersion(int i) {
        HashMap map = new HashMap();
        map.put("version", Integer.valueOf(i));
        map.put(RtspHeaders.Values.TIME, Long.valueOf(System.currentTimeMillis()));
        this.openFireBase.child("regulation").child(UserManager.getInstance().user.getUid()).updateChildren(map);
    }

    public void updateUserHead(long j) {
        String mD5Hex = Utils.getMD5Hex(UserManager.getInstance().user.getUid() + j);
        HashMap map = new HashMap();
        map.put("createUid", UserManager.getInstance().user.getUid());
        map.put(TimelineFragment.SORT_TYPE_HOT, Long.valueOf(System.currentTimeMillis()));
        map.put("headPicVer", Long.valueOf(j));
        this.openFireBase.child("userhead").child(mD5Hex).updateChildren(map);
    }

    public void updateUserBg(long j) {
        String mD5Hex = Utils.getMD5Hex(UserManager.getInstance().user.getUid() + j);
        HashMap map = new HashMap();
        map.put("createUid", UserManager.getInstance().user.getUid());
        map.put(TimelineFragment.SORT_TYPE_HOT, Long.valueOf(System.currentTimeMillis()));
        map.put("backgroundPicVer", Long.valueOf(j));
        this.openFireBase.child("background").child(mD5Hex).updateChildren(map);
    }
}
