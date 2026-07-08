package com.elex.chatservice.view.allianceshare.util;

import android.widget.GridView;
import android.widget.LinearLayout;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONException;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferUtility;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.SwitchUtils;
import com.elex.chatservice.model.UserManager;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.thread.ThreadFactoryUtils;
import com.elex.chatservice.util.ScaleUtil;
import com.elex.chatservice.view.allianceshare.AllianceShareDetailActivity;
import com.elex.chatservice.view.allianceshare.AllianceShareListActivity;
import com.elex.chatservice.view.allianceshare.model.AllianceShareAuthority;
import com.elex.chatservice.view.allianceshare.model.AllianceShareComment;
import com.elex.chatservice.view.allianceshare.model.AllianceShareImageData;
import com.elex.chatservice.view.allianceshare.model.AllianceShareInfo;
import com.elex.chatservice.view.allianceshare.model.ImageItem;
import com.google.android.gcm.GCMConstants;
import com.google.firebase.database.ChildEventListener;
import com.google.firebase.database.DataSnapshot;
import com.google.firebase.database.DatabaseError;
import com.google.firebase.database.DatabaseReference;
import com.naver.glink.android.sdk.api.request.LikeRequests;
import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.apache.commons.lang3.StringUtils;
import org.apache.http.cookie.ClientCookie;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: loaded from: classes3.dex */
public class AllianceShareManager {
    public static final String ALLIANCE_DETAIL_FID = "alliance_detail_fid";
    public static final int ALLIANCE_SHARE_COMMENT = 102;
    public static final int ALLIANCE_SHARE_IMAGE = 2;
    public static final int ALLIANCE_SHARE_LIKE = 101;
    private static final int ALLIANCE_SHARE_LOAD_COUNT = 20;
    public static final int ALLIANCE_SHARE_MSG = 1;
    public static final int ALLIANCE_SHARE_VIDEO = 3;
    public static final String AS3_SERVER_IMAGE_BASE_THUMB_URL = "https://d29y2x19w6dr3n.cloudfront.net/thumb_";
    public static final String AS3_SERVER_IMAGE_BASE_URL = "https://di3k5ngn3qzzq.cloudfront.net/";
    public static final String BUCKET_NAME = "cokallianceshare2";
    public static final String COGNITO_POOL_ID = "us-east-1:6230e174-850c-45c8-9e26-67ba0622cdf3";
    public static final int SHARE_NUM_LIMIT = 9;
    private static final String TAG = "AllianceShareManager";
    public static final int TAKE_PICTURE = 65500;
    public static boolean isAllianceShareEnable = true;
    public static long localNewestAllianceShareTime;
    private static AllianceShareManager mInstance;
    public static long remoteNewestAllianceShareTime;
    private ExecutorService executorService;
    private TransferUtility transferUtility;
    private DatabaseReference allianceShareFireBase = null;
    private List<AllianceShareInfo> allianceShareData = null;
    private List<AllianceShareComment> allianceShareNotice = null;
    private Map<String, AllianceShareInfo> allianceShareDataMap = null;
    private Map<String, AllianceShareComment> allianceShareNoticeMap = null;
    private Map<String, ImageItem> selectedImage = new HashMap();

    public static int getGridColumNumByImageNum(int i) {
        if (i == 0) {
            return 0;
        }
        if (i == 1) {
            return 1;
        }
        return (i == 2 || i == 4) ? 2 : 3;
    }

    public int getGridRowNumByImageNum(int i) {
        if (i == 0) {
            return 0;
        }
        if (i <= 3) {
            return 1;
        }
        return i <= 6 ? 2 : 3;
    }

    public void goOffline() {
    }

    private AllianceShareManager() {
        this.executorService = null;
        this.transferUtility = null;
        this.executorService = Executors.newFixedThreadPool(2, ThreadFactoryUtils.threadFactory(TAG));
        this.transferUtility = Util.getTransferUtility(ChatServiceController.hostActivity);
    }

    public Map<String, ImageItem> getSelectedImages() {
        return this.selectedImage;
    }

