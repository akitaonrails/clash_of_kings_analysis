package com.elex.optc.log;

import android.content.Context;
import android.os.Build;
import android.text.TextUtils;
import com.elex.optc.log.http.OkHttpUtils;
import com.elex.optc.log.http.callback.ElexCallback;
import com.google.android.gms.analytics.ecommerce.ProductAction;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.Gson;
import com.google.gson.reflect.TypeToken;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.json.JSONException;
import org.json.JSONObject;
import org.slf4j.Marker;

/* JADX INFO: loaded from: classes3.dex */
public class OPTCLogInstance {
    private static final String CHAT_SDK_VERSION = "1.0.0";
    private static final String SDK_VERSION = "1.0.0";
    public static final String TAG = "OPT.HTTP";
    private static final String TAG_INIT = "LogSDKInit";
    private static final String URL_BASE = "http://collect.service.cok.chat/collect";
    private static final String URL_EVENT = "http://collect.service.cok.chat/collect/tick";
    private static final String URL_EVENT_HISTORY = "http://collect.service.cok.chat/collect/history";
    private static volatile OPTCLogInstance instance = null;
    public static boolean useHttps = false;
    private final String SECRET = "u#sy25hQolKWKo9Z";
    private Context appContext;
    private String appId;
    boolean debugEnable;
    private int eventId;
    private boolean initSucess;
    private long initTime;
    private String serverId;
    private String userId;
    public static String URL_BASE_HTTPS = "https://collect.service.cok.chat/collect";
    private static final String URL_EVENT_HTTPS = URL_BASE_HTTPS + "/tick";
    private static final String URL_EVENT_HISTORY_HTTPS = URL_BASE_HTTPS + "/history";

    private OPTCLogInstance() {
    }

    public static OPTCLogInstance getInstance() {
        if (instance == null) {
            synchronized (OPTCLogInstance.class) {
                if (instance == null) {
                    instance = new OPTCLogInstance();
                }
            }
        }
        return instance;
    }

    public void init(Context context, String str, String str2, String str3) {
        if (context == null) {
            LogUtil.e("OPT.HTTP", "init fail  context is null");
            return;
        }
        if (TextUtils.isEmpty(str)) {
            LogUtil.e("OPT.HTTP", "init fail  appid is null");
            return;
        }
        if (str2 == null) {
            LogUtil.e("OPT.HTTP", "init fail  userid is null");
            return;
        }
        if (str3 == null) {
            LogUtil.e("OPT.HTTP", "init fail  serverId is null");
            return;
        }
        this.appContext = context;
        this.appId = str;
        this.userId = str2;
        this.serverId = str3;
        this.initTime = System.currentTimeMillis() / 1000;
        SharePrefrenceUtil.putString(this.appContext, getHistoryFileName(), new Gson().toJson(new HistoryBaseInfo(str, str2, str3, (BaseInfo) new Gson().fromJson(getHistoryBaseInfo(), BaseInfo.class))));
        LogUtil.d("OPT.HTTP", "instance init");
        initEvent(null);
    }

    public void destory() {
        LogUtil.d("OPT.HTTP", "instance destory");
        if (!FileUtil.exists(getHistoryFileName())) {
            SharePrefrenceUtil.remove(this.appContext, getHistoryFileName());
        }
        instance = null;
    }

    public void setDebugEnable(boolean z) {
        this.debugEnable = z;
    }

    public void event(String str) {
        event(str, null, ReportLogLevel.INFO);
    }

    public void event(String str, Map<String, String> map) {
        event(str, map, ReportLogLevel.INFO);
    }

    public void event(String str, Map<String, String> map, ReportLogLevel reportLogLevel) {
        LogUtil.d("OPT.HTTP", "event thread : " + Thread.currentThread().getName());
        final long jCurrentTimeMillis = System.currentTimeMillis() / 1000;
        final EventInfo eventInfo = new EventInfo(getEventId(), str, jCurrentTimeMillis, reportLogLevel.getValue(), map);
        if (this.initSucess) {
            try {
                FileUtil.writeFile(this.appContext, getCurrentFileName(jCurrentTimeMillis, eventInfo.eventId), new Gson().toJson(eventInfo), false);
            } catch (Exception unused) {
            }
            post(eventInfo.eventId, str, map, reportLogLevel, jCurrentTimeMillis, new ElexCallback() { // from class: com.elex.optc.log.OPTCLogInstance.1
                @Override // com.elex.optc.log.http.callback.ElexCallback
                public void onSuccess() {
                    FileUtil.delete(FileUtil.getFilePath(OPTCLogInstance.this.appContext, OPTCLogInstance.this.getCurrentFileName(jCurrentTimeMillis, eventInfo.eventId)));
                    LogUtil.d("OPT.HTTP", "event success");
                    LogUtil.d("OPT.HTTP", "event success thread : " + Thread.currentThread().getName());
                }

                @Override // com.elex.optc.log.http.callback.ElexCallback
                public void onFailed() {
                    FileUtil.writeFile(OPTCLogInstance.this.appContext, OPTCLogInstance.this.getHistoryFileName(), new Gson().toJson(eventInfo) + ",", true);
                    FileUtil.delete(FileUtil.getFilePath(OPTCLogInstance.this.appContext, OPTCLogInstance.this.getCurrentFileName(jCurrentTimeMillis, eventInfo.eventId)));
                    LogUtil.d("OPT.HTTP", "event onFailed");
                }
            });
        } else {
            if (Utils.isNetworkConnected(this.appContext)) {
                initEvent(eventInfo);
                return;
            }
            try {
                FileUtil.writeFile(this.appContext, getHistoryFileName(), new Gson().toJson(eventInfo) + ",", true);
                LogUtil.e("OPT.HTTP", "event init fail savelocal");
            } catch (Exception unused2) {
            }
        }
    }

