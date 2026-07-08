package com.bi.demo;

import android.app.ActivityManager;
import android.content.Context;
import android.os.Looper;
import android.util.Log;
import com.appcoins.sdk.billing.listeners.PurchaseData;
import com.bi.demo.bean.NormalDataEntity;
import com.bi.demo.db.DbManager;
import com.bi.demo.encrypt.ElexDataEncrypt;
import com.bi.demo.mode.Config;
import com.bi.demo.net.NetManager;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Timer;
import java.util.TimerTask;
import org.json.JSONArray;
import org.json.JSONObject;
import sfs2x.client.core.SFSEvent;

/* JADX INFO: loaded from: classes.dex */
public class BiService {
    private static final String TAG = "BISDK.BiService";
    Timer mTimer = null;
    Context mContext = null;
    final int count = 100;
    final int mergeCount = 10;
    private int mergeIndex = 0;

    public void onDestroy() {
        this.mTimer.cancel();
        if (Config.debug) {
            Log.i(TAG, "onDestroy");
        }
    }

    public void init(Context context) {
        this.mContext = context;
        this.mergeIndex = 0;
        initMainTask();
        Log.i(TAG, "init");
    }

    private void initMainTask() {
        if (this.mTimer == null) {
            Timer timer = new Timer();
            this.mTimer = timer;
            timer.schedule(new TimerTask() { // from class: com.bi.demo.BiService.1
                @Override // java.util.TimerTask, java.lang.Runnable
                public void run() throws Throwable {
                    BiService.this.mergeMainTaskSync();
                }
            }, 2000L, 5000L);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void mergeMainTaskSync() throws Throwable {
        Integer num;
        try {
            if (!Config.biState || isMainThread()) {
                return;
            }
            List<NormalDataEntity> normalDataList = DbManager.getManager(this.mContext).getNormalDataList(100);
            if (normalDataList.size() > 0) {
                if (Config.debug) {
                    Log.i(TAG, "mergeMainTaskSync listsize:" + String.valueOf(normalDataList.size()));
                }
                List<List<NormalDataEntity>> listMergeDataList = mergeDataList(normalDataList);
                if (Config.debug) {
                    Log.i(TAG, "mergeMainTaskSync newList:" + String.valueOf(listMergeDataList.size()));
                }
                if (listMergeDataList.size() > 0) {
                    for (List<NormalDataEntity> list : listMergeDataList) {
                        HashMap<String, Object> mapMergeSendDataList = mergeSendDataList(list);
                        if (mapMergeSendDataList.size() != 0) {
                            JSONObject jSONObjectXutilsPostSync = NetManager.getInstance().xutilsPostSync(Config.url, mapMergeSendDataList);
                            if (jSONObjectXutilsPostSync != null) {
                                if (jSONObjectXutilsPostSync.has("responseCode")) {
                                    num = (Integer) jSONObjectXutilsPostSync.get("responseCode");
                                    num.intValue();
                                } else {
                                    num = null;
                                }
                                int iIntValue = num.intValue();
                                String string = jSONObjectXutilsPostSync.has("responseStream") ? jSONObjectXutilsPostSync.get("responseStream").toString() : null;
                                int i = jSONObjectXutilsPostSync.has("errorid") ? jSONObjectXutilsPostSync.getInt("errorid") : 0;
                                if (Config.debug) {
                                    Log.i(TAG, "errorid:" + i);
                                }
                                if (Config.debug && string != null) {
                                    Log.i(TAG, "response is " + string + "responseCode is " + iIntValue);
                                }
                                if (string == null || iIntValue < 200 || iIntValue >= 400) {
                                    if (string != null) {
                                        if (Config.debug) {
                                            Log.i(TAG, "deleteNormalDataList is false stream = " + iIntValue);
                                        }
                                    } else if (Config.debug) {
                                        Log.i(TAG, "responseStream is null ");
                                    }
                                    if (string == null) {
                                        iIntValue = i;
                                    }
                                    splitDataList(list, iIntValue, jSONObjectXutilsPostSync.has("errorMsg") ? jSONObjectXutilsPostSync.getString("errorMsg") : "fail");
                                } else {
                                    DbManager.getManager(this.mContext).deleteNormalDataList(list);
                                    if (Config.debug) {
                                        Log.i(TAG, "mergeMainTaskSync sucess:" + iIntValue);
                                    }
                                }
                            } else if (Config.debug) {
                                Log.i(TAG, "jsonObject1 is null ");
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            if (Config.debug) {
                Log.e(TAG, e.getMessage());
            }
        }
    }

    private List<NormalDataEntity> copyNormalDataList(List<NormalDataEntity> data) {
        if (data != null && data.size() != 0) {
            try {
                ArrayList arrayList = new ArrayList();
                for (NormalDataEntity normalDataEntity : data) {
                    NormalDataEntity normalDataEntity2 = new NormalDataEntity();
                    normalDataEntity2.setAction(normalDataEntity.getAction());
                    normalDataEntity2.setData(normalDataEntity.getData());
                    normalDataEntity2.setRecordTime(normalDataEntity.getRecordTime());
                    arrayList.add(normalDataEntity2);
                }
                return arrayList;
            } catch (Exception e) {
                if (Config.debug) {
                    Log.e(TAG, e.getMessage());
                }
            }
        }
        return null;
    }

    private HashMap<String, Object> createNormalDataList(NormalDataEntity data, int merge) {
        HashMap<String, Object> map = new HashMap<>();
        try {
            JSONObject jSONObject = new JSONObject(new JSONObject(data.getData()).getString(data.getAction()));
            map.put("uid", Config.uid);
            map.put("openid", Config.deviceId_App);
            map.put("country", Config.country);
            map.put("ip", "");
            map.put("version", Config.version);
            map.put("platform", Config.platform);
            map.put("step", data.getAction());
            map.put(SFSEvent.CONNECTION, Config.connection);
            map.put("networkStatus", Config.networkStatus);
            jSONObject.put("dataMode", Config.mMode);
            if (Config.mMode.equals("NORMAL")) {
                String str = (Config.gpid == null || Config.gpid.equals("")) ? Config.androidid : Config.gpid;
                if ("".equals(str)) {
                    map.put("unionid", Config.unionid);
                } else {
                    map.put("unionid", str);
                }
                jSONObject.put("gps_adid", Config.gpid);
                jSONObject.put("android_id", Config.androidid);
            } else {
                map.put("unionid", "");
                jSONObject.put("gps_adid", "");
                jSONObject.put("android_id", "");
            }
            map.put("queueNum", "1");
            map.put("prod", Config.prod);
            if (merge > 0) {
                jSONObject.put("mergeIndex", String.valueOf(merge));
            }
            jSONObject.put(PurchaseData.PACKAGE_NAME, Config.packageName);
            map.put("ext", jSONObject.toString());
        } catch (Exception e) {
            Log.e(TAG, e.getMessage());
        }
        if (Config.debug) {
            Log.i(TAG, map.toString());
        }
        return map;
    }

    private List<List<NormalDataEntity>> mergeDataList(List<NormalDataEntity> list) {
        ArrayList arrayList = new ArrayList();
        try {
            if (list.size() == 0) {
                return arrayList;
            }
            int size = list.size();
            int i = 10;
            int i2 = 0;
            while (i2 < list.size()) {
                int i3 = i2 + 10;
                if (i3 > size) {
                    i = size - i2;
                }
                arrayList.add(list.subList(i2, i2 + i));
                i2 = i3;
            }
        } catch (Exception e) {
            if (Config.debug) {
                Log.e(TAG, "mergeDataList :" + e.getMessage());
            }
        }
        return arrayList;
    }

    private HashMap<String, Object> mergeSendDataList(List<NormalDataEntity> list) {
        HashMap<String, Object> map = new HashMap<>();
        try {
            if (list.size() == 0) {
                return map;
            }
            this.mergeIndex++;
            JSONArray jSONArray = new JSONArray();
            Iterator<NormalDataEntity> it = list.iterator();
            while (it.hasNext()) {
                JSONObject jSONObject = new JSONObject(createNormalDataList(it.next(), this.mergeIndex));
                if (Config.isEncrypt.booleanValue()) {
                    JSONObject jSONObjectEncryptTrackData = ElexDataEncrypt.createInstance(Config.prod).encryptTrackData(jSONObject);
                    jSONArray.put(jSONObjectEncryptTrackData.toString());
                    if (Config.debug) {
                        Log.i(TAG, "encryptTrackData===" + jSONObjectEncryptTrackData.toString());
                    }
                } else {
                    jSONArray.put(jSONObject.toString());
                    if (Config.debug) {
                        Log.i(TAG, "mergeSendDataList jsonData:" + jSONObject.toString());
                    }
                }
            }
            map.put("paramsList", jSONArray.toString());
            if (Config.isEncrypt.booleanValue()) {
                map.put("isEncrypt", Config.isEncrypt);
            }
        } catch (Exception e) {
            if (Config.debug) {
                Log.e(TAG, "mergeSendDataList :" + e.getMessage());
            }
        }
        if (Config.debug) {
            Log.i(TAG, "mergeSendDataList jsonData:" + map.toString());
        }
        return map;
    }

    private void splitDataList(List<NormalDataEntity> list, int statusCode, String errorMsg) {
        try {
            for (NormalDataEntity normalDataEntity : list) {
                JSONObject jSONObject = new JSONObject(normalDataEntity.getData());
                JSONObject jSONObject2 = new JSONObject(jSONObject.getString(normalDataEntity.getAction()));
                int i = jSONObject2.getInt("retryNum") + 1;
                jSONObject2.put("retryNum", String.valueOf(i));
                jSONObject2.put("statusCode", statusCode);
                jSONObject2.put("errorMsg", errorMsg);
                jSONObject.put(normalDataEntity.getAction(), jSONObject2);
                if (i <= 10) {
                    if (Config.debug) {
                        Log.e("BISDK BiService ", "splitDataList num:" + i);
                    }
                    NormalDataEntity normalDataEntity2 = new NormalDataEntity();
                    normalDataEntity2.setAction(normalDataEntity.getAction());
                    normalDataEntity2.setData(jSONObject.toString());
                    normalDataEntity2.setRecordTime(String.valueOf(System.currentTimeMillis()));
                    DbManager.getManager(this.mContext).putNormalData(normalDataEntity2);
                }
            }
            DbManager.getManager(this.mContext).deleteNormalDataList(list);
        } catch (Exception e) {
            Log.e(TAG, "Error:" + e.getMessage());
        }
    }

    public boolean isMainThread() {
        return Looper.getMainLooper() == Looper.myLooper();
    }

    private boolean isAppForeground(Context context) {
        List<ActivityManager.RunningAppProcessInfo> runningAppProcesses;
        try {
            runningAppProcesses = ((ActivityManager) context.getSystemService("activity")).getRunningAppProcesses();
        } catch (Exception e) {
            Log.e(TAG, "isAppForeground Error:" + e.getMessage());
        }
        if (runningAppProcesses == null) {
            Log.i(TAG, "isAppForeground false");
            return false;
        }
        for (ActivityManager.RunningAppProcessInfo runningAppProcessInfo : runningAppProcesses) {
            if (runningAppProcessInfo.processName.equals(context.getPackageName()) && runningAppProcessInfo.importance == 100) {
                Log.i(TAG, "isAppForeground true");
                return true;
            }
        }
        Log.i(TAG, "isAppForeground 2 false");
        return false;
    }
}
