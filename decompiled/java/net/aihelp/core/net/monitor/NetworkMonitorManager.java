package net.aihelp.core.net.monitor;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.net.ConnectivityManager;
import android.net.LinkProperties;
import android.net.Network;
import android.net.NetworkCapabilities;
import android.net.NetworkInfo;
import android.net.NetworkRequest;
import android.os.Build;
import android.telephony.TelephonyManager;
import java.lang.reflect.Method;
import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import kotlin.UByte$$ExternalSyntheticBackport0;
import net.aihelp.utils.TLog;

/* JADX INFO: loaded from: classes6.dex */
public class NetworkMonitorManager {
    private static final String ANDROID_NET_CHANGE_ACTION = "android.net.conn.CONNECTIVITY_CHANGE";
    public static final String TAG = "NetWorkMonitor >>> : ";
    private static NetworkMonitorManager ourInstance;
    private boolean isFirstReceived;
    private Context mContext;
    private Map<Object, NetworkStateReceiverMethod> netWorkStateChangedMethodMap = new ConcurrentHashMap();
    private BroadcastReceiver receiver = new BroadcastReceiver() { // from class: net.aihelp.core.net.monitor.NetworkMonitorManager.1
        @Override // android.content.BroadcastReceiver
        public void onReceive(Context context, Intent intent) {
            NetworkState networkState;
            if (!NetworkMonitorManager.this.isFirstReceived && NetworkMonitorManager.ANDROID_NET_CHANGE_ACTION.equalsIgnoreCase(intent.getAction())) {
                int aPNType = NetworkMonitorManager.getAPNType(context);
                if (aPNType == 0) {
                    networkState = NetworkState.NONE;
                } else if (aPNType == 1) {
                    networkState = NetworkState.WIFI;
                } else {
                    networkState = NetworkState.CELLULAR;
                }
                NetworkMonitorManager.this.postNetState(networkState);
            }
        }
    };
    private NetworkCallback mNetworkCallback = new NetworkCallback();

    private void onDestroy() {
    }

    public static NetworkMonitorManager getInstance() {
        synchronized (NetworkMonitorManager.class) {
            if (ourInstance == null) {
                ourInstance = new NetworkMonitorManager();
            }
        }
        return ourInstance;
    }

    private NetworkMonitorManager() {
    }

    public void init(Context context) {
        if (context == null) {
            TLog.e("NetworkMonitorManager init Context can not be null");
        } else {
            this.mContext = context.getApplicationContext();
        }
    }

    private void initMonitor() {
        ConnectivityManager connectivityManager;
        Context context = this.mContext;
        if (context == null || (connectivityManager = (ConnectivityManager) context.getSystemService("connectivity")) == null || this.mNetworkCallback == null) {
            return;
        }
        if (Build.VERSION.SDK_INT >= 26) {
            connectivityManager.registerDefaultNetworkCallback(this.mNetworkCallback);
        } else {
            connectivityManager.registerNetworkCallback(new NetworkRequest.Builder().build(), this.mNetworkCallback);
        }
    }

