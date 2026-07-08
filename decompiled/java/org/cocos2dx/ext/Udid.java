package org.cocos2dx.ext;

import android.app.backup.BackupManager;
import android.app.backup.RestoreObserver;
import android.content.Context;
import android.content.SharedPreferences;
import android.net.wifi.WifiManager;
import android.os.Build;
import android.provider.Settings;
import android.text.TextUtils;
import android.util.Log;
import androidx.core.content.ContextCompat;
import com.facebook.internal.security.CertificateUtil;
import com.hcg.cok.StorageAdapter;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.UUID;
import org.hcg.IF.IF;
import org.hcg.stac.empire.publish.IPublishChannel;

/* JADX INFO: loaded from: classes7.dex */
public class Udid {
    public static final String EXT_PACK = "EXT";
    private static final String KEY_UUID = "uuid";
    public static final String PREFS_NAME = "cok_openudid_prefs";
    public static final String PREFS_PACKNAME = "cok_openpackudid_prefs";
    public static final String PREF_KEY = "cok_openudid";
    public static final String PREF_PACKKEY = "cok_openpackudid";
    public static final String SAVE_TO_CLOUD_PRE = "user_preferences_new";
    public static boolean isNewInstallDevice;

    public static String getUuid() {
        try {
            return Settings.System.getString(Jni.getGameActivity().getContentResolver(), KEY_UUID);
        } catch (Exception e) {
            System.out.println("zym getUuid error!" + e.getMessage());
            return "";
        }
    }

    public static String getPackUuid(String str) {
        try {
            return Settings.System.getString(Jni.getGameActivity().getContentResolver(), str);
        } catch (Exception e) {
            System.out.println("zym getPackUuid error!" + e.getMessage());
            return "";
        }
    }

    public static String getUuidNew() {
        SharedPreferences sharedPreferences = Jni.getGameActivity().getSharedPreferences(PREFS_NAME, 0);
        if (sharedPreferences == null || sharedPreferences.getString(PREF_KEY, "") == null || sharedPreferences.getString(PREF_KEY, "").trim().length() <= 0) {
            return "";
        }
        return sharedPreferences.getString(PREF_KEY, "");
    }

    public static String getPackUuidNew() {
        SharedPreferences sharedPreferences = Jni.getGameActivity().getSharedPreferences(PREFS_PACKNAME, 0);
        if (sharedPreferences == null || sharedPreferences.getString(PREF_PACKKEY, "") == null || sharedPreferences.getString(PREF_PACKKEY, "").trim().length() <= 0) {
            return "";
        }
        return sharedPreferences.getString(PREF_PACKKEY, "");
    }

    public static String getUuidNewFromSdCard(String str) throws Throwable {
        FileInputStream fileInputStream;
        if (StorageAdapter.shouldUseAndroidElevenMode() || ContextCompat.checkSelfPermission(Jni.getGameActivity(), "android.permission.READ_EXTERNAL_STORAGE") == 0) {
            System.out.println("user has the permission READ_EXTERNAL_STORAGE!");
            FileInputStream fileInputStream2 = null;
            try {
                try {
                    fileInputStream = new FileInputStream(StorageAdapter.getPublicStorageDirectory().getPath() + "/system/identity/" + Jni.getGameActivity().getPackageName() + str);
                } catch (Throwable th) {
                    th = th;
                }
            } catch (FileNotFoundException e) {
                e = e;
            } catch (IOException e2) {
                e = e2;
            }
            try {
                byte[] bArr = new byte[fileInputStream.available()];
                fileInputStream.read(bArr);
                String str2 = new String(bArr);
                try {
                    fileInputStream.close();
                } catch (Throwable unused) {
                }
                return str2;
            } catch (FileNotFoundException e3) {
                e = e3;
                fileInputStream2 = fileInputStream;
                e.printStackTrace();
                try {
                    fileInputStream2.close();
                    return "";
                } catch (Throwable unused2) {
                    return "";
                }
            } catch (IOException e4) {
                e = e4;
                fileInputStream2 = fileInputStream;
                e.printStackTrace();
                fileInputStream2.close();
                return "";
            } catch (Throwable th2) {
                th = th2;
                fileInputStream2 = fileInputStream;
                try {
                    fileInputStream2.close();
                } catch (Throwable unused3) {
                }
                throw th;
            }
        }
        System.out.println("user not has the permission READ_EXTERNAL_STORAGE!");
        return "";
    }

