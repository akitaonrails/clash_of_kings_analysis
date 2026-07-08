package com.elex.chatservice.model;

import android.net.Uri;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONArray;
import com.alibaba.fastjson.JSONObject;
import com.amazon.identity.auth.device.authorization.AuthorizationResponseParser;
import com.elex.chatservice.chatui.http.HttpManager;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.elex.chatservice.controller.ServiceInterface;
import com.elex.chatservice.emoj.EmojiManager;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.util.HeadPicUtil;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.downzip.DecompressZip;
import com.elex.chatservice.util.downzip.DownLoadEntity;
import com.elex.chatservice.view.ChatFragmentNew;
import com.elex.chatservice.view.emoj.DefaultEmojDatas;
import com.elex.chatservice.view.emoj.EmojGroupEntity;
import com.elex.chatservice.view.emoj.EmojIcon;
import com.elex.chatservice.view.emoj.GifEmojDatas;
import com.elex.timeline.manager.FirebaseManager;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.net.MalformedURLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CopyOnWriteArrayList;
import okhttp3.HttpUrl;
import okhttp3.Request;
import okhttp3.RequestBody;
import okhttp3.Response;
import org.apache.commons.lang3.StringUtils;
import org.apache.http.message.BasicNameValuePair;
import org.apache.http.params.BasicHttpParams;
import org.apache.http.params.HttpConnectionParams;
import sfs2x.client.requests.ChangeRoomCapacityRequest;

/* JADX INFO: loaded from: classes3.dex */
public class EmojSubscribeManager {
    private static final String EMOJ_PREFIX = "sub_em_";
    private static final String EMOJ_SUB_URL = "https://cok-chat-cdn-service.elex-tech.net/player/expressionlist";
    public static final String GROUP_PREFIX = "group_";
    private static final String GROUP_TAB_PREFIX = "group_tab_";
    private static EmojSubscribeManager mInstance;
    private List<String> emojSortList = new CopyOnWriteArrayList();
    private Map<String, EmojGroupEntity> subableEmojMap;
    private Map<String, SubedEmojEntity> subedEmojMap;

    public static EmojSubscribeManager getInstance() {
        if (mInstance == null) {
            synchronized (EmojSubscribeManager.class) {
                if (mInstance == null) {
                    mInstance = new EmojSubscribeManager();
                }
            }
        }
        return mInstance;
    }

    private EmojSubscribeManager() {
        this.subableEmojMap = null;
        this.subedEmojMap = null;
        this.subableEmojMap = new HashMap();
        this.subedEmojMap = new HashMap();
    }

    public List<EmojGroupEntity> getSubableEmojList() {
        ArrayList arrayList = new ArrayList();
        Map<String, EmojGroupEntity> map = this.subableEmojMap;
        if (map != null) {
            Iterator<String> it = map.keySet().iterator();
            while (it.hasNext()) {
                arrayList.add(this.subableEmojMap.get(it.next()));
            }
        }
        return arrayList;
    }

    public List<EmojGroupEntity> getAviliableSubedEmojList() {
        EmojGroupEntity emojGroupEntity;
        DownLoadEntity downLoadEntity;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        ArrayList arrayList = new ArrayList();
        Map<String, SubedEmojEntity> map = this.subedEmojMap;
        if (map != null && this.subableEmojMap != null) {
            for (String str : map.keySet()) {
                if (StringUtils.isNotEmpty(str) && this.subableEmojMap.containsKey(str) && (emojGroupEntity = this.subableEmojMap.get(str)) != null && (downLoadEntity = emojGroupEntity.getDownLoadEntity()) != null && downLoadEntity.getStatus() == DownLoadEntity.Status.FINISHED) {
                    arrayList.add(emojGroupEntity);
                }
            }
        }
        return arrayList;
    }

    public List<EmojGroupEntity> getAviliableUnsubedEmojList() {
        ArrayList arrayList = new ArrayList();
        Map<String, EmojGroupEntity> map = this.subableEmojMap;
        if (map != null) {
            for (String str : map.keySet()) {
                if (this.subedEmojMap.get(str) == null) {
                    arrayList.add(this.subableEmojMap.get(str));
                }
            }
        }
        return arrayList;
    }

    public Map<String, EmojGroupEntity> getSubableEmojMap() {
        return this.subableEmojMap;
    }

