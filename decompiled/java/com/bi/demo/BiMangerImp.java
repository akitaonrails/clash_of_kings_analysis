package com.bi.demo;

import android.content.Context;
import android.text.TextUtils;
import android.util.Log;
import com.bi.demo.bean.CacheDataEntity;
import com.bi.demo.bean.NormalDataEntity;
import com.bi.demo.db.DbManager;
import com.bi.demo.encrypt.ElexDataEncrypt;
import com.bi.demo.mode.Config;
import com.bi.demo.net.JsonUtils;
import com.bi.demo.net.NetManager;
import com.google.android.gms.ads.AdError;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.HashMap;
import java.util.Map;
import org.cocos2dx.lib.Cocos2dxEditBoxDialog;
import org.json.JSONObject;
import sfs2x.client.core.SFSEvent;

/* JADX INFO: loaded from: classes.dex */
class BiMangerImp {
    private static final String TAG = "BISDK.BiMangerImp";
    public static boolean biInit = false;

    BiMangerImp() {
    }

    private static HashMap<String, Object> getMap(HashMap<String, Object> eventMap) {
        if (eventMap == null) {
            try {
                eventMap = new HashMap<>();
            } catch (Exception e) {
                Log.e(TAG, e.getMessage(), e);
            }
        }
        Config.index++;
        eventMap.put(FirebaseAnalytics.Param.INDEX, String.valueOf(Config.index));
        eventMap.put("TempID", Config.TempID);
        eventMap.put("retryNum", "0");
        eventMap.put("sdkVersion", Config.sdkVersion);
        eventMap.put("sdkVersionName", Config.sdkVersionName);
        eventMap.put("localTime", String.valueOf(System.currentTimeMillis()));
        eventMap.put("adid", Config.channel);
        if (Config.debug) {
            eventMap.put("evn", Cocos2dxEditBoxDialog.TAG);
            eventMap.put("istest", "1");
        } else {
            eventMap.put("evn", "release");
        }
        long jCurrentTimeMillis = System.currentTimeMillis();
        if (jCurrentTimeMillis > Config.startTime.longValue()) {
            eventMap.put("Time", String.valueOf(jCurrentTimeMillis - Config.startTime.longValue()));
        }
        return eventMap;
    }

    private static HashMap<String, Object> getActionMap(String action, HashMap<String, Object> eventMap) {
        if (eventMap == null) {
            try {
                eventMap = new HashMap<>();
            } catch (Exception e) {
                Log.e(TAG, e.getMessage(), e);
                return eventMap;
            }
        }
        if ("Launch".equals(action)) {
            eventMap.put("apx_startTime", String.valueOf(Config.startTime));
            eventMap.put("systemInfo", Config.systemInfo);
        }
        return getMap(eventMap);
    }

    public static void putNormalDataEvent(Context context, String action, HashMap<String, Object> param) {
        if (context == null) {
            Log.d(TAG, "BISDK putNormalDataEvent context close");
            return;
        }
        if (!biInit) {
            Log.d(TAG, "BISDK putNormalDataEvent init fail");
        }
        if (!checkBlackOrwhiteSwitch(action)) {
            Log.d(TAG, "BISDK putNormalDataEvent switch close");
            return;
        }
        if (Config.debug) {
            Log.d(TAG, "BISDK putNormalDataEvent success begint action:" + action);
        }
        try {
            HashMap<String, Object> actionMap = getActionMap(action, param);
            NormalDataEntity normalDataEntity = new NormalDataEntity();
            normalDataEntity.setAction(action);
            normalDataEntity.setData(JsonUtils.getContentJson(action, actionMap));
            normalDataEntity.setRecordTime(String.valueOf(System.currentTimeMillis()));
            DbManager.getManager(context).putNormalData(normalDataEntity);
        } catch (Exception e) {
            Log.d(TAG, "BISDK putNormalDataEvent error:" + e.getMessage());
        }
        if (Config.debug) {
            Log.d(TAG, "BISDK putNormalDataEvent success end action:" + action);
        }
    }

    public static void putNormalDataEventString(Context context, String action, HashMap<String, String> param) {
        if (!biInit) {
            Log.d(TAG, "BISDK putNormalDataEventString init fail");
        }
        try {
            HashMap map = new HashMap();
            if (param != null) {
                for (Map.Entry<String, String> entry : param.entrySet()) {
                    map.put(entry.getKey(), entry.getValue());
                }
            }
            putNormalDataEvent(context, action, map);
        } catch (Exception e) {
            Log.e(TAG, e.getMessage(), e);
        }
    }