    public static void saveUid(String str) {
        try {
            if (ContextCompat.checkSelfPermission(Jni.getGameActivity(), "android.permission.WRITE_SETTINGS") == 0) {
                Settings.System.putString(Jni.getGameActivity().getContentResolver(), KEY_UUID, str);
            } else {
                System.out.println("save no WRITE_SETTINGS permission:" + str);
            }
        } catch (Exception unused) {
            System.out.println("zym saveUid error!");
        }
    }

    public static void savePackUid(String str, String str2) {
        try {
            Settings.System.putString(Jni.getGameActivity().getContentResolver(), str, str2);
        } catch (Exception unused) {
            System.out.println("zym savePackUid error!");
        }
    }

    public static void saveUidNew(String str) {
        if (str != null) {
            try {
                SharedPreferences.Editor editorEdit = Jni.getGameActivity().getSharedPreferences(PREFS_NAME, 0).edit();
                editorEdit.putString(PREF_KEY, str);
                boolean zCommit = editorEdit.commit();
                Boolean.valueOf(zCommit).getClass();
                if (zCommit) {
                    return;
                }
                saveUidNew(str);
            } catch (Exception unused) {
            }
        }
    }

    public static void savePackUidNew(String str) {
        if (str != null) {
            try {
                SharedPreferences.Editor editorEdit = Jni.getGameActivity().getSharedPreferences(PREFS_PACKNAME, 0).edit();
                editorEdit.putString(PREF_PACKKEY, str);
                boolean zCommit = editorEdit.commit();
                Boolean.valueOf(zCommit).getClass();
                if (zCommit) {
                    return;
                }
                savePackUidNew(str);
            } catch (Exception unused) {
            }
        }
    }

    public static boolean saveNewUuidToSDCard(String str, String str2) throws Throwable {
        FileOutputStream fileOutputStream;
        if (str == null) {
            return false;
        }
        System.out.println("saveNewUuidToSDCard:" + str);
        if (!StorageAdapter.shouldUseAndroidElevenMode() && ContextCompat.checkSelfPermission(Jni.getGameActivity(), "android.permission.WRITE_EXTERNAL_STORAGE") != 0) {
            return true;
        }
        System.out.println("have WRITE_EXTERNAL_STORAGE");
        String str3 = Jni.getGameActivity().getPackageName() + str2;
        File file = new File(StorageAdapter.getPublicStorageDirectory().getPath() + "/system/identity");
        if (!file.exists()) {
            file.mkdirs();
        }
        File file2 = new File(file.getPath(), str3);
        file2.getAbsolutePath();
        FileOutputStream fileOutputStream2 = null;
        try {
            try {
                try {
                    fileOutputStream = new FileOutputStream(file2);
                } catch (Throwable th) {
                    th = th;
                }
            } catch (FileNotFoundException e) {
                e = e;
            } catch (IOException e2) {
                e = e2;
            }
            try {
                fileOutputStream.write(str.getBytes());
                fileOutputStream.close();
            } catch (FileNotFoundException e3) {
                e = e3;
                fileOutputStream2 = fileOutputStream;
                file2.delete();
                e.printStackTrace();
                fileOutputStream2.close();
            } catch (IOException e4) {
                e = e4;
                fileOutputStream2 = fileOutputStream;
                file2.delete();
                e.printStackTrace();
                fileOutputStream2.close();
            } catch (Throwable th2) {
                th = th2;
                fileOutputStream2 = fileOutputStream;
                try {
                    fileOutputStream2.close();
                } catch (Throwable unused) {
                }
                throw th;
            }
            return true;
        } catch (Throwable unused2) {
            return true;
        }
    }