    public synchronized void addSubableEmoj(String str, String str2, String str3, String str4, List<EmojIcon> list) {
        if (this.subableEmojMap != null && !StringUtils.isEmpty(str) && !this.subableEmojMap.containsKey(str)) {
            this.subableEmojMap.put(str, new EmojGroupEntity(str, str2, str4, str3, list));
        }
    }

    public synchronized void addSubableEmojGroup(EmojGroupEntity emojGroupEntity) {
        if (emojGroupEntity != null) {
            if (!StringUtils.isEmpty(emojGroupEntity.getGroupId()) && !this.subableEmojMap.containsKey(emojGroupEntity.getGroupId())) {
                this.subableEmojMap.put(emojGroupEntity.getGroupId(), emojGroupEntity);
            }
        }
    }

    public List<SubedEmojEntity> getSubedEmojList() {
        ArrayList arrayList = new ArrayList();
        Map<String, SubedEmojEntity> map = this.subedEmojMap;
        if (map != null) {
            Iterator<String> it = map.keySet().iterator();
            while (it.hasNext()) {
                arrayList.add(this.subedEmojMap.get(it.next()));
            }
        }
        return arrayList;
    }

    /* JADX INFO: Access modifiers changed from: private */
    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Unsupported multi-entry loop pattern (BACK_EDGE: B:62:0x0189 -> B:71:0x018d). Please report as a decompilation issue!!! */
    public void beginDownload(DownLoadEntity downLoadEntity, String str, long j) throws Throwable {
        Throwable th;
        RandomAccessFile randomAccessFile;
        InputStream inputStreamByteStream;
        RandomAccessFile randomAccessFile2;
        String str2;
        if (downLoadEntity == null || StringUtils.isEmpty(str)) {
            return;
        }
        long j2 = 0;
        if (j <= 0) {
            return;
        }
        String url = downLoadEntity.getUrl();
        Request requestBuild = new Request.Builder().get().url(HttpUrl.parse(url).newBuilder().build()).build();
        Object obj = null;
        RandomAccessFile randomAccessFile3 = null;
        RandomAccessFile randomAccessFile4 = null;
        obj = null;
        try {
            try {
                try {
                    String str3 = str + url.substring(url.lastIndexOf("/") + 1);
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "fileName", str3);
                    File file = new File(str3);
                    file.exists();
                    inputStreamByteStream = HttpManager.getInstance().getHttpClient().newCall(requestBuild).execute().body().byteStream();
                    randomAccessFile2 = new RandomAccessFile(file, "rw");
                } catch (Throwable th2) {
                    th = th2;
                    randomAccessFile = obj;
                }
            } catch (MalformedURLException e) {
                e = e;
            } catch (IOException e2) {
                e = e2;
            }
            try {
                randomAccessFile2.seek(0L);
                byte[] bArr = new byte[1024];
                while (true) {
                    int i = inputStreamByteStream.read(bArr);
                    if (i == -1) {
                        break;
                    }
                    randomAccessFile2.write(bArr, 0, i);
                    j2 += (long) i;
                }
                Object obj2 = bArr;
                if (j2 == j) {
                    downLoadEntity.setDownloadPercent(100);
                    downLoadEntity.setStatus(DownLoadEntity.Status.FINISHED);
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "download complete!");
                    String groupId = downLoadEntity.getGroupId();
                    File localDirectory = DBHelper.getLocalDirectory(ChatServiceController.hostActivity, "common_pic");
                    String str4 = GROUP_PREFIX + groupId;
                    StringBuilder sb = new StringBuilder();
                    String path = localDirectory.getPath();
                    sb.append(path);
                    sb.append("/");
                    sb.append(str4);
                    sb.append(".zip");
                    String string = sb.toString();
                    File file2 = new File(string);
                    try {
                        try {
                            path = "zipName";
                            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "zipName", string);
                            new DecompressZip(file2.getPath(), localDirectory.getPath() + File.separator).unzip();
                            Map<String, EmojGroupEntity> subableEmojMap = getInstance().getSubableEmojMap();
                            str2 = path;
                            if (subableEmojMap != null) {
                                str2 = path;
                                if (subableEmojMap.containsKey(groupId)) {
                                    EmojGroupEntity emojGroupEntity = subableEmojMap.get(groupId);
                                    if (emojGroupEntity != null) {
                                        emojGroupEntity.setDownLoadEntity(true);
                                        if (ChatServiceController.getChatFragment() != null) {
                                            ChatServiceController.getChatFragment().onEmojPanelChanged();
                                        } else {
                                            ChatFragmentNew.emojPanelChanged = true;
                                        }
                                    }
                                    EmojiManager.getInstance().reinstall();
                                    str2 = path;
                                }
                            }
                        } finally {
                            file2.delete();
                        }
                    } catch (Exception e3) {
                        e3.printStackTrace();
                        str2 = path;
                    } catch (OutOfMemoryError e4) {
                        e4.printStackTrace();
                        str2 = path;
                    }
                }
                randomAccessFile2.close();
                obj = obj2;
            } catch (MalformedURLException e5) {
                e = e5;
                randomAccessFile3 = randomAccessFile2;
                e.printStackTrace();
                obj = randomAccessFile3;
                if (randomAccessFile3 != null) {
                    randomAccessFile3.close();
                    obj = randomAccessFile3;
                }
            } catch (IOException e6) {
                e = e6;
                randomAccessFile4 = randomAccessFile2;
                e.printStackTrace();
                obj = randomAccessFile4;
                if (randomAccessFile4 != null) {
                    randomAccessFile4.close();
                    obj = randomAccessFile4;
                }
            } catch (Throwable th3) {
                th = th3;
                randomAccessFile = randomAccessFile2;
                if (randomAccessFile == 0) {
                    throw th;
                }
                try {
                    randomAccessFile.close();
                    throw th;
                } catch (Exception e7) {
                    e7.printStackTrace();
                    throw th;
                }
            }
        } catch (Exception e8) {
            e8.printStackTrace();
            obj = obj;
        }
    }

    /* JADX WARN: Type inference failed for: r0v2, types: [com.elex.chatservice.model.EmojSubscribeManager$1] */
    public void downEmojGroupResource(final DownLoadEntity downLoadEntity) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        if (downLoadEntity == null) {
            return;
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "url", downLoadEntity.getUrl());
        new Thread() { // from class: com.elex.chatservice.model.EmojSubscribeManager.1
            @Override // java.lang.Thread, java.lang.Runnable
            public void run() {
                try {
                    long jContentLength = HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().get().url(HttpUrl.parse(downLoadEntity.getUrl()).newBuilder().build()).build()).execute().body().get$contentLength();
                    LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "fileLength", Long.valueOf(jContentLength));
                    downLoadEntity.setStatus(DownLoadEntity.Status.DOWNLOADING);
                    if (ChatServiceController.hostActivity != null) {
                        String localDirectoryPath = DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "common_pic");
                        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "downloadPath", localDirectoryPath);
                        EmojSubscribeManager.this.beginDownload(downLoadEntity, localDirectoryPath, jContentLength);
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }.start();
    }

    public EmojGroupEntity getEmojGroupEntity(String str) {
        Map<String, EmojGroupEntity> map = this.subableEmojMap;
        if (map == null || !map.containsKey(str)) {
            return null;
        }
        return this.subableEmojMap.get(str);
    }

    public Map<String, SubedEmojEntity> getSubedEmojMap() {
        return this.subedEmojMap;
    }

    public synchronized void addSubedEmojEntity(String str, long j) {
        if (this.subedEmojMap != null && !StringUtils.isEmpty(str) && !this.subedEmojMap.containsKey(str)) {
            this.subedEmojMap.put(str, new SubedEmojEntity(str, j));
        }
    }

    public synchronized void addSubedEmojEntity(SubedEmojEntity subedEmojEntity) {
        if (this.subedEmojMap != null && !StringUtils.isEmpty(subedEmojEntity.getGroupId()) && !this.subedEmojMap.containsKey(subedEmojEntity.getGroupId())) {
            this.subedEmojMap.put(subedEmojEntity.getGroupId(), subedEmojEntity);
        }
    }

    public synchronized void setEmojGroupDownLoadEntity() {
        Map<String, SubedEmojEntity> map;
        EmojGroupEntity emojGroupEntity;
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        Map<String, EmojGroupEntity> map2 = this.subableEmojMap;
        if (map2 != null && map2.size() > 0) {
            Map<String, SubedEmojEntity> map3 = this.subedEmojMap;
            if (map3 != null && map3.size() > 0) {
                for (String str : this.subedEmojMap.keySet()) {
                    if (StringUtils.isNotEmpty(str) && this.subableEmojMap.containsKey(str) && (emojGroupEntity = this.subableEmojMap.get(str)) != null) {
                        emojGroupEntity.setDownLoadEntity(true);
                    }
                }
            }
            Map<String, EmojGroupEntity> map4 = this.subableEmojMap;
            if (map4 != null && map4.size() > 0 && this.subableEmojMap.values() != null) {
                for (EmojGroupEntity emojGroupEntity2 : this.subableEmojMap.values()) {
                    if (emojGroupEntity2 != null && ((map = this.subedEmojMap) == null || !map.containsKey(emojGroupEntity2.getGroupId()))) {
                        emojGroupEntity2.setDownLoadEntity(false);
                    }
                }
            }
        }
    }

    public static String getSubedEmojPicLocalPath(String str, String str2, boolean z) {
        String str3 = DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "common_pic/" + str) + str2;
        if (z) {
            if (str2.endsWith(".gif")) {
                return str3;
            }
            return str3 + ".gif";
        }
        if (str2.endsWith(".png")) {
            return str3;
        }
        return str3 + ".png";
    }

    public static String getEmojCommonPicLocalPath(String str, String str2, boolean z) {
        String str3 = DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "common_pic/" + str) + "cache_" + HeadPicUtil.MD5.getMD5Str(str2);
        if (z) {
            if (str2.endsWith(".gif")) {
                return str3;
            }
            return str3 + ".gif";
        }
        if (str2.endsWith(".png")) {
            return str3;
        }
        return str3 + ".png";
    }

    public static File getEmojGroupLocalDirectory(String str) {
        String str2 = GROUP_PREFIX + str;
        return DBHelper.getLocalDirectory(ChatServiceController.hostActivity, "common_pic/" + str2);
    }

    public static String getEmojLocalFullName(String str, String str2) {
        return EMOJ_PREFIX + str + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + str2;
    }

    public static String getEmojLocalPath(String str, String str2, boolean z) {
        return getEmojCommonPicLocalPath(GROUP_PREFIX + str, EMOJ_PREFIX + str + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + str2, z);
    }

    public static String getSubedEmojLocalPath(String str, String str2, boolean z) {
        return getSubedEmojPicLocalPath(GROUP_PREFIX + str, EMOJ_PREFIX + str + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + str2, z);
    }

    public static String getEmojTabLocalPath(String str) {
        return getSubedEmojPicLocalPath(GROUP_PREFIX + str, GROUP_TAB_PREFIX + str, false);
    }

    public static boolean isEmojGroupExist(String str) {
        return ImageUtil.isFileExist(getSubedEmojPicLocalPath(GROUP_PREFIX + str, GROUP_TAB_PREFIX + str, false));
    }

    public static String getEmojCDNPath(String str, String str2, boolean z) {
        StringBuilder sb;
        String str3;
        if (z) {
            sb = new StringBuilder(EMOJ_PREFIX);
            sb.append(str);
            sb.append(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
            sb.append(str2);
            str3 = ".gif";
        } else {
            sb = new StringBuilder(EMOJ_PREFIX);
            sb.append(str);
            sb.append(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
            sb.append(str2);
            str3 = ".png";
        }
        sb.append(str3);
        return ConfigManager.getCDNUrl(GROUP_PREFIX + str, sb.toString());
    }

    public static String getEmojZipCDNPath(String str) {
        return ConfigManager.getCDNUrl(GROUP_PREFIX + str, GROUP_PREFIX + str + ".zip");
    }

    public static String getEmojZipCDNPath(String str, String str2) {
        return ConfigManager.getCDNUrl(str2, GROUP_PREFIX + str, GROUP_PREFIX + str + ".zip");
    }

    public static String getEmojTabCDNPath(String str) {
        return ConfigManager.getCDNUrl(GROUP_PREFIX + str, GROUP_TAB_PREFIX + str + ".png");
    }

    public static String getEmojTabCDNPath(String str, String str2) {
        return ConfigManager.getCDNUrl(str2, GROUP_PREFIX + str, GROUP_TAB_PREFIX + str + ".png");
    }

    public void downGroupEmoj(String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "groupId", str);
    }

    public void subscribeGroupEmoj(String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, FirebaseAnalytics.Param.PRICE, str);
        Boolean bool = (Boolean) JniController.getInstance().excuteJNIMethod("subscribExpression", new Object[]{str});
        if (bool.booleanValue()) {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "isSucess", bool);
            ServiceInterface.exitChatActivityFrom2dx(true);
        }
    }

    public String getExpressionPrice(String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "packageId", str);
        return (String) JniController.getInstance().excuteJNIMethod("getExpressionPrice", new Object[]{str});
    }

    public void unsubscribeGroupEmoj(String str) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "groupId", str);
    }

    public void getEmojSubData() {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
        new Thread(new Runnable() { // from class: com.elex.chatservice.model.EmojSubscribeManager.2
            @Override // java.lang.Runnable
            public void run() {
                EmojSubscribeManager.this.getEmojSubDataByHttp();
            }
        }).start();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void getEmojSubDataByHttp() {
        Response responseExecute;
        Map<String, SubedEmojEntity> map;
        try {
            Map<String, EmojGroupEntity> map2 = this.subableEmojMap;
            if (map2 != null) {
                map2.clear();
            }
            Map<String, SubedEmojEntity> map3 = this.subedEmojMap;
            if (map3 != null) {
                map3.clear();
            }
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, new Object[0]);
            BasicHttpParams basicHttpParams = new BasicHttpParams();
            HttpConnectionParams.setConnectionTimeout(basicHttpParams, 20000);
            HttpConnectionParams.setSoTimeout(basicHttpParams, 20000);
            ArrayList arrayList = new ArrayList();
            String currentUserId = UserManager.getInstance().getCurrentUserId();
            BasicNameValuePair basicNameValuePair = new BasicNameValuePair("uid", currentUserId);
            BasicNameValuePair basicNameValuePair2 = new BasicNameValuePair("appid", FirebaseManager.APP_ID);
            String string = Long.toString(System.currentTimeMillis());
            BasicNameValuePair basicNameValuePair3 = new BasicNameValuePair("t", string);
            StringBuilder sb = new StringBuilder();
            try {
                sb.append(HeadPicUtil.MD5.stringMD5(string.substring(0, 3)));
                sb.append(HeadPicUtil.MD5.stringMD5(string.substring(string.length() - 3, string.length())));
                String strStringMD5 = HeadPicUtil.MD5.stringMD5(FirebaseManager.APP_ID + currentUserId + HeadPicUtil.MD5.stringMD5(sb.toString()));
                BasicNameValuePair basicNameValuePair4 = new BasicNameValuePair(ChangeRoomCapacityRequest.KEY_SPEC_SIZE, strStringMD5);
                arrayList.add(basicNameValuePair);
                arrayList.add(basicNameValuePair2);
                arrayList.add(basicNameValuePair3);
                arrayList.add(basicNameValuePair4);
                responseExecute = HttpManager.getInstance().getHttpClient().newCall(new Request.Builder().url(new Uri.Builder().encodedPath(URLManager.getInstance().getFuncURL(URLManager.EMOJ_SUB_URL_PATH, EMOJ_SUB_URL)).appendQueryParameter("uid", currentUserId).appendQueryParameter("appid", FirebaseManager.APP_ID).appendQueryParameter("t", string).appendQueryParameter(ChangeRoomCapacityRequest.KEY_SPEC_SIZE, strStringMD5).toString()).post(RequestBody.create(HttpManager.JSON, "")).build()).execute();
            } catch (Exception e) {
                e = e;
            }
            try {
            } catch (Exception e2) {
                e = e2;
                e.printStackTrace();
            }
        } catch (Exception e3) {
            e = e3;
        }
        if (!responseExecute.isSuccessful()) {
            throw new IOException("Unexpected code " + responseExecute);
        }
        String strString = responseExecute.body().string();
        JSONObject object = JSON.parseObject(strString);
        if (object != null && object.containsKey(AuthorizationResponseParser.CODE) && object.getIntValue(AuthorizationResponseParser.CODE) == 1 && object.containsKey("data")) {
            JSONObject jSONObject = object.getJSONObject("data");
            if (jSONObject.containsKey("list")) {
                JSONArray jSONArray = jSONObject.getJSONArray("list");
                for (int i = 0; i < jSONArray.size(); i++) {
                    EmojGroupEntity emojGroupEntity = (EmojGroupEntity) jSONArray.getObject(i, EmojGroupEntity.class);
                    if (emojGroupEntity != null) {
                        emojGroupEntity.setGroupId();
                        addSubableEmojGroup(emojGroupEntity);
                    }
                }
            }
            if (jSONObject.containsKey("mine")) {
                JSONArray jSONArray2 = jSONObject.getJSONArray("mine");
                if (jSONArray2.size() <= 0 && (map = this.subedEmojMap) != null) {
                    map.clear();
                }
                for (int i2 = 0; i2 < jSONArray2.size(); i2++) {
                    SubedEmojEntity subedEmojEntity = (SubedEmojEntity) jSONArray2.getObject(i2, SubedEmojEntity.class);
                    if (subedEmojEntity != null) {
                        addSubedEmojEntity(subedEmojEntity);
                    }
                }
            } else {
                Map<String, SubedEmojEntity> map4 = this.subedEmojMap;
                if (map4 != null) {
                    map4.clear();
                }
            }
            getInstance().setEmojGroupDownLoadEntity();
        }
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_DEBUG, "responseStr", strString);
        EmojiManager.getInstance().reinstall();
        e.printStackTrace();
        EmojiManager.getInstance().reinstall();
    }

    public void getEmojSubDataByConfig(String str) {
        Map<String, SubedEmojEntity> map;
        JSONObject object = JSON.parseObject(str);
        if (object.containsKey("list")) {
            JSONArray jSONArray = object.getJSONArray("list");
            this.emojSortList.clear();
            for (int i = 0; i < jSONArray.size(); i++) {
                EmojGroupEntity emojGroupEntity = (EmojGroupEntity) jSONArray.getObject(i, EmojGroupEntity.class);
                if (emojGroupEntity != null) {
                    emojGroupEntity.setGroupId();
                    this.emojSortList.add(emojGroupEntity.getGroupId());
                    if (Integer.parseInt(emojGroupEntity.getGroupId()) >= 1000) {
                        addSubableEmojGroup(emojGroupEntity);
                    }
                }
            }
        }
        if (object.containsKey("mine")) {
            JSONArray jSONArray2 = object.getJSONArray("mine");
            if (jSONArray2.size() <= 0 && (map = this.subedEmojMap) != null) {
                map.clear();
            }
            for (int i2 = 0; i2 < jSONArray2.size(); i2++) {
                SubedEmojEntity subedEmojEntity = (SubedEmojEntity) jSONArray2.getObject(i2, SubedEmojEntity.class);
                if (subedEmojEntity != null) {
                    addSubedEmojEntity(subedEmojEntity);
                }
            }
        } else {
            Map<String, SubedEmojEntity> map2 = this.subedEmojMap;
            if (map2 != null) {
                map2.clear();
            }
        }
        if (this.emojSortList.size() == 0) {
            this.emojSortList.add("200");
            this.emojSortList.add(DefaultEmojDatas.DEFAULT_EMOJ_GROUP_ID);
        }
        getInstance().setEmojGroupDownLoadEntity();
    }

    public List<String> getEmojSortList() {
        return this.emojSortList;
    }

    public EmojIcon getEmojIcon(String str, String str2) {
        EmojGroupEntity emojGroupEntity;
        if (!StringUtils.isEmpty(str) && !StringUtils.isEmpty(str2)) {
            if (str.equals(DefaultEmojDatas.DEFAULT_EMOJ_GROUP_ID)) {
                return DefaultEmojDatas.getEmoj(str, str2);
            }
            if (str.equals(GifEmojDatas.GIF_EMOJ_GROUP_ID)) {
                return GifEmojDatas.getEmoj(str, str2);
            }
            Map<String, EmojGroupEntity> map = this.subableEmojMap;
            if (map != null && map.containsKey(str) && (emojGroupEntity = this.subableEmojMap.get(str)) != null && emojGroupEntity.getDetails() != null) {
                for (EmojIcon emojIcon : emojGroupEntity.getDetails()) {
                    if (emojIcon != null && emojIcon.getId().equals(str2)) {
                        return emojIcon;
                    }
                }
            }
        }
        return null;
    }

    public static void release() {
        Map<String, SubedEmojEntity> map;
        EmojSubscribeManager emojSubscribeManager = mInstance;
        if (emojSubscribeManager == null || (map = emojSubscribeManager.subedEmojMap) == null) {
            return;
        }
        map.clear();
    }
}