    public List<ImageItem> getSelctedImageArray() {
        ArrayList arrayList = new ArrayList();
        Map<String, ImageItem> map = this.selectedImage;
        if (map != null && map.size() > 0) {
            for (ImageItem imageItem : this.selectedImage.values()) {
                if (imageItem != null) {
                    arrayList.add(0, imageItem);
                }
            }
        }
        return arrayList;
    }

    public boolean containsSelelctedImageKey(String str) {
        Map<String, ImageItem> map;
        if (StringUtils.isEmpty(str) || (map = this.selectedImage) == null || map.size() <= 0) {
            return false;
        }
        return this.selectedImage.containsKey(str);
    }

    public void clearSelectedImages() {
        Map<String, ImageItem> map = this.selectedImage;
        if (map != null) {
            map.clear();
        }
    }

    public List<AllianceShareInfo> getAllianceShareData() {
        return this.allianceShareData;
    }

    public boolean isAllianceShareDataExist() {
        List<AllianceShareInfo> list = this.allianceShareData;
        return list != null && list.size() > 0;
    }

    public List<AllianceShareComment> getAllianceShareNoticeData() {
        return this.allianceShareNotice;
    }

    public int getAllianceShareNoticeNum() {
        List<AllianceShareComment> list = this.allianceShareNotice;
        if (list != null) {
            return list.size();
        }
        return 0;
    }

    public static AllianceShareManager getInstance() {
        if (mInstance == null) {
            synchronized (AllianceShareManager.class) {
                if (mInstance == null) {
                    mInstance = new AllianceShareManager();
                }
            }
        }
        return mInstance;
    }

    public static AllianceShareInfo parseAllianceShareData(DataSnapshot dataSnapshot) {
        if (dataSnapshot == null) {
            return null;
        }
        AllianceShareInfo allianceShareInfo = new AllianceShareInfo();
        if (dataSnapshot.hasChild("at")) {
            allianceShareInfo.setAt(dataSnapshot.child("at").getValue().toString());
        }
        if (dataSnapshot.hasChild("authority")) {
            allianceShareInfo.setAuthority((AllianceShareAuthority) dataSnapshot.child("authority").getValue(AllianceShareAuthority.class));
        }
        if (dataSnapshot.hasChild("data")) {
            String string = dataSnapshot.child("data").getValue().toString();
            if (StringUtils.isNotEmpty(string)) {
                try {
                    allianceShareInfo.setData(JSON.parseArray(string, AllianceShareImageData.class));
                } catch (JSONException e) {
                    e.printStackTrace();
                }
            }
        }
        if (dataSnapshot.hasChild("fid")) {
            allianceShareInfo.setFid(dataSnapshot.child("fid").getValue().toString());
        }
        if (dataSnapshot.hasChild("id")) {
            allianceShareInfo.setId(dataSnapshot.child("id").getValue().toString());
        }
        if (dataSnapshot.hasChild("msg")) {
            allianceShareInfo.setMsg(dataSnapshot.child("msg").getValue().toString());
        }
        if (dataSnapshot.hasChild(GCMConstants.EXTRA_SENDER)) {
            allianceShareInfo.setSender(dataSnapshot.child(GCMConstants.EXTRA_SENDER).getValue().toString());
        }
        if (dataSnapshot.hasChild("status")) {
            allianceShareInfo.setStatus(((Long) dataSnapshot.child("status").getValue(Long.class)).intValue());
        }
        if (dataSnapshot.hasChild(RtspHeaders.Values.TIME)) {
            allianceShareInfo.setTime(((Long) dataSnapshot.child(RtspHeaders.Values.TIME).getValue(Long.class)).longValue());
        }
        if (dataSnapshot.hasChild("type")) {
            allianceShareInfo.setType(((Long) dataSnapshot.child("type").getValue(Long.class)).intValue());
        }
        if (dataSnapshot.hasChild(ClientCookie.COMMENT_ATTR) && dataSnapshot.child(ClientCookie.COMMENT_ATTR).hasChildren()) {
            ArrayList arrayList = new ArrayList();
            for (DataSnapshot dataSnapshot2 : dataSnapshot.child(ClientCookie.COMMENT_ATTR).getChildren()) {
                if (dataSnapshot2 != null) {
                    arrayList.add((AllianceShareComment) dataSnapshot2.getValue(AllianceShareComment.class));
                    Collections.sort(arrayList);
                }
            }
            allianceShareInfo.setComment(arrayList);
        }
        if (!dataSnapshot.hasChild(LikeRequests.LIKE_REACTION_TYPE) || !dataSnapshot.child(LikeRequests.LIKE_REACTION_TYPE).hasChildren()) {
            return allianceShareInfo;
        }
        ArrayList arrayList2 = new ArrayList();
        for (DataSnapshot dataSnapshot3 : dataSnapshot.child(LikeRequests.LIKE_REACTION_TYPE).getChildren()) {
            if (dataSnapshot3 != null) {
                arrayList2.add((AllianceShareComment) dataSnapshot3.getValue(AllianceShareComment.class));
            }
        }
        allianceShareInfo.setLike(arrayList2);
        return allianceShareInfo;
    }