    private static void getInitSwitch() {
        Config.black_switch_array = null;
        Config.white_switch_array = null;
        new Thread(new Runnable() { // from class: com.bi.demo.BiMangerImp.1
            @Override // java.lang.Runnable
            public void run() throws Throwable {
                HashMap<String, String> map = new HashMap<>();
                map.put("prod", Config.prod);
                map.put("TempID", Config.TempID);
                String strInitSwitchPost = NetManager.getInstance().initSwitchPost(Config.url_switch, map);
                try {
                    JSONObject jSONObject = new JSONObject(strInitSwitchPost);
                    String string = jSONObject.has("ELEX_ACTION_BLACKLIST") ? jSONObject.getString("ELEX_ACTION_BLACKLIST") : "";
                    String string2 = jSONObject.has("ELEX_ACTION_WHITELIST") ? jSONObject.getString("ELEX_ACTION_WHITELIST") : "";
                    String string3 = jSONObject.has("ELEX_BI_UID_LOG") ? jSONObject.getString("ELEX_BI_UID_LOG") : "";
                    int i = 0;
                    boolean z = jSONObject.has("ELEX_BI_APP_LOG") ? jSONObject.getBoolean("ELEX_BI_APP_LOG") : false;
                    Boolean boolValueOf = Boolean.valueOf(z);
                    if (Config.debug) {
                        Log.d(BiMangerImp.TAG, "BISDK getInitSwitch result:" + strInitSwitchPost);
                    }
                    if (string != null && !"".equals(string)) {
                        if (Config.debug) {
                            Log.d(BiMangerImp.TAG, "BISDK getInitSwitch begin black_switch:" + string);
                        }
                        Config.black_switch_array = string.split("\\|");
                        if (Config.debug) {
                            Log.d(BiMangerImp.TAG, "BISDK getInitSwitch end black_switch:" + string);
                        }
                    }
                    if (string2 != null && !"".equals(string2)) {
                        Config.white_switch_array = string2.split("\\|");
                        if (Config.debug) {
                            Log.d(BiMangerImp.TAG, "BISDK getInitSwitch white_switch:" + string2);
                        }
                    }
                    if (string3 != null && !"".equals(string3)) {
                        String[] strArrSplit = string3.split("\\|");
                        int length = strArrSplit.length;
                        while (true) {
                            if (i >= length) {
                                break;
                            }
                            String str = strArrSplit[i];
                            if ("".equals(Config.uid) || !Config.uid.equals(str)) {
                                i++;
                            } else {
                                Config.debug = true;
                                if (Config.debug) {
                                    Log.d(BiMangerImp.TAG, "BISDK getInitSwitch uid_switch:" + string3);
                                }
                            }
                        }
                    } else {
                        if (Config.debug) {
                            Log.d(BiMangerImp.TAG, "BISDK getInitSwitch log_switch:" + boolValueOf);
                        }
                        boolValueOf.getClass();
                        Config.debug = z;
                    }
                    if (Config.debug) {
                        Log.d(BiMangerImp.TAG, "BISDK getInitSwitch end");
                    }
                } catch (Exception e) {
                    Log.e(BiMangerImp.TAG, "BISDK getInitSwitch:" + e.getMessage(), e);
                }
            }
        }).start();
    }

    private static boolean checkBlackOrwhiteSwitch(String action) {
        if (Config.white_switch_array != null) {
            for (String str : Config.white_switch_array) {
                if (action.equals(str)) {
                    return true;
                }
            }
            return false;
        }
        if (Config.black_switch_array != null) {
            for (String str2 : Config.black_switch_array) {
                if (action.equals(str2)) {
                    return false;
                }
            }
        }
        return true;
    }

    public static void initBiManger(Context context) {
        Log.d(TAG, "BISDK initBiManger begin");
        if (context == null) {
            Log.d(TAG, "BISDK initBiManger begin context is null");
            return;
        }
        if (biInit) {
            Log.d(TAG, "BISDK initBiManger biState is true");
            return;
        }
        biInit = true;
        try {
            Config.initConfig(context);
            new BiService().init(context);
            Log.d(TAG, "BISDK BiService init success");
            getInitSwitch();
            Log.d(TAG, "BISDK initBiManger success");
        } catch (Exception e) {
            Log.e(TAG, e.getMessage(), e);
        }
    }