    private void post(int i, String str, Map<String, String> map, ReportLogLevel reportLogLevel, long j, ElexCallback elexCallback) {
        String str2;
        if (map == null) {
            map = new HashMap<>();
        }
        if (useHttps) {
            str2 = URL_EVENT_HTTPS;
        } else {
            str2 = URL_EVENT;
        }
        OkHttpUtils.post().url(str2).addParams("requestId", String.valueOf(i)).addParams("appId", this.appId).addParams("uid", this.userId).addParams("event", str).addParams("sendTime", String.valueOf(j)).addParams("sig", getSign(this.appId, String.valueOf(j))).addParams(FirebaseAnalytics.Param.LEVEL, String.valueOf(reportLogLevel.getValue())).addParams(ProductAction.ACTION_DETAIL, new Gson().toJson(map)).addParams("eventId", String.valueOf(i)).build().execute(elexCallback);
    }

    private void postHistory(List<EventInfo> list, HistoryBaseInfo historyBaseInfo, ElexCallback elexCallback) {
        String str;
        long jCurrentTimeMillis = System.currentTimeMillis() / 1000;
        if (useHttps) {
            str = URL_EVENT_HISTORY_HTTPS;
        } else {
            str = URL_EVENT_HISTORY;
        }
        OkHttpUtils.post().url(str).addParams("requestId", "1").addParams("appId", historyBaseInfo.appId).addParams("uid", historyBaseInfo.uid).addParams("sendTime", String.valueOf(jCurrentTimeMillis)).addParams("serverId", historyBaseInfo.serverId).addParams("sig", getSign(historyBaseInfo.appId, String.valueOf(jCurrentTimeMillis))).addParams("info", new Gson().toJson(historyBaseInfo.info)).addParams("events", new Gson().toJson(list)).build().execute(elexCallback);
    }