    public static AllianceShareComment parseAllianceShareCommentData(DataSnapshot dataSnapshot) {
        if (dataSnapshot == null) {
            return null;
        }
        AllianceShareComment allianceShareComment = new AllianceShareComment();
        if (dataSnapshot.hasChild("at")) {
            allianceShareComment.setAt(dataSnapshot.child("at").getValue().toString());
        }
        if (dataSnapshot.hasChild("authority")) {
            allianceShareComment.setAuthority((AllianceShareAuthority) dataSnapshot.child("authority").getValue(AllianceShareAuthority.class));
        }
        if (dataSnapshot.hasChild("fid")) {
            allianceShareComment.setFid(dataSnapshot.child("fid").getValue().toString());
        }
        if (dataSnapshot.hasChild("id")) {
            allianceShareComment.setId(dataSnapshot.child("id").getValue().toString());
        }
        if (dataSnapshot.hasChild("msg")) {
            allianceShareComment.setMsg(dataSnapshot.child("msg").getValue().toString());
        }
        if (dataSnapshot.hasChild(GCMConstants.EXTRA_SENDER)) {
            allianceShareComment.setSender(dataSnapshot.child(GCMConstants.EXTRA_SENDER).getValue().toString());
        }
        if (dataSnapshot.hasChild("status")) {
            allianceShareComment.setStatus(((Long) dataSnapshot.child("status").getValue(Long.class)).intValue());
        }
        if (dataSnapshot.hasChild(RtspHeaders.Values.TIME)) {
            allianceShareComment.setTime(((Long) dataSnapshot.child(RtspHeaders.Values.TIME).getValue(Long.class)).longValue());
        }
        if (!dataSnapshot.hasChild("type")) {
            return allianceShareComment;
        }
        allianceShareComment.setType(((Long) dataSnapshot.child("type").getValue(Long.class)).intValue());
        return allianceShareComment;
    }

    private void initShareFireBase() {
        List<AllianceShareInfo> list = this.allianceShareData;
        if (list == null) {
            this.allianceShareData = new ArrayList();
        } else {
            list.clear();
        }
        Map<String, AllianceShareInfo> map = this.allianceShareDataMap;
        if (map == null) {
            this.allianceShareDataMap = new HashMap();
        } else {
            map.clear();
        }
        AllianceShareListActivity.onAllianceShareDataChanged();
    }