    public static void initBiMangerConfig(HashMap<String, Object> initMap) {
        String str;
        if (initMap == null) {
            Log.d(TAG, "BISDK initBiMangerConfig success initMap is null");
            return;
        }
        if (biInit) {
            Log.d(TAG, "BISDK initBiMangerConfig success initMap:" + initMap);
            return;
        }
        try {
            if (initMap.containsKey("isDebug")) {
                str = "BISDK initBiMangerConfig success androidId:";
                Log.d(TAG, "BISDK initBiMangerConfig success isDebug:" + initMap.get("isDebug"));
                if ("true".equals(initMap.get("isDebug").toString())) {
                    Config.debug = true;
                } else {
                    Config.debug = false;
                }
            } else {
                str = "BISDK initBiMangerConfig success androidId:";
            }
            if (initMap.containsKey("prod")) {
                if (Config.debug) {
                    Log.d(TAG, "BISDK initBiMangerConfig success prod:" + initMap.get("prod"));
                }
                Config.prod = initMap.get("prod").toString();
            }
            if (initMap.containsKey("channel")) {
                if (Config.debug) {
                    Log.d(TAG, "BISDK initBiMangerConfig success channel:" + initMap.get("channel"));
                }
                Config.channel = initMap.get("channel").toString();
            }
            if (initMap.containsKey("isCn")) {
                if (Config.debug) {
                    Log.d(TAG, "BISDK initBiMangerConfig success isCn:" + initMap.get("isCn"));
                }
                if ("true".equals(initMap.get("isCn").toString())) {
                    if (TextUtils.isEmpty(Config.url)) {
                        Config.url = "https://bi-us-app.elexapp.com/client/loading";
                    }
                    Config.url_switch = Config.URL_SWITCH;
                } else {
                    if (TextUtils.isEmpty(Config.url)) {
                        Config.url = "https://bi-us-app.elexapp.com/client/loading";
                    }
                    Config.url_switch = Config.URL_US_SWITCH;
                }
            }
            if (Config.debug) {
                if (TextUtils.isEmpty(Config.url)) {
                    Config.url = "https://bi-us-app.elexapp.com/client/loading";
                }
                Config.url_switch = Config.URL_SWITCH;
            }
            if (Config.debug) {
                Log.d(TAG, "BISDK initBiMangerConfig url:" + Config.url);
            }
            if (initMap.containsKey("dataMode")) {
                Config.mMode = initMap.get("dataMode").toString();
            }
            if (initMap.containsKey("biUrl")) {
                Config.url = initMap.get("biUrl").toString();
            }
            if (initMap.containsKey("androidId")) {
                Config.androidid = initMap.get("androidId").toString();
                Log.d(TAG, str + Config.androidid);
            }
            if (initMap.containsKey("isEncrypt")) {
                Config.isEncrypt = Boolean.valueOf(Boolean.parseBoolean(initMap.get("isEncrypt").toString()));
                Log.d(TAG, "BISDK initBiMangerConfig success isEncrypt:" + Config.isEncrypt);
            }
            if (initMap.containsKey(ElexDataEncrypt.ENCRYPTED_KEY_VERSION)) {
                Config.keyVersion = Integer.decode(initMap.get(ElexDataEncrypt.ENCRYPTED_KEY_VERSION).toString()).intValue();
                Log.d(TAG, "BISDK initBiMangerConfig success keyVersion:" + Config.keyVersion);
            }
            if (initMap.containsKey("publicKey")) {
                Config.publicKey = initMap.get("publicKey").toString();
                Log.d(TAG, "BISDK initBiMangerConfig success publicKey:" + Config.publicKey);
            }
        } catch (Exception e) {
            if (Config.debug) {
                Log.d(TAG, "BISDK initBiMangerConfig success error:" + e.getMessage());
            }
        }
    }

    public static void setUrl(Boolean isCn) {
        if (isCn.booleanValue()) {
            if (TextUtils.isEmpty(Config.url)) {
                Config.url = "https://bi-us-app.elexapp.com/client/loading";
            }
            Config.url_switch = Config.URL_SWITCH;
        } else {
            if (TextUtils.isEmpty(Config.url)) {
                Config.url = "https://bi-us-app.elexapp.com/client/loading";
            }
            Config.url_switch = Config.URL_US_SWITCH;
        }
    }

