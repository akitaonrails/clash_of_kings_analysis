package com.bi.demo;

import android.content.Context;
import com.bi.demo.mode.Config;
import com.bi.demo.utils.BiUtils;
import java.util.HashMap;

/* JADX INFO: loaded from: classes.dex */
public class BiManager {
    private static BiManager biManager;

    public void onDestroyBi(Context context) {
    }

    private BiManager() {
    }

    public static BiManager getInstance() {
        if (biManager == null) {
            synchronized (BiManager.class) {
                if (biManager == null) {
                    biManager = new BiManager();
                }
            }
        }
        return biManager;
    }

    public void initBi(Context context, HashMap<String, Object> initMap) {
        Config.index = 0;
        BiMangerImp.initBiMangerConfig(initMap);
        BiMangerImp.initBiManger(context);
    }

    public void resetTempIDAndTime(Context context) {
        Config.TempID = BiUtils.createDeviceUUID(context);
        Config.startTime = Long.valueOf(System.currentTimeMillis());
        Config.index = 0;
    }

    public void updateGameBiInfo(String uid, String deviceId, String version, String connection, String unionid, String country) {
        BiMangerImp.updateGameBiInfo(uid, deviceId, version, connection, unionid, country);
    }

    public void updateGameBiInfo(Context context, HashMap<String, String> infoMap) {
        BiMangerImp.updateGameBiInfo(context, infoMap);
    }

    public void sendBiEventObj(Context context, String action, HashMap<String, Object> eventMap) {
        BiMangerImp.putNormalDataEvent(context, action, eventMap);
    }

    public void sendBiEvent(Context context, String action, HashMap<String, String> eventMap) {
        BiMangerImp.putNormalDataEventString(context, action, eventMap);
    }

    public void onResumeBi(Context context) {
        BiMangerImp.onResumeBi(context);
    }

    public void onPauseBi(Context context) {
        BiMangerImp.onPauseBi(context);
    }

    public void debug(boolean debug) {
        BiMangerImp.debug(debug);
    }

    public void setUrl(Boolean isCn) {
        BiMangerImp.setUrl(isCn);
    }
}