    private synchronized void initEvent(final EventInfo eventInfo) {
        if (this.initSucess) {
            return;
        }
        post(0, TAG_INIT, getDetail(), ReportLogLevel.INFO, this.initTime, new ElexCallback() { // from class: com.elex.optc.log.OPTCLogInstance.2
            @Override // com.elex.optc.log.http.callback.ElexCallback
            public void onSuccess() {
                OPTCLogInstance.this.initSucess = true;
                OPTCLogInstance.this.eventHistory();
                EventInfo eventInfo2 = eventInfo;
                if (eventInfo2 == null) {
                    return;
                }
                OPTCLogInstance.this.event(eventInfo2.event, eventInfo.detail, ReportLogLevel.get(eventInfo.reportLevel));
            }

            @Override // com.elex.optc.log.http.callback.ElexCallback
            public void onFailed() {
                if (eventInfo == null) {
                    return;
                }
                FileUtil.writeFile(OPTCLogInstance.this.appContext, OPTCLogInstance.this.getHistoryFileName(), new Gson().toJson(eventInfo) + ",", true);
                LogUtil.e("OPT.HTTP", "event init fail savelocal  initEvent fail again");
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void eventHistory() {
        ArrayList<String> files;
        List<EventInfo> list;
        try {
            files = FileUtil.getFiles(FileUtil.getFileRootPath(this.appContext).getPath(), "log");
        } catch (Exception e) {
            e.printStackTrace();
            LogUtil.e("OPT.HTTP", "eventHistory e : " + e.getMessage());
            files = null;
        }
        if (files == null || files.size() == 0) {
            return;
        }
        for (final String str : files) {
            final File file = new File(str);
            LogUtil.d("OPT.HTTP", "eventHistory read File " + file.getPath());
            String file2 = FileUtil.readFile(this.appContext, str);
            if (TextUtils.isEmpty(file2)) {
                LogUtil.d("OPT.HTTP", "eventHistory 文件为空 del");
                FileUtil.delete(file);
                SharePrefrenceUtil.remove(this.appContext, file.getName());
                return;
            }
            String strSubstring = file2.substring(0, file2.length() - 1);
            LogUtil.d("OPT.HTTP", "eventHistory read File content : " + file.getPath());
            try {
                list = (List) new Gson().fromJson("[" + strSubstring + "]", new TypeToken<List<EventInfo>>() { // from class: com.elex.optc.log.OPTCLogInstance.3
                }.getType());
            } catch (Exception unused) {
                list = null;
            }
            if (list == null) {
                return;
            }
            HistoryBaseInfo historyBaseInfo = (HistoryBaseInfo) new Gson().fromJson(SharePrefrenceUtil.getString(this.appContext, file.getName(), ""), HistoryBaseInfo.class);
            if (historyBaseInfo == null) {
                LogUtil.e("OPT.HTTP", "eventHistory historyBaseInfo == null drop");
                FileUtil.delete(str);
                SharePrefrenceUtil.remove(this.appContext, file.getName());
                return;
            }
            postHistory(list, historyBaseInfo, new ElexCallback() { // from class: com.elex.optc.log.OPTCLogInstance.4
                @Override // com.elex.optc.log.http.callback.ElexCallback
                public void onSuccess() {
                    FileUtil.delete(str);
                    SharePrefrenceUtil.remove(OPTCLogInstance.this.appContext, file.getName());
                    LogUtil.d("OPT.HTTP", "eventHistory onSuccess file delete : " + str);
                }

                @Override // com.elex.optc.log.http.callback.ElexCallback
                public void onFailed() {
                    LogUtil.d("OPT.HTTP", "eventHistory onFailed");
                }
            });
        }
    }

    private String getSign(String str, String str2) {
        return Utils.getMD5Hex(str2 + "u#sy25hQolKWKo9Z" + str2 + str + str2 + "u#sy25hQolKWKo9Z").toLowerCase();
    }

    private Map<String, String> getDetail() {
        HashMap map = new HashMap();
        map.put("logSdkVer", "1.0.0");
        map.put("chatSdkVer", "1.0.0");
        map.put("appId", this.appId);
        map.put("appBundleId", this.appContext.getPackageName());
        StringBuilder sb = new StringBuilder();
        Context context = this.appContext;
        sb.append(Utils.getVersionName(context, context.getPackageName()));
        sb.append("");
        map.put("appVer", sb.toString());
        StringBuilder sb2 = new StringBuilder();
        Context context2 = this.appContext;
        sb2.append(Utils.getVersionName(context2, context2.getPackageName()));
        sb2.append("");
        map.put("appBuildVer", sb2.toString());
        map.put("serverId", this.serverId);
        map.put("osType", "android");
        map.put("osVersion", Build.VERSION.RELEASE);
        map.put("systemLang", Locale.getDefault().getLanguage());
        map.put("systemArea", Locale.getDefault().getCountry());
        map.put("deviceType", Build.BRAND);
        map.put("deviceName", Build.MODEL);
        map.put("net", Utils.getAPNType(this.appContext) + "");
        StringBuilder sb3 = new StringBuilder("getDetail map : ");
        sb3.append(map.toString());
        LogUtil.d("OPT.HTTP", sb3.toString());
        return map;
    }

    private String getHistoryBaseInfo() {
        JSONObject jSONObject = new JSONObject();
        try {
            JSONObject jSONObjectPut = jSONObject.put("logSdkVer", "1.0.0").put("chatSdkVer", "1.0.0").put("appBundleId", this.appContext.getPackageName());
            Context context = this.appContext;
            JSONObject jSONObjectPut2 = jSONObjectPut.put("appVer", Utils.getVersionName(context, context.getPackageName()));
            StringBuilder sb = new StringBuilder();
            Context context2 = this.appContext;
            sb.append(Utils.getVersionName(context2, context2.getPackageName()));
            sb.append("");
            jSONObjectPut2.put("appBuildVer", sb.toString()).put("osType", "android").put("osVersion", Build.VERSION.RELEASE).put("systemLang", Locale.getDefault().getLanguage()).put("systemArea", Locale.getDefault().getCountry()).put("deviceType", Build.BRAND).put("deviceName", Build.DEVICE).put("net", Utils.getAPNType(this.appContext));
            LogUtil.d("OPT.HTTP", "getHistoryBaseInfo json : " + jSONObject.toString());
        } catch (JSONException e) {
            e.printStackTrace();
            LogUtil.e("OPT.HTTP", "getHistoryBaseInfo is error");
        }
        return jSONObject.toString();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String getHistoryFileName() {
        return Utils.getMD5Hex(this.initTime + "/" + this.appId + "/" + this.userId + "/" + this.serverId) + ".log";
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String getCurrentFileName(long j, int i) {
        return String.valueOf(j) + Marker.ANY_NON_NULL_MARKER + i;
    }

    public synchronized int getEventId() {
        int i;
        i = this.eventId;
        this.eventId = i + 1;
        return i;
    }
}