    public void goOnline() {
        System.out.println("goOnline");
        if (SwitchUtils.allianceShareFirebaseKeepSynEnable) {
            System.out.println("zp 联盟分享Firebase数据库同步开关是 打开状态！");
        } else {
            System.out.println("zp 联盟分享Firebase数据库同步开关是 关闭状态！");
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void addAllianceShare(AllianceShareInfo allianceShareInfo) {
        Map<String, AllianceShareInfo> map;
        if (allianceShareInfo == null || StringUtils.isEmpty(allianceShareInfo.getId()) || this.allianceShareData == null || (map = this.allianceShareDataMap) == null || map.containsKey(allianceShareInfo.getId())) {
            return;
        }
        this.allianceShareData.add(allianceShareInfo);
        this.allianceShareDataMap.put(allianceShareInfo.getId(), allianceShareInfo);
        Collections.sort(this.allianceShareData);
        if (allianceShareInfo.getTime() > remoteNewestAllianceShareTime) {
            remoteNewestAllianceShareTime = allianceShareInfo.getTime();
        }
        AllianceShareListActivity.onAllianceShareDataChanged();
    }

    private void addAllianceShareNotice(AllianceShareComment allianceShareComment) {
        Map<String, AllianceShareComment> map;
        AllianceShareAuthority authority;
        if (allianceShareComment == null || StringUtils.isEmpty(allianceShareComment.getId()) || this.allianceShareNotice == null || (map = this.allianceShareNoticeMap) == null || map.containsKey(allianceShareComment.getId()) || (authority = allianceShareComment.getAuthority()) == null || !StringUtils.isNotEmpty(authority.getAlliance()) || UserManager.getInstance().getCurrentUser() == null || !StringUtils.isNotEmpty(UserManager.getInstance().getCurrentUser().allianceId) || !authority.getAlliance().equals(UserManager.getInstance().getCurrentUser().allianceId)) {
            return;
        }
        this.allianceShareNotice.add(allianceShareComment);
        this.allianceShareNoticeMap.put(allianceShareComment.getId(), allianceShareComment);
        Collections.sort(this.allianceShareNotice);
        JniController.getInstance().excuteJNIVoidMethod("postAllianceShareNoticeNum", new Object[]{Integer.valueOf(this.allianceShareNotice.size())});
        if (ChatServiceController.getAllianceShareListActivity() != null) {
            ChatServiceController.getAllianceShareListActivity().refreshAllianceShareNotice();
        }
        if (ChatServiceController.getAllianceShareCommentListActivity() != null) {
            ChatServiceController.getAllianceShareCommentListActivity().notifyDataChanged();
        }
        Map<String, AllianceShareInfo> map2 = this.allianceShareDataMap;
        if (map2 == null || map2.containsKey(allianceShareComment.getFid()) || !isAllianceShareEnable || UserManager.getInstance().getCurrentUser() == null) {
            return;
        }
        StringUtils.isEmpty(UserManager.getInstance().getCurrentUser().allianceId);
    }

    public void loadMoreHistoryAllianceShare() {
        List<AllianceShareInfo> list;
        long time;
        if (this.allianceShareFireBase == null || (list = this.allianceShareData) == null || list.size() <= 0) {
            if (ChatServiceController.getAllianceShareListActivity() == null || ChatServiceController.getAllianceShareListActivity().adapter == null) {
                return;
            }
            ChatServiceController.getAllianceShareListActivity().onLoadMoreComplete();
            return;
        }
        int size = this.allianceShareData.size();
        while (true) {
            size--;
            if (size < 0) {
                time = 0;
                break;
            }
            AllianceShareInfo allianceShareInfo = this.allianceShareData.get(size);
            if (allianceShareInfo != null && allianceShareInfo.getTime() > 0) {
                time = allianceShareInfo.getTime();
                break;
            }
        }
        if (time == 0) {
            if (ChatServiceController.getAllianceShareListActivity() == null || ChatServiceController.getAllianceShareListActivity().adapter == null) {
                return;
            }
            ChatServiceController.getAllianceShareListActivity().onLoadMoreComplete();
            return;
        }
        if (ChatServiceController.getAllianceShareListActivity() != null) {
            ChatServiceController.getAllianceShareListActivity().createTimerTask();
        }
        this.allianceShareFireBase.orderByChild(RtspHeaders.Values.TIME).endAt(time).limitToLast(20).addChildEventListener(new ChildEventListener() { // from class: com.elex.chatservice.view.allianceshare.util.AllianceShareManager.1
            @Override // com.google.firebase.database.ChildEventListener
            public void onCancelled(DatabaseError databaseError) {
            }

            @Override // com.google.firebase.database.ChildEventListener
            public void onChildMoved(DataSnapshot dataSnapshot, String str) {
            }

            @Override // com.google.firebase.database.ChildEventListener
            public void onChildRemoved(DataSnapshot dataSnapshot) {
                System.out.println("onChildRemoved");
                System.out.println("data key:" + dataSnapshot.getKey());
                AllianceShareInfo allianceShareData = AllianceShareManager.parseAllianceShareData(dataSnapshot);
                if (allianceShareData != null && StringUtils.isNotEmpty(allianceShareData.getId())) {
                    System.out.println("data time :" + allianceShareData.getTime() + "   type:" + allianceShareData.getType());
                    AllianceShareManager.this.removeData(allianceShareData);
                }
                System.out.println("-------------------------");
            }

            @Override // com.google.firebase.database.ChildEventListener
            public void onChildChanged(DataSnapshot dataSnapshot, String str) {
                System.out.println("onChildChanged");
                System.out.println("data key:" + dataSnapshot.getKey());
                AllianceShareInfo allianceShareData = AllianceShareManager.parseAllianceShareData(dataSnapshot);
                if (allianceShareData != null && StringUtils.isNotEmpty(allianceShareData.getId())) {
                    System.out.println("data time :" + allianceShareData.getTime() + "   type:" + allianceShareData.getType());
                    AllianceShareManager.this.changeData(allianceShareData);
                }
                System.out.println("-------------------------");
            }

            @Override // com.google.firebase.database.ChildEventListener
            public void onChildAdded(DataSnapshot dataSnapshot, String str) {
                System.out.println("onChildAdded");
                System.out.println("data key:" + dataSnapshot.getKey());
                AllianceShareInfo allianceShareData = AllianceShareManager.parseAllianceShareData(dataSnapshot);
                if (allianceShareData != null) {
                    System.out.println("data time :" + allianceShareData.getTime() + "   type:" + allianceShareData.getType());
                    AllianceShareManager.this.addAllianceShare(allianceShareData);
                    if (ChatServiceController.getAllianceShareListActivity() != null && ChatServiceController.getAllianceShareListActivity().adapter != null) {
                        ChatServiceController.getAllianceShareListActivity().onLoadMoreComplete();
                    }
                }
                System.out.println("-------------------------");
            }
        });
    }

    private void initShareNoticeFireBase() {
        this.allianceShareNotice = new ArrayList();
        this.allianceShareNoticeMap = new HashMap();
        AllianceShareListActivity.onAllianceShareDataChanged();
        if (isAllianceShareEnable) {
            StringUtils.isEmpty(UserManager.getInstance().getCurrentUserId());
        }
    }

    public void initFireBase() {
        System.out.println("initFireBase goOnline");
        goOnline();
        initShareFireBase();
        initShareNoticeFireBase();
        ChatServiceController.getAllianceShareListActivity();
    }

    public void clearFireBaseData() {
        List<AllianceShareInfo> list = this.allianceShareData;
        if (list == null) {
            this.allianceShareData = new ArrayList();
        } else {
            list.clear();
        }
        Map<String, AllianceShareInfo> map = this.allianceShareDataMap;
        if (map == null) {
            this.allianceShareDataMap = new HashMap();
        } else {
            map.clear();
        }
        AllianceShareListActivity.onAllianceShareDataChanged();
    }

    private void changeNoticeData(AllianceShareComment allianceShareComment) {
        if (allianceShareComment == null || this.allianceShareNoticeMap == null || StringUtils.isEmpty(allianceShareComment.getId()) || !this.allianceShareNoticeMap.containsKey(allianceShareComment.getId())) {
            return;
        }
        this.allianceShareNoticeMap.put(allianceShareComment.getId(), allianceShareComment);
        for (int i = 0; i < this.allianceShareNotice.size(); i++) {
            AllianceShareComment allianceShareComment2 = this.allianceShareNotice.get(i);
            if (allianceShareComment2 != null && allianceShareComment2.getId().equals(allianceShareComment.getId())) {
                this.allianceShareNotice.set(i, allianceShareComment);
                if (ChatServiceController.getAllianceShareListActivity() != null) {
                    ChatServiceController.getAllianceShareListActivity().refreshAllianceShareNotice();
                    return;
                }
                return;
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void changeData(AllianceShareInfo allianceShareInfo) {
        if (allianceShareInfo == null || this.allianceShareDataMap == null || StringUtils.isEmpty(allianceShareInfo.getId()) || !this.allianceShareDataMap.containsKey(allianceShareInfo.getId())) {
            return;
        }
        this.allianceShareDataMap.put(allianceShareInfo.getId(), allianceShareInfo);
        for (int i = 0; i < this.allianceShareData.size(); i++) {
            AllianceShareInfo allianceShareInfo2 = this.allianceShareData.get(i);
            if (allianceShareInfo2 != null && allianceShareInfo2.getId().equals(allianceShareInfo.getId())) {
                this.allianceShareData.set(i, allianceShareInfo);
                AllianceShareListActivity.onAllianceShareDataChanged();
                AllianceShareDetailActivity.onAllianceShareDataChanged();
                return;
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void removeData(AllianceShareInfo allianceShareInfo) {
        if (allianceShareInfo == null || this.allianceShareDataMap == null || StringUtils.isEmpty(allianceShareInfo.getId()) || !this.allianceShareDataMap.containsKey(allianceShareInfo.getId())) {
            return;
        }
        int i = 0;
        while (true) {
            if (i < this.allianceShareData.size()) {
                AllianceShareInfo allianceShareInfo2 = this.allianceShareData.get(i);
                if (allianceShareInfo2 != null && allianceShareInfo2.getId().equals(allianceShareInfo.getId())) {
                    this.allianceShareData.remove(i);
                    AllianceShareListActivity.onAllianceShareDataChanged();
                    AllianceShareDetailActivity.onAllianceShareDataChanged();
                    break;
                }
                i++;
            } else {
                break;
            }
        }
        this.allianceShareDataMap.remove(allianceShareInfo.getId());
    }

    private void removeNoticeData(AllianceShareComment allianceShareComment) {
        if (allianceShareComment == null || this.allianceShareNoticeMap == null || StringUtils.isEmpty(allianceShareComment.getId()) || !this.allianceShareNoticeMap.containsKey(allianceShareComment.getId())) {
            return;
        }
        int i = 0;
        while (true) {
            if (i >= this.allianceShareNotice.size()) {
                break;
            }
            AllianceShareComment allianceShareComment2 = this.allianceShareNotice.get(i);
            if (allianceShareComment2 == null || !allianceShareComment2.getId().equals(allianceShareComment.getId())) {
                i++;
            } else {
                this.allianceShareNotice.remove(i);
                if (ChatServiceController.getAllianceShareListActivity() != null) {
                    ChatServiceController.getAllianceShareListActivity().refreshAllianceShareNotice();
                }
            }
        }
        Map<String, AllianceShareComment> map = this.allianceShareNoticeMap;
        if (map != null) {
            map.remove(allianceShareComment.getId());
        }
    }

    public int getSelectedImageSize() {
        Map<String, ImageItem> map = this.selectedImage;
        if (map != null) {
            return map.size();
        }
        return 0;
    }

    public boolean canAddImage() {
        return getSelectedImageSize() < 9;
    }

    public void removeSelectedImage(String str) {
        if (this.selectedImage != null && StringUtils.isNotEmpty(str) && this.selectedImage.containsKey(str)) {
            this.selectedImage.remove(str);
        }
    }

    public void putSelectedImage(String str, ImageItem imageItem) {
        Map<String, ImageItem> map = this.selectedImage;
        if (map == null || map.size() >= 9 || StringUtils.isEmpty(str) || imageItem == null) {
            return;
        }
        this.selectedImage.put(str, imageItem);
    }

    public void clearNoticeData() {
        JniController.getInstance().excuteJNIVoidMethod("deleteAllianceShareNotice", new Object[]{getInstance().getAllianceShareNoticeIds()});
        List<AllianceShareComment> list = this.allianceShareNotice;
        if (list != null) {
            list.clear();
        }
        JniController.getInstance().excuteJNIVoidMethod("postAllianceShareNoticeNum", new Object[]{0});
        AllianceShareListActivity.onAllianceShareDataChanged();
    }

    public String getAllianceShareNoticeIds() {
        List<AllianceShareComment> list = this.allianceShareNotice;
        String str = "";
        if (list != null && list.size() > 0) {
            for (int i = 0; i < this.allianceShareNotice.size(); i++) {
                AllianceShareComment allianceShareComment = this.allianceShareNotice.get(i);
                if (allianceShareComment != null && StringUtils.isNotEmpty(allianceShareComment.getId())) {
                    if (StringUtils.isNotEmpty(str)) {
                        str = str + ",";
                    }
                    str = str + allianceShareComment.getId();
                }
            }
        }
        return str;
    }

    public AllianceShareInfo getAllianceShareInfoById(String str) {
        Map<String, AllianceShareInfo> map;
        if (StringUtils.isEmpty(str) || (map = this.allianceShareDataMap) == null || !map.containsKey(str)) {
            return null;
        }
        return this.allianceShareDataMap.get(str);
    }

    public String getLocalAllianceShareImagePath(String str) {
        return DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "alliance_share_image") + str;
    }

    public String getLocalAllianceShareCaptureImagePath(String str) {
        return DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "alliance_share_capture_image") + str;
    }

    public String getLocalAllianceShareImageThumbPath(String str) {
        return DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "alliance_share_image/thumb") + str;
    }

    public String getServerAllianceShareImagePath(String str) {
        return AS3_SERVER_IMAGE_BASE_URL + str;
    }

    public String getServerAllianceShareImageThumbPath(String str) {
        return AS3_SERVER_IMAGE_BASE_THUMB_URL + str;
    }

    public static int getImageWidthByImageNum(int i) {
        int screenWidth = ScaleUtil.getScreenWidth() / 5;
        if (screenWidth > 240) {
            screenWidth = 240;
        }
        if (i == 0) {
            return 0;
        }
        return i == 1 ? screenWidth * 3 : (i == 2 || i == 4) ? (int) (((double) screenWidth) * 1.5d) : screenWidth;
    }

    public void uploadImage(final File file, final String str) {
        ExecutorService executorService = this.executorService;
        if (executorService != null) {
            executorService.execute(new Runnable() { // from class: com.elex.chatservice.view.allianceshare.util.AllianceShareManager.2
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        if (AllianceShareManager.this.transferUtility != null) {
                            AllianceShareManager.this.transferUtility.upload(AllianceShareManager.BUCKET_NAME, str, file);
                        }
                    } catch (OutOfMemoryError e) {
                        e.printStackTrace();
                    }
                }
            });
        }
    }

    public boolean isAllianceShareInfoExist(String str) {
        Map<String, AllianceShareInfo> map = this.allianceShareDataMap;
        return map != null && map.containsKey(str);
    }

    public static void adjustGridViewSize(GridView gridView, int i) {
        if (gridView == null) {
            return;
        }
        int imageWidthByImageNum = getImageWidthByImageNum(i);
        int gridColumNumByImageNum = getGridColumNumByImageNum(i);
        int gridRowNumByImageNum = getInstance().getGridRowNumByImageNum(i);
        if (imageWidthByImageNum == 0 || gridColumNumByImageNum == 0 || gridRowNumByImageNum == 0) {
            gridView.setVisibility(8);
            return;
        }
        gridView.setColumnWidth(imageWidthByImageNum);
        gridView.setNumColumns(gridColumNumByImageNum);
        gridView.setVisibility(0);
        LinearLayout.LayoutParams layoutParams = (LinearLayout.LayoutParams) gridView.getLayoutParams();
        int iDip2px = (imageWidthByImageNum * gridColumNumByImageNum) + ((gridColumNumByImageNum - 1) * ScaleUtil.dip2px(5.0f));
        int iDip2px2 = (imageWidthByImageNum * gridRowNumByImageNum) + ((gridRowNumByImageNum - 1) * ScaleUtil.dip2px(5.0f));
        layoutParams.width = iDip2px;
        layoutParams.height = iDip2px2;
        gridView.setLayoutParams(layoutParams);
    }
}