    public static String getPacketUid() throws Throwable {
        String publishChannel = IF.getInstance().getPublishImpl().getPublishChannel();
        String packUuid = getPackUuid(publishChannel);
        System.out.println("getPacketUid1:" + publishChannel + packUuid);
        if (TextUtils.isEmpty(packUuid) && useNewPackUuid()) {
            packUuid = getPackUuidNew();
            if (TextUtils.isEmpty(packUuid)) {
                packUuid = getUuidNewFromSdCard(EXT_PACK);
                System.out.println("getUuidNewFromSdCard:" + packUuid);
                if (!TextUtils.isEmpty(packUuid)) {
                    savePackUidNew(packUuid);
                }
            }
            if (ContextCompat.checkSelfPermission(Jni.getGameActivity(), "android.permission.WRITE_SETTINGS") == 0) {
                System.out.println("canSAVE getPacketUid22:" + packUuid);
                savePackUid(publishChannel, packUuid);
            } else {
                System.out.println("save no WRITE_SETTINGS permission:" + packUuid);
            }
        }
        if (!TextUtils.isEmpty(packUuid)) {
            return packUuid;
        }
        System.out.println("getPacketUid3 empty:" + packUuid);
        isNewInstallDevice = true;
        if (useNewPackUuid()) {
            String strGenerateUUIDNew = generateUUIDNew(Jni.getGameActivity());
            System.out.println("getPacketUid4 generateUUIDNew:" + strGenerateUUIDNew);
            if (TextUtils.isEmpty(strGenerateUUIDNew)) {
                return getPacketUid();
            }
            System.out.println("savePackUidNew6:" + strGenerateUUIDNew);
            savePackUidNew(strGenerateUUIDNew);
            saveNewUuidToSDCard(strGenerateUUIDNew, EXT_PACK);
            return strGenerateUUIDNew;
        }
        String strGenerateUUID = generateUUID(Jni.getGameActivity(), EXT_PACK);
        System.out.println("savePackUid5:" + strGenerateUUID);
        savePackUid(publishChannel, strGenerateUUID);
        return strGenerateUUID;
    }

    public static void SaveWholePacketUid(String str) throws Throwable {
        String publishChannel = IF.getInstance().getPublishImpl().getPublishChannel();
        if (useNewPackUuid()) {
            System.out.println("SaveWholePacketNewUid:" + str);
            savePackUidNew(str);
            saveNewUuidToSDCard(str, EXT_PACK);
            return;
        }
        System.out.println("saveWholePackUid:" + str);
        savePackUid(publishChannel, str);
    }

    public static void SaveOldtUid(String str) throws Throwable {
        if (useNewUuid()) {
            System.out.println("SaveOldtUid new:" + str);
            saveUidNew(str);
            saveNewUuidToSDCard(str, "");
            return;
        }
        saveNewUuidToSDCard(str, "");
        System.out.println("SaveOldtUid:" + str);
        saveUid(str);
    }

    public static String readPacketUid() throws Throwable {
        String publishChannel = IF.getInstance().getPublishImpl().getPublishChannel();
        String packUuid = getPackUuid(publishChannel);
        System.out.println("readPacketUid1:" + publishChannel + CertificateUtil.DELIMITER + packUuid);
        if (!TextUtils.isEmpty(packUuid) || !useNewPackUuid()) {
            return packUuid;
        }
        String packUuidNew = getPackUuidNew();
        if (TextUtils.isEmpty(packUuidNew)) {
            String uuidNewFromSdCard = getUuidNewFromSdCard(EXT_PACK);
            System.out.println("readUuidNewFromSdCard:" + uuidNewFromSdCard);
            return uuidNewFromSdCard;
        }
        System.out.println("readUuidNew:" + packUuidNew);
        return packUuidNew;
    }

    public static String readUid() throws Throwable {
        String uuid = getUuid();
        System.out.println("readUid1:" + uuid);
        if (!TextUtils.isEmpty(uuid)) {
            return uuid;
        }
        if (useNewUuid()) {
            String uuidNew = getUuidNew();
            if (TextUtils.isEmpty(uuidNew)) {
                String uuidNewFromSdCard = getUuidNewFromSdCard("");
                System.out.println("getUuidNewFromSdCard:" + uuidNewFromSdCard);
                return uuidNewFromSdCard;
            }
            System.out.println("readUuidNew:" + uuidNew);
            return uuidNew;
        }
        return getUuidNewFromSdCard("");
    }