    public static void onResumeBi(Context context) {
        if (context == null) {
            if (Config.debug) {
                Log.d(TAG, "BISDK onResumeBi context is null");
                return;
            }
            return;
        }
        try {
            Config.biState = true;
            if (Config.debug) {
                Log.d(TAG, "BISDK onResumeBi success");
            }
        } catch (Exception e) {
            if (Config.debug) {
                Log.d(TAG, "BISDK onResumeBi error :" + e.getMessage());
            }
        }
        if (Config.debug) {
            Log.d(TAG, "BISDK onResumeBi success");
        }
    }

    public static void onPauseBi(Context context) {
        Config.biState = false;
        if (Config.debug) {
            Log.d(TAG, "BISDK onPauseBi success");
        }
    }

    public static void debug(boolean debug) {
        Config.debug = debug;
    }

    public static void updateGameBiInfo(String uid, String deviceId, String version, String connection, String unionid, String country) {
        if (!biInit) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo biState fail 1");
                return;
            }
            return;
        }
        if (uid != null && !"".equals(uid) && !AdError.UNDEFINED_DOMAIN.equals(uid)) {
            Config.uid = uid;
            updataCacheData(Config.context, "uid", Config.uid);
        }
        if (deviceId != null && !"".equals(deviceId) && !AdError.UNDEFINED_DOMAIN.equals(deviceId)) {
            Config.deviceId_App = deviceId;
            updataCacheData(Config.context, "deviceId", Config.deviceId_App);
        }
        if (version != null && !"".equals(version) && !AdError.UNDEFINED_DOMAIN.equals(version)) {
            Config.version = version;
        }
        if (connection != null && !"".equals(connection) && !AdError.UNDEFINED_DOMAIN.equals(connection)) {
            Config.connection = connection;
        }
        if (unionid != null && !"".equals(unionid) && !AdError.UNDEFINED_DOMAIN.equals(unionid)) {
            Config.unionid = unionid;
            updataCacheData(Config.context, "unionid", Config.unionid);
        }
        if (country != null && !"".equals(country) && !AdError.UNDEFINED_DOMAIN.equals(country)) {
            Config.country = country;
        }
        if (Config.debug) {
            Log.d(TAG, "BISDK updateGameBiInfo success old uid:" + Config.uid);
        }
    }

    public static void updateGameBiInfo(Context context, HashMap<String, String> infoMap) {
        if (infoMap == null || context == null) {
            return;
        }
        if (!biInit) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo biState fail");
                return;
            }
            return;
        }
        if (infoMap.containsKey("uid") && !"".equals(infoMap.get("uid"))) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo success uid:" + infoMap.get("uid"));
            }
            Config.uid = infoMap.get("uid");
            updataCacheData(context, "uid", Config.uid);
        }
        if (infoMap.containsKey("deviceId") && !"".equals(infoMap.get("deviceId"))) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo deviceId:" + infoMap.get("deviceId"));
            }
            Config.deviceId_App = infoMap.get("deviceId");
            updataCacheData(context, "deviceId", Config.deviceId_App);
        }
        if (infoMap.containsKey("version") && !"".equals(infoMap.get("version"))) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo version:" + infoMap.get("version"));
            }
            Config.version = infoMap.get("version");
        }
        if (infoMap.containsKey(SFSEvent.CONNECTION) && !"".equals(infoMap.get(SFSEvent.CONNECTION))) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo connection:" + infoMap.get(SFSEvent.CONNECTION));
            }
            Config.connection = infoMap.get(SFSEvent.CONNECTION);
        }
        if (infoMap.containsKey("unionid") && !"".equals(infoMap.get("unionid"))) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo unionid:" + infoMap.get("unionid"));
            }
            Config.unionid = infoMap.get("unionid");
            updataCacheData(context, "unionid", Config.unionid);
        }
        if (infoMap.containsKey("country") && !"".equals(infoMap.get("country"))) {
            if (Config.debug) {
                Log.d(TAG, "BISDK updateGameBiInfo country:" + infoMap.get("country"));
            }
            Config.country = infoMap.get("country");
        }
        if (Config.debug) {
            Log.d(TAG, "BISDK updateGameBiInfo success ");
        }
    }

    private static void updataCacheData(Context context, String key, String value) {
        CacheDataEntity cacheDataEntity = new CacheDataEntity();
        cacheDataEntity.setCacheId(key);
        cacheDataEntity.setData(value);
        DbManager.getManager(context).putCacheDataEnity(cacheDataEntity);
    }
}
