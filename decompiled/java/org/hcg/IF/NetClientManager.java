package org.hcg.IF;

import android.util.Log;
import androidx.core.app.ActivityCompat;
import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.entities.data.SFSArray;
import com.smartfoxserver.v2.entities.data.SFSObject;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.Vector;
import org.hcg.util.AOEUtil;

/* JADX INFO: loaded from: classes7.dex */
public class NetClientManager {
    public static Map netClientCache = new HashMap();

    public static String createNewNetClient() {
        NetClient netClient = new NetClient();
        netClientCache.put(netClient.uid, netClient);
        return netClient.uid;
    }

    public static void releaseNetClient(String str) {
        netClientCache.remove(str);
    }

    public static boolean connect(String str, String str2, int i, String str3) {
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).connect(str2, i, str3);
    }

    public static boolean send(String str, String str2, ISFSObject iSFSObject) {
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).send(str2, iSFSObject);
    }

    public static boolean send1(String str, String str2, ISFSObject iSFSObject) {
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).send1(str2, iSFSObject);
    }

    public static boolean isConnected(String str) {
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).isConnected();
    }

    public static boolean login(String str, ISFSObject iSFSObject, String str2, String str3) {
        Log.d("Net", "COK Net login uid:" + str + " username:" + str2 + "  pass:" + str3);
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).login(iSFSObject, str2, str3);
    }

    public static boolean disconnect(String str) {
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).disconnect();
    }

    public static boolean logout(String str) {
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).isConnected();
    }

    public static boolean setBlueBox(String str, boolean z) {
        Object obj = netClientCache.get(str);
        if (obj == null || !(obj instanceof NetClient)) {
            return false;
        }
        return ((NetClient) obj).setBlueBox(z);
    }

    public static boolean checkPermission() {
        return ActivityCompat.checkSelfPermission(IF.getInstance(), "android.permission.INTERNET") == 0;
    }

    public static ISFSObject getSFSObject() {
        return new SFSObject();
    }

    public static ISFSArray getSFSArray() {
        return new SFSArray();
    }

    public static Collection<Integer> getIntArray() {
        return new Vector();
    }

    public static void addToIntArray(Collection<Integer> collection, int i) {
        collection.add(Integer.valueOf(i));
    }

    public static boolean isNetWorkOK() {
        return AOEUtil.isNetworkAvailable(IF.getInstance());
    }

    public static boolean ReceveObj(String str, ISFSObject iSFSObject) {
        Object obj = netClientCache.get(str);
        System.out.println("zym ReceveObj1");
        if (obj != null && (obj instanceof NetClient)) {
            System.out.println("zym ReceveObj2");
            ((NetClient) obj).ReceveObj(iSFSObject);
            return true;
        }
        System.out.println("zym ReceveObj4");
        return true;
    }
}