    public static String getUid() throws Throwable {
        String uuid = getUuid();
        Log.e("getUid", "## getUid=" + uuid);
        if (TextUtils.isEmpty(uuid) && useNewUuid()) {
            uuid = getUuidNew();
            if (TextUtils.isEmpty(uuid)) {
                uuid = getUuidNewFromSdCard("");
                System.out.println("## getUuidNewFromSdCard:" + uuid);
                if (!TextUtils.isEmpty(uuid)) {
                    saveUidNew(uuid);
                }
            }
            saveUid(uuid);
        }
        if (TextUtils.isEmpty(uuid)) {
            System.out.println("## getUid3 empty:" + uuid);
            isNewInstallDevice = true;
            if (useNewUuid()) {
                uuid = generateUUIDNew(Jni.getGameActivity());
                System.out.println("## getUid4 generateUUIDNew:" + uuid);
                if (TextUtils.isEmpty(uuid)) {
                    return getUid();
                }
                System.out.println("## saveUidNew6:" + uuid);
                saveUidNew(uuid);
                saveNewUuidToSDCard(uuid, "");
            } else {
                uuid = getUuidNewFromSdCard("");
                if (TextUtils.isEmpty(uuid)) {
                    uuid = generateUUID(Jni.getGameActivity(), "");
                    saveNewUuidToSDCard(uuid, "");
                }
                System.out.println("## saveUid5:" + uuid);
                saveUid(uuid);
            }
        }
        if (ContextCompat.checkSelfPermission(Jni.getGameActivity(), "android.permission.WRITE_SETTINGS") == 0 && uuid.equals("-020000000000")) {
            uuid = generateUUIDNew(Jni.getGameActivity());
            saveUid(uuid);
            saveNewUuidToSDCard(uuid, "");
            System.out.println("## saveUid setting:" + uuid);
        }
        if (ContextCompat.checkSelfPermission(Jni.getGameActivity(), "android.permission.WRITE_EXTERNAL_STORAGE") == 0 && uuid.equals("-020000000000")) {
            uuid = getUuidNewFromSdCard("");
            if (uuid.equals("-020000000000") || TextUtils.isEmpty(uuid)) {
                System.out.println("## saveUid9:" + uuid);
                uuid = generateUUIDNew(Jni.getGameActivity());
                saveUid(uuid);
                saveNewUuidToSDCard(uuid, "");
            }
            System.out.println("## saveUid sdcard:" + uuid);
        }
        if (!uuid.equals("-020000000000") && !TextUtils.isEmpty(uuid)) {
            return uuid;
        }
        String uuidNewFromSdCard = getUuidNewFromSdCard("");
        System.out.println("## saveUid10:" + uuidNewFromSdCard);
        String strGenerateUUIDNew = generateUUIDNew(Jni.getGameActivity());
        saveUid(strGenerateUUIDNew);
        saveNewUuidToSDCard(strGenerateUUIDNew, "");
        return strGenerateUUIDNew;
    }

