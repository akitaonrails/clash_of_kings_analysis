package com.elex.chatservice.util;

import android.content.Context;
import android.net.ConnectivityManager;
import android.net.NetworkInfo;
import android.net.wifi.WifiInfo;
import android.net.wifi.WifiManager;
import android.telephony.TelephonyManager;
import android.util.Pair;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.net.IWebSocketStatusListener;
import com.elex.chatservice.net.StandaloneServerInfo;
import com.elex.chatservice.net.StandaloneServerInfoManager;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.util.ArrayList;
import net.sf.json.util.JSONUtils;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class NetworkUtil {
    public static final double DELAY_OF_ALL_LOST = -1.0d;
    private static final int NUMBER_OF_PACKTETS = 5;
    private static final String WIFI = "WIFI";

    public static boolean isConnectionFast(int i, int i2) {
        if (i == 1) {
            return true;
        }
        if (i != 0) {
            return false;
        }
        switch (i2) {
            case 3:
            case 5:
            case 6:
            case 8:
            case 9:
            case 10:
            case 12:
            case 13:
            case 14:
            case 15:
                return true;
            case 4:
            case 7:
            case 11:
            default:
                return false;
        }
    }

    public static Pair<Double, Double> getPingResult(String str) {
        return getPingResult(str, 5);
    }

    public static Pair<Double, Double> getPingResult(String str, int i) {
        double dDoubleValue;
        String line = "";
        String strTrim = null;
        try {
            BufferedReader bufferedReader = new BufferedReader(new InputStreamReader(Runtime.getRuntime().exec("/system/bin/ping -c " + i + " " + str).getInputStream()));
            line = bufferedReader.readLine();
            while (line != null) {
                LogUtil.printVariables(2, LogUtil.TAG_WS_STATUS, line);
                if (line.length() > 0 && line.contains("loss")) {
                    strTrim = line.substring(line.indexOf("received, ") + 10, line.indexOf("%")).trim();
                }
                if (line.length() > 0 && line.contains("avg")) {
                    break;
                }
                line = bufferedReader.readLine();
            }
        } catch (Error unused) {
        } catch (Exception e) {
            LogUtil.printException(e);
        }
        if (line == null || line.length() <= 0 || !line.contains("avg")) {
            dDoubleValue = -1.0d;
        } else {
            try {
                String strTrim2 = line.substring(line.indexOf("="), line.length()).trim();
                String strTrim3 = strTrim2.substring(strTrim2.indexOf(47) + 1, strTrim2.length()).trim();
                dDoubleValue = Double.valueOf(strTrim3.substring(0, strTrim3.indexOf(47))).doubleValue();
            } catch (Exception e2) {
                LogUtil.printException(e2);
                dDoubleValue = -1.0d;
            }
        }
        double d = 100.0d;
        if (StringUtils.isNotEmpty(strTrim)) {
            try {
                double dDoubleValue2 = Double.valueOf(strTrim).doubleValue();
                if (dDoubleValue2 >= 0.0d && dDoubleValue2 <= 100.0d) {
                    d = dDoubleValue2;
                }
            } catch (Exception e3) {
                LogUtil.printException(e3);
            }
        } else {
            LogUtil.trackMessage("no package loss info");
        }
        return new Pair<>(Double.valueOf(d), Double.valueOf(dDoubleValue));
    }

    public static void testServerAndSaveResult(ArrayList<StandaloneServerInfo> arrayList, IWebSocketStatusListener iWebSocketStatusListener) {
        if (isConnected(ChatServiceController.hostActivity)) {
            String networkSummary = getNetworkSummary();
            if (StringUtils.isEmpty(networkSummary)) {
                return;
            }
            int i = 0;
            for (StandaloneServerInfo standaloneServerInfo : arrayList) {
                Pair<Double, Double> pingResult = getPingResult(standaloneServerInfo.address);
                standaloneServerInfo.loss = ((Double) pingResult.first).doubleValue();
                standaloneServerInfo.delay = ((Double) pingResult.second).doubleValue();
                i++;
                if (iWebSocketStatusListener != null) {
                    iWebSocketStatusListener.onConsoleOutput("Ping server " + i + ": " + standaloneServerInfo);
                }
                standaloneServerInfo.initTestInfo();
            }
            if (networkSummary.equals(getNetworkSummary()) && arrayList.size() > 0) {
                StandaloneServerInfoManager.sortServers(arrayList);
                StandaloneServerInfoManager.getInstance().save(networkSummary, arrayList);
            }
        }
    }

    public static void testNetworkInfo() {
        Context context = getContext();
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "isConnected", Boolean.valueOf(isConnected(context)));
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "isConnectedWifi", Boolean.valueOf(isConnectedWifi(context)));
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "isConnectedMobile", Boolean.valueOf(isConnectedMobile(context)));
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "isConnectedFast", Boolean.valueOf(isConnectedFast(context)));
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "isConnectedFastNew", Boolean.valueOf(isConnectedFastNew(context)));
        LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_WS_STATUS, "getNetworkClass", getNetworkClass());
    }

    public static NetworkInfo getNetworkInfo(Context context) {
        if (PermissionManager.isNetworkStatePermissionsAvaiable(getContext())) {
            return ((ConnectivityManager) context.getSystemService("connectivity")).getActiveNetworkInfo();
        }
        return null;
    }

    public static boolean isConnected(Context context) {
        NetworkInfo networkInfo = getNetworkInfo(context);
        return networkInfo != null && networkInfo.isConnected();
    }

    public static boolean isConnectedWifi(Context context) {
        NetworkInfo networkInfo = getNetworkInfo(context);
        return networkInfo != null && networkInfo.isConnected() && networkInfo.getType() == 1;
    }

    public static boolean isConnectedMobile(Context context) {
        NetworkInfo networkInfo = getNetworkInfo(context);
        return networkInfo != null && networkInfo.isConnected() && networkInfo.getType() == 0;
    }

    public static boolean isConnectedFast(Context context) {
        NetworkInfo networkInfo = getNetworkInfo(context);
        return networkInfo != null && networkInfo.isConnected() && isConnectionFast(networkInfo.getType(), networkInfo.getSubtype());
    }

    public static boolean isConnectedFastNew(Context context) {
        NetworkInfo networkInfo = getNetworkInfo(getContext());
        return networkInfo != null && networkInfo.isConnected() && isConnectionFast(networkInfo.getType(), ((TelephonyManager) context.getSystemService("phone")).getNetworkType());
    }

    public static int getNetworkSubtype() {
        NetworkInfo networkInfo;
        if (isConnected(getContext()) && (networkInfo = getNetworkInfo(getContext())) != null) {
            return networkInfo.getSubtype();
        }
        return -1;
    }

    public static String getNetworkClass() {
        NetworkInfo networkInfo = getNetworkInfo(getContext());
        if (networkInfo == null || !isConnected(getContext())) {
            return "-";
        }
        if (networkInfo.getType() == 1) {
            return WIFI;
        }
        if (networkInfo.getType() != 0) {
            return "?";
        }
        switch (networkInfo.getSubtype()) {
            case 1:
            case 2:
            case 4:
            case 7:
            case 11:
                return "2G";
            case 3:
            case 5:
            case 6:
            case 8:
            case 9:
            case 10:
            case 12:
            case 14:
            case 15:
                return "3G";
            case 13:
                return "4G";
            default:
                return "?";
        }
    }

    public static boolean isOnline() {
        return isNetworkAvailable(getContext()) && isInternetAvailable();
    }

    private static boolean isNetworkAvailable(Context context) {
        NetworkInfo networkInfo = getNetworkInfo(getContext());
        return networkInfo != null && networkInfo.isConnectedOrConnecting();
    }

    private static boolean isInternetAvailable() {
        Runtime runtime = Runtime.getRuntime();
        try {
            long jCurrentTimeMillis = System.currentTimeMillis();
            int iWaitFor = runtime.exec("/system/bin/ping -c 1 114.114.114.114").waitFor();
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, "responseTime", Long.valueOf(System.currentTimeMillis() - jCurrentTimeMillis), "exitValue", Integer.valueOf(iWaitFor), "available", Boolean.valueOf(iWaitFor == 0));
            return iWaitFor == 0;
        } catch (IOException e) {
            e.printStackTrace();
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, false);
            return false;
        } catch (InterruptedException e2) {
            e2.printStackTrace();
            LogUtil.printVariablesWithFuctionName(4, LogUtil.TAG_DEBUG, false);
            return false;
        }
    }

    public static String getNetworkSPN() {
        TelephonyManager telephonyManager = (TelephonyManager) getContext().getSystemService("phone");
        String networkOperatorName = telephonyManager.getNetworkOperatorName();
        telephonyManager.getSimOperatorName();
        return networkOperatorName;
    }

    private static Context getContext() {
        return ChatServiceController.hostActivity;
    }

    public static String getSSID() {
        WifiManager wifiManager;
        WifiInfo connectionInfo;
        if (!PermissionManager.isWifiStatePermissionsAvaiable(getContext()) || (wifiManager = (WifiManager) getContext().getApplicationContext().getSystemService("wifi")) == null || (connectionInfo = wifiManager.getConnectionInfo()) == null) {
            return "";
        }
        String ssid = connectionInfo.getSSID();
        return (ssid == null || ssid.length() <= 2 || !ssid.startsWith(JSONUtils.DOUBLE_QUOTE) || !ssid.endsWith(JSONUtils.DOUBLE_QUOTE)) ? ssid : ssid.substring(1, ssid.length() - 1);
    }

    public static String getNetworkSummary() {
        if (!isConnected(getContext())) {
            return null;
        }
        if (getNetworkClass().equals(WIFI)) {
            String ssid = getSSID();
            if (StringUtils.isNotEmpty(ssid)) {
                ssid = "-" + ssid;
            }
            return getNetworkClass() + ssid;
        }
        return getNetworkClass() + "-" + getNetworkSubtype() + "-" + getNetworkSPN();
    }
}
