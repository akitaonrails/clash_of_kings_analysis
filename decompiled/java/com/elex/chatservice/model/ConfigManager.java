package com.elex.chatservice.model;

import android.content.Context;
import android.view.WindowManager;
import com.alibaba.fastjson.JSON;
import com.alibaba.fastjson.JSONArray;
import com.alibaba.fastjson.JSONException;
import com.alibaba.fastjson.JSONObject;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.image.AsyncImageLoader;
import com.elex.chatservice.model.db.DBHelper;
import com.elex.chatservice.util.ImageUtil;
import com.elex.chatservice.util.ScaleUtil;
import com.naver.glink.android.sdk.ChannelCodes;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class ConfigManager {
    public static final int ACTIVITY_STATE_NORMAL = 0;
    private static final String DYNAMIC_IMAGE_CDN_URL_HTTPS = "https://cok.eleximg.com/cok/config/chat_service_res/";
    public static final int MAIL_PULLING = 1;
    public static final int NETWORK_CONNECTED = 5;
    public static final int NETWORK_CONNECTE_FAILED = 6;
    public static final int NETWORK_CONNECTING = 4;
    public static final int NETWORK_DISCONNECTED = 1;
    public static final int NETWORK_OPENED = 2;
    public static final int SERVER_DISCONNECTED = 3;
    public static final int WEBSOCKET_NETWORK_CONNECTED = 8;
    public static final int WEBSOCKET_NETWORK_CONNECTE_FAILED = 9;
    public static final int WEBSOCKET_NETWORK_CONNECTING = 7;
    public static final int WEBSOCKET_SERVER_DISCONNECTED = 10;
    public static boolean autoTranlateByGoogle = false;
    public static boolean autoTranlateEnable = false;
    public static boolean autoTranlateEnableBySetting = false;
    public static int autoTranlateMode = 0;
    private static boolean calcSizeCompleted = false;
    private static final double designHeight = 852.0d;
    private static final double designWidth = 640.0d;
    public static boolean enableChatHorn = true;
    public static boolean enableCustomHeadImg = true;
    private static ConfigManager instance = null;
    public static boolean isFirstUserCornForHorn = true;
    public static boolean isFirstUserHorn = true;
    public static boolean isHornBtnEnable = false;
    public static boolean isRecieveFromWebSocket = false;
    public static boolean isSendFromWebSocket = false;
    public static boolean isXMAudioEnabled = false;
    public static boolean isXMEnabled = false;
    public static boolean isXMVedioEnabled = false;
    public static int localUpdateConfigVersion = -1;
    public static int mail_pull_state = 0;
    public static int maxHornInputLength = 140;
    public static int network_state = 5;
    public static boolean playAudioBySpeaker = true;
    public static boolean pm_standalone_read = false;
    public static boolean pm_standalone_write = false;
    public static double scaleRatio = 0.0d;
    public static double scaleRatioButton = 0.0d;
    private static double screenHeight = 0.0d;
    private static double screenWidth = 0.0d;
    public static int sendInterval = 1000;
    public static boolean useWebSocketServer = false;
    public static int websocket_network_state = 8;
    public String publishChannel;
    public boolean scaleFontandUI = true;
    public boolean enableChatInputField = false;
    public boolean isFirstJoinAlliance = true;
    public String gameLang = ChannelCodes.CHINESE_SIMPLIFIED;
    public String xmlVersion = "";
    public boolean isRTLEnable = false;
    private Map<String, String> dynamicImageMap = null;
    private boolean hasMergered = false;
    private LocalConfig localConfig = null;

    public boolean isArabLang() {
        return StringUtils.isNotEmpty(this.gameLang) && (this.gameLang.equals("ara") || this.gameLang.equals("ar"));
    }

    public static boolean isAutoTranslateEnable() {
        return autoTranlateEnable && autoTranlateEnableBySetting;
    }

    public boolean needRTL() {
        return isArabLang() && this.isRTLEnable;
    }

    public static boolean isNetWorkConnecting() {
        return network_state == 4;
    }

    public static String getDynamicImageCdnUrl() {
        return DYNAMIC_IMAGE_CDN_URL_HTTPS;
    }

    public static String getCDNUrl(String str) {
        return getDynamicImageCdnUrl() + str;
    }

    public static String getCDNUrl(String str, String str2) {
        return getDynamicImageCdnUrl() + str + "/" + str2;
    }

    public static String getCDNUrl(String str, String str2, String str3) {
        return str + "/" + str2 + "/" + str3;
    }

    public static boolean isNetWorkError() {
        int i = network_state;
        return i == 1 || i == 2 || i == 3 || i == 6;
    }

    public static boolean isWebSocketNetWorkConnecting() {
        if (websocket_network_state == 7 && ChatServiceController.getChannelListActivity() == null) {
            if (ChatServiceController.getCurrentChannelType() == 0 || ChatServiceController.getCurrentChannelType() == 1 || ChatServiceController.getCurrentChannelType() == 7) {
                return true;
            }
            if ((ChatServiceController.getCurrentChannelType() == 2 && pm_standalone_read) || ChatServiceController.getNearByListActivity() != null) {
                return true;
            }
        }
        return false;
    }

    public static boolean isWebSocketNetWorkError() {
        int i = websocket_network_state;
        if (i == 9 || i == 10) {
            return ChatServiceController.getCurrentChannelType() == 0 || ChatServiceController.getCurrentChannelType() == 1 || ChatServiceController.getCurrentChannelType() == 7 || (ChatServiceController.getCurrentChannelType() == 2 && pm_standalone_read) || ChatServiceController.getNearByListActivity() != null;
        }
        return false;
    }

    public static boolean isWebSocketNetWorkNormal() {
        return websocket_network_state == 8;
    }

    public static boolean isNetWorkNormal() {
        return network_state == 5;
    }

    private ConfigManager() {
    }

    public static ConfigManager getInstance() {
        if (instance == null) {
            instance = new ConfigManager();
        }
        return instance;
    }

    public static double getScreenWidth() {
        return screenWidth;
    }

    public static double getScreenHeight() {
        return screenHeight;
    }

    public static void calcScale(Context context) {
        if (calcSizeCompleted || context == null) {
            return;
        }
        WindowManager windowManager = (WindowManager) context.getSystemService("window");
        screenWidth = windowManager.getDefaultDisplay().getWidth();
        double height = windowManager.getDefaultDisplay().getHeight();
        screenHeight = height;
        double dMin = Math.min(screenWidth / designWidth, height / designHeight);
        scaleRatio = dMin;
        scaleRatioButton = dMin;
        if (dMin > 1.1849712334217464d) {
            dMin *= 0.84390234277028d;
        }
        scaleRatio = dMin;
        if (dMin > 1.0d) {
            scaleRatio = ((dMin - 1.0d) * 0.5d) + 1.0d;
        } else {
            scaleRatio = 1.0d - ((1.0d - dMin) * 0.5d);
        }
        calcSizeCompleted = true;
    }

    public boolean needScaleInputPanel() {
        return ChatServiceController.hostActivity.getResources().getDisplayMetrics().densityDpi >= 320 && ScaleUtil.getScreenWidth() > 1280;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public String getLocalDynamicConfigPath() {
        return DBHelper.getLocalDirectoryPath(ChatServiceController.hostActivity, "config");
    }

    private String getRemoteDynamicConfigPath() {
        return DBHelper.getLocalDirectoryPathWithOutSDCard(ChatServiceController.hostActivity, "dresource");
    }

    public int getLocalUpdateConfigVersion() {
        if (localUpdateConfigVersion == -1) {
            String str = getLocalDynamicConfigPath() + "pic_update_local.json";
            if (StringUtils.isNotEmpty(readJsonFile(str))) {
                try {
                    PicUpdateConfig picUpdateConfig = (PicUpdateConfig) JSON.parseObject(str, PicUpdateConfig.class);
                    if (picUpdateConfig != null) {
                        localUpdateConfigVersion = picUpdateConfig.getVersion();
                    }
                } catch (JSONException e) {
                    e.printStackTrace();
                }
            }
        }
        return localUpdateConfigVersion;
    }

    public void updateLocalPicConfig() {
        new Thread(new Runnable() { // from class: com.elex.chatservice.model.ConfigManager.1
            @Override // java.lang.Runnable
            public void run() throws Throwable {
                int localUpdateConfigVersion2 = ConfigManager.this.getLocalUpdateConfigVersion();
                String httpString = AsyncImageLoader.getHttpString(ConfigManager.getDynamicImageCdnUrl() + "pic_update_remote.json");
                if (StringUtils.isNotEmpty(httpString)) {
                    try {
                        PicUpdateConfig picUpdateConfig = (PicUpdateConfig) JSON.parseObject(httpString, PicUpdateConfig.class);
                        if (picUpdateConfig == null || picUpdateConfig.getVersion() <= localUpdateConfigVersion2) {
                            return;
                        }
                        ConfigManager.this.writeConfig(httpString, ConfigManager.this.getLocalDynamicConfigPath() + "pic_update_local.json");
                        for (String str : picUpdateConfig.getUpdate()) {
                            if (ImageUtil.isUpdateImageExist(str)) {
                                AsyncImageLoader.getInstance().downLoadUpdateImage(ConfigManager.getDynamicImageCdnUrl() + str, ImageUtil.getCommonPicLocalPath(str));
                            }
                        }
                    } catch (JSONException e) {
                        e.printStackTrace();
                    }
                }
            }
        }).start();
    }

    public LocalConfig getLocalConfig() {
        if (this.localConfig == null) {
            String jsonFile = readJsonFile(getLocalDynamicConfigPath() + UserManager.getInstance().getCurrentUserId() + "sharedpref.json");
            if (StringUtils.isNotEmpty(jsonFile)) {
                try {
                    this.localConfig = (LocalConfig) JSON.parseObject(jsonFile, LocalConfig.class);
                } catch (JSONException e) {
                    e.printStackTrace();
                }
            }
        }
        return this.localConfig;
    }

    public void saveLocalConfig() throws Throwable {
        if (this.localConfig == null) {
            return;
        }
        try {
            writeConfig(JSON.toJSONString(this.localConfig), getLocalDynamicConfigPath() + UserManager.getInstance().getCurrentUserId() + "sharedpref.json");
        } catch (JSONException e) {
            e.printStackTrace();
        }
    }

    public void setLocalConfig(LocalConfig localConfig) {
        this.localConfig = localConfig;
    }

    public Map<String, String> getLocalDynamicImageMap() {
        if (this.dynamicImageMap == null) {
            this.dynamicImageMap = readLocalImageConfig(getLocalDynamicConfigPath() + UserManager.getInstance().getCurrentUserId() + "sharedpref.json");
        }
        return this.dynamicImageMap;
    }

    public void mergeRemoteDynamicImageMap() throws Throwable {
        int configFileVersion;
        if (this.hasMergered) {
            return;
        }
        Map<String, String> remoteImageConfig = readRemoteImageConfig(getRemoteDynamicConfigPath() + "image_config_remote.json");
        if (remoteImageConfig == null || remoteImageConfig.size() <= 0 || (configFileVersion = getConfigFileVersion(remoteImageConfig)) < 1) {
            return;
        }
        Map<String, String> localDynamicImageMap = getLocalDynamicImageMap();
        if (configFileVersion <= getConfigFileVersion(localDynamicImageMap)) {
            return;
        }
        localDynamicImageMap.putAll(remoteImageConfig);
        writeDynamicImageConfig(localDynamicImageMap);
        this.hasMergered = true;
    }

    private int getConfigFileVersion(Map<String, String> map) {
        if (map == null) {
            return 0;
        }
        String str = map.get("version");
        if (!StringUtils.isNumeric(str) || str.contains(InstructionFileId.DOT)) {
            return 0;
        }
        return Integer.parseInt(str);
    }

    private Map<String, String> readLocalImageConfig(String str) throws Throwable {
        String jsonFile = readJsonFile(str);
        HashMap map = new HashMap();
        if (StringUtils.isNotEmpty(jsonFile)) {
            try {
                JSONObject object = JSON.parseObject(jsonFile);
                if (object != null) {
                    for (String str2 : object.keySet()) {
                        map.put(str2, object.getString(str2));
                    }
                }
            } catch (Exception unused) {
            }
        }
        return map;
    }

    private Map<String, String> readRemoteImageConfig(String str) throws Throwable {
        String jsonFile = readJsonFile(str);
        HashMap map = new HashMap();
        if (StringUtils.isNotEmpty(jsonFile)) {
            try {
                JSONObject object = JSON.parseObject(jsonFile);
                for (String str2 : object.keySet()) {
                    if (str2.equals("version")) {
                        map.put(str2, object.getString(str2));
                    } else {
                        JSONArray jSONArray = object.getJSONArray(str2);
                        if (jSONArray != null) {
                            for (int i = 0; i < jSONArray.size(); i++) {
                                map.put(jSONArray.getString(i), str2);
                            }
                        }
                    }
                }
            } catch (Exception unused) {
            }
        }
        return map;
    }

    public String readJsonFile(String str) throws Throwable {
        BufferedReader bufferedReader;
        StringBuffer stringBuffer = new StringBuffer();
        File file = new File(str);
        BufferedReader bufferedReader2 = null;
        try {
        } catch (IOException e) {
            e.printStackTrace();
        }
        try {
            try {
                if (!file.exists()) {
                    file.createNewFile();
                }
                bufferedReader = new BufferedReader(new FileReader(file));
            } catch (IOException e2) {
                e = e2;
            }
            while (true) {
                try {
                    String line = bufferedReader.readLine();
                    if (line == null) {
                        break;
                    }
                    stringBuffer.append(line);
                } catch (IOException e3) {
                    e = e3;
                    bufferedReader2 = bufferedReader;
                    e.printStackTrace();
                    if (bufferedReader2 != null) {
                        bufferedReader2.close();
                    }
                    return stringBuffer.toString();
                } catch (Throwable th) {
                    th = th;
                    bufferedReader2 = bufferedReader;
                    if (bufferedReader2 != null) {
                        try {
                            bufferedReader2.close();
                        } catch (IOException e4) {
                            e4.printStackTrace();
                        }
                    }
                    throw th;
                }
                return stringBuffer.toString();
            }
            bufferedReader.close();
            bufferedReader.close();
            return stringBuffer.toString();
        } catch (Throwable th2) {
            th = th2;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void writeConfig(String str, String str2) throws Throwable {
        BufferedWriter bufferedWriter;
        if (StringUtils.isEmpty(str) || StringUtils.isEmpty(str2)) {
            return;
        }
        File file = new File(str2);
        BufferedWriter bufferedWriter2 = null;
        try {
            try {
                try {
                    if (!file.exists()) {
                        file.createNewFile();
                    }
                    bufferedWriter = new BufferedWriter(new FileWriter(file));
                } catch (Throwable th) {
                    th = th;
                }
            } catch (FileNotFoundException e) {
                e = e;
            } catch (IOException e2) {
                e = e2;
            }
            try {
                bufferedWriter.write(str);
                bufferedWriter.flush();
                bufferedWriter.close();
            } catch (FileNotFoundException e3) {
                e = e3;
                bufferedWriter2 = bufferedWriter;
                e.printStackTrace();
                if (bufferedWriter2 == null) {
                } else {
                    bufferedWriter2.close();
                }
            } catch (IOException e4) {
                e = e4;
                bufferedWriter2 = bufferedWriter;
                e.printStackTrace();
                if (bufferedWriter2 == null) {
                } else {
                    bufferedWriter2.close();
                }
            } catch (Throwable th2) {
                th = th2;
                bufferedWriter2 = bufferedWriter;
                if (bufferedWriter2 != null) {
                    try {
                        bufferedWriter2.close();
                    } catch (IOException e5) {
                        e5.printStackTrace();
                    }
                }
                throw th;
            }
        } catch (IOException e6) {
            e6.printStackTrace();
        }
    }

    private void writeDynamicImageConfig(Map<String, String> map) throws Throwable {
        if (map == null) {
            return;
        }
        writeConfig(JSON.toJSONString(map), getLocalDynamicConfigPath() + "image_config_local.json");
    }

    public static void setMailPullState(boolean z) {
        if (z) {
            mail_pull_state = 1;
        } else {
            mail_pull_state = 0;
        }
        if (ChatServiceController.getCurrentActivity() == null || ChatServiceController.getCurrentChannelType() != 4) {
            return;
        }
        ChatServiceController.getCurrentActivity().runOnUiThread(new Runnable() { // from class: com.elex.chatservice.model.ConfigManager.2
            @Override // java.lang.Runnable
            public void run() {
                if (ChatServiceController.getCurrentActivity() != null) {
                    ChatServiceController.getInstance().refreshNetWorkState();
                }
            }
        });
    }
}
