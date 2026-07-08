package com.elex.chatservice.net;

import android.content.SharedPreferences;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.MathUtil;
import com.elex.chatservice.util.NetworkUtil;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.net.URLDecoder;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.concurrent.ConcurrentHashMap;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class StandaloneServerInfoManager {
    private ConcurrentHashMap<String, ArrayList<StandaloneServerInfo>> serverInfoMap;

    private static final class StandaloneServerInfoManagerHolder {
        static final StandaloneServerInfoManager instance = new StandaloneServerInfoManager();

        private StandaloneServerInfoManagerHolder() {
        }
    }

    public static StandaloneServerInfoManager getInstance() {
        return StandaloneServerInfoManagerHolder.instance;
    }

    private StandaloneServerInfoManager() {
        this.serverInfoMap = new ConcurrentHashMap<>();
        load();
    }

    private String serialize(ConcurrentHashMap<String, ArrayList<StandaloneServerInfo>> concurrentHashMap) throws IOException {
        long jCurrentTimeMillis = System.currentTimeMillis();
        ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
        ObjectOutputStream objectOutputStream = new ObjectOutputStream(byteArrayOutputStream);
        objectOutputStream.writeObject(concurrentHashMap);
        String strEncode = URLEncoder.encode(byteArrayOutputStream.toString("ISO-8859-1"), "UTF-8");
        objectOutputStream.close();
        byteArrayOutputStream.close();
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_STATUS, "序列化耗时", Long.valueOf(System.currentTimeMillis() - jCurrentTimeMillis));
        return strEncode;
    }

    private ConcurrentHashMap<String, ArrayList<StandaloneServerInfo>> deSerialization(String str) throws IOException, ClassNotFoundException {
        long jCurrentTimeMillis = System.currentTimeMillis();
        ByteArrayInputStream byteArrayInputStream = new ByteArrayInputStream(URLDecoder.decode(str, "UTF-8").getBytes("ISO-8859-1"));
        ObjectInputStream objectInputStream = new ObjectInputStream(byteArrayInputStream);
        ConcurrentHashMap<String, ArrayList<StandaloneServerInfo>> concurrentHashMap = (ConcurrentHashMap) objectInputStream.readObject();
        objectInputStream.close();
        byteArrayInputStream.close();
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_STATUS, "反序列化耗时", Long.valueOf(System.currentTimeMillis() - jCurrentTimeMillis));
        return concurrentHashMap;
    }

    void saveObject(String str) {
        SharedPreferences.Editor editorEdit = ChatServiceController.hostActivity.getSharedPreferences("wsServerInfo", 0).edit();
        editorEdit.putString("wsServerInfo", str);
        editorEdit.commit();
    }

    String getObject() {
        return ChatServiceController.hostActivity.getSharedPreferences("wsServerInfo", 0).getString("wsServerInfo", null);
    }

    private String getNetworkKey() {
        return NetworkUtil.getNetworkSummary();
    }

    public void save(String str, ArrayList<StandaloneServerInfo> arrayList) {
        if (StringUtils.isEmpty(str)) {
            return;
        }
        try {
            LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_STATUS, "key", str);
            if (this.serverInfoMap.containsKey(str)) {
                updateMap(str, arrayList);
            } else {
                this.serverInfoMap.put(str, arrayList);
            }
            saveObject(serialize(this.serverInfoMap));
        } catch (IOException e) {
            LogUtil.printException(e);
        }
    }

    private void updateMap(String str, ArrayList<StandaloneServerInfo> arrayList) {
        ArrayList<StandaloneServerInfo> arrayList2 = this.serverInfoMap.get(str);
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_STATUS, "oldTestResults", servers2str(arrayList2), "newTestResults", servers2str(arrayList));
        for (StandaloneServerInfo standaloneServerInfo : arrayList) {
            boolean z = false;
            for (StandaloneServerInfo standaloneServerInfo2 : arrayList2) {
                if (standaloneServerInfo2.equalTo(standaloneServerInfo)) {
                    if (standaloneServerInfo2.isTestTooOld()) {
                        LogUtil.printVariables(2, LogUtil.TAG_WS_STATUS, "result is out of time");
                    }
                    standaloneServerInfo2.updateTestResult(standaloneServerInfo);
                    z = true;
                }
            }
            if (!z) {
                arrayList2.add(standaloneServerInfo);
            }
        }
        LogUtil.printVariables(2, LogUtil.TAG_WS_STATUS, "updatedTestResults", servers2str(arrayList2));
    }

    public void updateLastErrorTime(StandaloneServerInfo standaloneServerInfo) {
        String networkKey = getNetworkKey();
        if (networkKey == null || !this.serverInfoMap.containsKey(networkKey)) {
            return;
        }
        ArrayList<StandaloneServerInfo> arrayList = this.serverInfoMap.get(networkKey);
        for (int i = 0; i < arrayList.size(); i++) {
            StandaloneServerInfo standaloneServerInfo2 = arrayList.get(i);
            if (standaloneServerInfo.equalTo(standaloneServerInfo2)) {
                standaloneServerInfo2.lastErrorTime = standaloneServerInfo.lastErrorTime;
                try {
                    saveObject(serialize(this.serverInfoMap));
                    return;
                } catch (IOException e) {
                    LogUtil.printException(e);
                    return;
                }
            }
        }
    }

    public void load() {
        try {
            String object = getObject();
            if (StringUtils.isNotEmpty(object)) {
                this.serverInfoMap = deSerialization(object);
                String networkKey = getNetworkKey();
                if (networkKey == null || !this.serverInfoMap.containsKey(networkKey)) {
                    return;
                }
                LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_STATUS, "network", networkKey, "savedInfos", servers2str(this.serverInfoMap.get(networkKey)));
            }
        } catch (IOException e) {
            LogUtil.printException(e);
        } catch (ClassNotFoundException e2) {
            LogUtil.printException(e2);
        }
    }

    public static String servers2str(ArrayList<StandaloneServerInfo> arrayList) {
        String str = "";
        if (arrayList != null) {
            for (int i = 0; i < arrayList.size(); i++) {
                str = str + "\n[" + i + "] " + arrayList.get(i);
            }
        }
        return str;
    }

    public static void sortServers(ArrayList<StandaloneServerInfo> arrayList) {
        if (arrayList == null || arrayList.size() <= 0) {
            return;
        }
        try {
            Collections.sort(arrayList, new SortByLossAndLatency());
        } catch (Exception e) {
            LogUtil.printException(e);
        }
    }

    private static class SortByLossAndLatency implements Comparator<StandaloneServerInfo> {
        private SortByLossAndLatency() {
        }

        @Override // java.util.Comparator
        public int compare(StandaloneServerInfo standaloneServerInfo, StandaloneServerInfo standaloneServerInfo2) {
            if (standaloneServerInfo.loss > standaloneServerInfo2.loss) {
                return 1;
            }
            if (standaloneServerInfo.loss != standaloneServerInfo2.loss || standaloneServerInfo.delay <= standaloneServerInfo2.delay) {
                return (standaloneServerInfo.loss == standaloneServerInfo2.loss && standaloneServerInfo.delay == standaloneServerInfo2.delay) ? 0 : -1;
            }
            return 1;
        }
    }

    public StandaloneServerInfo selectPrimaryServer(ArrayList<StandaloneServerInfo> arrayList) {
        LogUtil.printVariablesWithFuctionName(2, LogUtil.TAG_WS_STATUS, "allowedServers", servers2str(arrayList));
        String networkKey = getNetworkKey();
        if (networkKey != null && this.serverInfoMap.containsKey(networkKey)) {
            ArrayList<StandaloneServerInfo> arrayList2 = this.serverInfoMap.get(networkKey);
            ArrayList arrayList3 = new ArrayList();
            for (int i = 0; i < arrayList2.size(); i++) {
                arrayList3.add(arrayList2.get(i));
            }
            sortServers(arrayList3);
            for (int i2 = 0; i2 < arrayList3.size(); i2++) {
                StandaloneServerInfo standaloneServerInfo = (StandaloneServerInfo) arrayList3.get(i2);
                if (!standaloneServerInfo.isTestTooOld() && !standaloneServerInfo.isConnectionErrorRecently() && (arrayList == null || arrayList.size() <= 0 || findInServers(standaloneServerInfo, arrayList) != null)) {
                    LogUtil.printVariables(2, LogUtil.TAG_WS_STATUS, "result selected server", standaloneServerInfo);
                    return standaloneServerInfo;
                }
            }
        }
        if (arrayList == null || arrayList.size() <= 0) {
            return null;
        }
        StandaloneServerInfo standaloneServerInfo2 = arrayList.get(MathUtil.random(0, arrayList.size() - 1));
        LogUtil.printVariables(2, LogUtil.TAG_WS_STATUS, "result random server", standaloneServerInfo2);
        return standaloneServerInfo2;
    }

    private StandaloneServerInfo findInServers(StandaloneServerInfo standaloneServerInfo, ArrayList<StandaloneServerInfo> arrayList) {
        for (StandaloneServerInfo standaloneServerInfo2 : arrayList) {
            if (standaloneServerInfo2.equalTo(standaloneServerInfo)) {
                return standaloneServerInfo2;
            }
        }
        return null;
    }
}