    public void register(Object obj) {
        try {
            Context context = this.mContext;
            if (context != null) {
                ConnectivityManager connectivityManager = (ConnectivityManager) context.getSystemService("connectivity");
                if (connectivityManager != null && this.mNetworkCallback != null) {
                    if (Build.VERSION.SDK_INT >= 26) {
                        connectivityManager.registerDefaultNetworkCallback(this.mNetworkCallback);
                    } else {
                        connectivityManager.registerNetworkCallback(new NetworkRequest.Builder().build(), this.mNetworkCallback);
                    }
                }
                if (obj != null) {
                    Class<?> clsMoveToSuperclass = obj.getClass();
                    while (clsMoveToSuperclass != null) {
                        NetworkStateReceiverMethod networkStateReceiverMethodFindMethod = findMethod(obj, clsMoveToSuperclass);
                        if (networkStateReceiverMethodFindMethod != null) {
                            this.netWorkStateChangedMethodMap.put(obj, networkStateReceiverMethodFindMethod);
                        }
                        clsMoveToSuperclass = moveToSuperclass(clsMoveToSuperclass);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void unregister(Object obj) {
        Map<Object, NetworkStateReceiverMethod> map;
        try {
            if (this.mContext != null) {
                if (obj != null && (map = this.netWorkStateChangedMethodMap) != null) {
                    map.remove(obj);
                }
                ConnectivityManager connectivityManager = (ConnectivityManager) this.mContext.getSystemService("connectivity");
                if (connectivityManager == null || this.mNetworkCallback == null) {
                    return;
                }
                connectivityManager.unregisterNetworkCallback(this.mNetworkCallback);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private Class moveToSuperclass(Class cls) {
        if (cls == null) {
            return null;
        }
        Class superclass = cls.getSuperclass();
        if (superclass != null) {
            String name = superclass.getName();
            if (name.startsWith("java.") || name.startsWith("javax.") || name.startsWith("android.") || name.startsWith("androidx.")) {
                return null;
            }
        }
        return superclass;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void postNetState(NetworkState networkState) {
        try {
            Iterator<Object> it = this.netWorkStateChangedMethodMap.keySet().iterator();
            while (it.hasNext()) {
                invokeMethod(this.netWorkStateChangedMethodMap.get(it.next()), networkState);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void invokeMethod(NetworkStateReceiverMethod networkStateReceiverMethod, NetworkState networkState) {
        if (networkStateReceiverMethod != null) {
            try {
                for (NetworkState networkState2 : networkStateReceiverMethod.getNetworkState()) {
                    if (networkState2 == networkState) {
                        networkStateReceiverMethod.getMethod().invoke(networkStateReceiverMethod.getObject(), networkState);
                        return;
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private NetworkStateReceiverMethod findMethod(Object obj, Class cls) {
        for (Method method : cls.getDeclaredMethods()) {
            if (Build.VERSION.SDK_INT < 26 || UByte$$ExternalSyntheticBackport0.m(method) == 1) {
                Class<?>[] parameterTypes = method.getParameterTypes();
                if (parameterTypes.length == 1 && parameterTypes[0].getName().equals(NetworkState.class.getName())) {
                    NetworkMonitor networkMonitor = (NetworkMonitor) method.getAnnotation(NetworkMonitor.class);
                    NetworkStateReceiverMethod networkStateReceiverMethod = new NetworkStateReceiverMethod();
                    if (networkMonitor != null) {
                        networkStateReceiverMethod.setNetworkState(networkMonitor.monitorFilter());
                    }
                    networkStateReceiverMethod.setMethod(method);
                    networkStateReceiverMethod.setObject(obj);
                    return networkStateReceiverMethod;
                }
            }
        }
        return null;
    }

    private class NetworkCallback extends ConnectivityManager.NetworkCallback {
        private NetworkCallback() {
        }

        @Override // android.net.ConnectivityManager.NetworkCallback
        public void onAvailable(Network network) {
            NetworkState networkState;
            super.onAvailable(network);
            if (NetworkMonitorManager.this.mContext != null) {
                int aPNType = NetworkMonitorManager.getAPNType(NetworkMonitorManager.this.mContext);
                if (aPNType == 0) {
                    networkState = NetworkState.NONE;
                } else if (aPNType == 1) {
                    networkState = NetworkState.WIFI;
                } else {
                    networkState = NetworkState.CELLULAR;
                }
                NetworkMonitorManager.this.postNetState(networkState);
            }
        }

        @Override // android.net.ConnectivityManager.NetworkCallback
        public void onLost(Network network) {
            super.onLost(network);
            NetworkMonitorManager.this.postNetState(NetworkState.NONE);
        }

        @Override // android.net.ConnectivityManager.NetworkCallback
        public void onLosing(Network network, int i) {
            super.onLosing(network, i);
        }

        @Override // android.net.ConnectivityManager.NetworkCallback
        public void onCapabilitiesChanged(Network network, NetworkCapabilities networkCapabilities) {
            super.onCapabilitiesChanged(network, networkCapabilities);
        }

        @Override // android.net.ConnectivityManager.NetworkCallback
        public void onLinkPropertiesChanged(Network network, LinkProperties linkProperties) {
            super.onLinkPropertiesChanged(network, linkProperties);
        }

        @Override // android.net.ConnectivityManager.NetworkCallback
        public void onUnavailable() {
            super.onUnavailable();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static int getAPNType(Context context) {
        if (context == null) {
            return 0;
        }
        ConnectivityManager connectivityManager = (ConnectivityManager) context.getSystemService("connectivity");
        NetworkInfo activeNetworkInfo = connectivityManager != null ? connectivityManager.getActiveNetworkInfo() : null;
        if (activeNetworkInfo == null) {
            return 0;
        }
        int type = activeNetworkInfo.getType();
        if (type == 1) {
            return 1;
        }
        if (type != 0) {
            return 0;
        }
        int subtype = activeNetworkInfo.getSubtype();
        TelephonyManager telephonyManager = (TelephonyManager) context.getSystemService("phone");
        if (telephonyManager == null) {
            return 0;
        }
        if (subtype == 13 && !telephonyManager.isNetworkRoaming()) {
            return 4;
        }
        if (subtype == 3 || subtype == 8) {
            return 3;
        }
        if (subtype == 5 && !telephonyManager.isNetworkRoaming()) {
            return 3;
        }
        if (subtype == 1 || subtype == 2 || subtype != 4) {
            return 2;
        }
        telephonyManager.isNetworkRoaming();
        return 2;
    }
}