    /* JADX WARN: Removed duplicated region for block: B:20:0x0097  */
    /* JADX WARN: Removed duplicated region for block: B:30:0x00d8  */
    /* JADX WARN: Removed duplicated region for block: B:34:0x00ed  */
    /* JADX WARN: Removed duplicated region for block: B:37:0x00f2  */
    /* JADX WARN: Removed duplicated region for block: B:38:0x00f4  */
    /* JADX WARN: Removed duplicated region for block: B:40:0x00fa  */
    /* JADX WARN: Removed duplicated region for block: B:41:0x00fc  */
    /* JADX WARN: Removed duplicated region for block: B:44:0x0103  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String generateUUID(android.content.Context r7, java.lang.String r8) {
        /*
            Method dump skipped, instruction units count: 312
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.cocos2dx.ext.Udid.generateUUID(android.content.Context, java.lang.String):java.lang.String");
    }

    public static String generateUUIDNew(Context context) {
        String uuidNew = getUuidNew();
        if (!uuidNew.equals("")) {
            return uuidNew;
        }
        String strReplaceAll = UUID.randomUUID().toString().replaceAll("-", "");
        String deviceInfo = getDeviceInfo();
        if (TextUtils.isEmpty(deviceInfo)) {
            return strReplaceAll;
        }
        return strReplaceAll + "," + deviceInfo;
    }

    public static String getMacAddr(Context context) {
        if (!IF.isPrivacyAgreed) {
            return "";
        }
        return ((WifiManager) context.getApplicationContext().getSystemService("wifi")).getConnectionInfo().getMacAddress();
    }

    public static String getUidForCpb() {
        return KEY_UUID;
    }

    public static String SHA1(String str) {
        try {
            MessageDigest messageDigest = MessageDigest.getInstance("SHA-1");
            messageDigest.update(str.getBytes());
            return toHexString(messageDigest.digest());
        } catch (NoSuchAlgorithmException e) {
            e.printStackTrace();
            return "";
        }
    }

    public static String toHexString(byte[] bArr) {
        if (bArr == null) {
            return null;
        }
        StringBuilder sb = new StringBuilder(bArr.length * 2);
        for (byte b : bArr) {
            String string = Integer.toString(b & 255, 16);
            if (string.length() == 1) {
                string = "0" + string;
            }
            sb.append(string);
        }
        return sb.toString();
    }

    public static boolean useNewUuid() {
        String publishChannel = IF.getInstance().getPublishImpl().getPublishChannel();
        if (Build.VERSION.SDK_INT > 22) {
            return IPublishChannel.PUBLISH_GLOBAL.equals(publishChannel) || IPublishChannel.PUBLISH_BETA.equals(publishChannel);
        }
        return false;
    }

    public static boolean useNewPackUuid() {
        return Build.VERSION.SDK_INT > 22;
    }

    private static String getDeviceInfo() {
        return Build.MODEL + Build.BOARD + Build.ID;
    }

    public static void saveDataToCloud() throws Throwable {
        String uid = getUid();
        SharedPreferences.Editor editorEdit = Jni.getGameActivity().getSharedPreferences(SAVE_TO_CLOUD_PRE, 0).edit();
        editorEdit.putString(Build.MODEL, uid);
        editorEdit.commit();
        Native.nativeSetConfig("saveDataToCloud", uid);
        try {
            new BackupManager(Jni.getGameActivity()).dataChanged();
        } catch (Exception e) {
            e.printStackTrace();
        }
        System.out.println("save data to cloud:" + uid);
        String publishChannel = IF.getInstance().getPublishImpl().getPublishChannel();
        IF.getInstance().getPublishImpl();
        if (publishChannel == "amazon") {
            saveNewUuidToSDCard(uid, EXT_PACK);
        } else {
            saveNewUuidToSDCard(uid, "");
        }
    }

    public static void getDataFromCloud() {
        System.out.println("data backup get start");
        try {
            new BackupManager(Jni.getGameActivity()).requestRestore(new RestoreObserver() { // from class: org.cocos2dx.ext.Udid.1
                @Override // android.app.backup.RestoreObserver
                public void restoreFinished(int i) {
                    String strValueOf;
                    System.out.println("data backup get back");
                    if (i == 0) {
                        strValueOf = Udid.getUidFromCloudSharedPreferences();
                        if (strValueOf.equals("")) {
                            System.out.println("data backup get back0");
                        } else {
                            if (Udid.useNewUuid()) {
                                Udid.saveUidNew(strValueOf);
                            }
                            System.out.println("data backup get back" + strValueOf);
                        }
                    } else {
                        strValueOf = String.valueOf(i);
                        System.out.println("data backup get back" + strValueOf);
                    }
                    Native.nativeSetConfig("getDataFromCloud", strValueOf);
                }
            });
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static String getUidFromCloudSharedPreferences() {
        SharedPreferences sharedPreferences = Jni.getGameActivity().getSharedPreferences(SAVE_TO_CLOUD_PRE, 0);
        String str = Build.MODEL;
        String string = "";
        if (sharedPreferences != null && sharedPreferences.getString(str, "") != null && sharedPreferences.getString(str, "").trim().length() > 0) {
            string = sharedPreferences.getString(str, "");
            Log.d("CloudSharedPreferences", "data is" + string);
        }
        System.out.println("getUidFromCloudSharedPreferences : " + string);
        return string;
    }
}
