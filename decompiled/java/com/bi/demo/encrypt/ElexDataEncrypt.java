package com.bi.demo.encrypt;

import android.text.TextUtils;
import android.util.Log;
import com.amazonaws.services.s3.internal.crypto.JceEncryptionConstants;
import com.bi.demo.mode.Config;
import com.facebook.internal.security.CertificateUtil;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ElexDataEncrypt {
    public static final String ENCRYPTED_KEY = "encryptedKey";
    public static final String ENCRYPTED_KEY_VERSION = "keyVersion";
    public static final String ENCRYPT_DATA = "encryptData";
    private static final String TAG = "ElexDataAnalytics.ElexDataEncrypt";
    private static final Map<String, ElexDataEncrypt> sInstances = new HashMap();
    private final List<IElexEncrypt> mEncrypts;
    private IElexEncrypt mTAEncrypt;

    public static ElexDataEncrypt createInstance(String token) {
        ElexDataEncrypt elexDataEncrypt;
        Map<String, ElexDataEncrypt> map = sInstances;
        synchronized (map) {
            elexDataEncrypt = map.get(token);
            if (elexDataEncrypt == null) {
                elexDataEncrypt = new ElexDataEncrypt();
                map.put(token, elexDataEncrypt);
            }
        }
        return elexDataEncrypt;
    }

    public static ElexDataEncrypt getInstance(String token) {
        ElexDataEncrypt elexDataEncrypt;
        Map<String, ElexDataEncrypt> map = sInstances;
        synchronized (map) {
            elexDataEncrypt = map.get(token);
        }
        return elexDataEncrypt;
    }

    private ElexDataEncrypt() {
        ArrayList arrayList = new ArrayList();
        this.mEncrypts = arrayList;
        arrayList.add(new ElexRSAEncrypt());
    }

    public JSONObject encryptTrackData(JSONObject json) {
        try {
            if (TextUtils.isEmpty(Config.publicKey)) {
                return json;
            }
            ElexSecreteKey elexSecreteKey = new ElexSecreteKey();
            elexSecreteKey.publicKey = Config.publicKey;
            elexSecreteKey.version = Config.keyVersion;
            elexSecreteKey.symmetricEncryption = JceEncryptionConstants.SYMMETRIC_KEY_ALGORITHM;
            elexSecreteKey.asymmetricEncryption = "RSA";
            if (isSecretKeyNull(elexSecreteKey)) {
                return json;
            }
            if (!isMatchEncryptType(this.mTAEncrypt, elexSecreteKey)) {
                this.mTAEncrypt = getEncryptListener(elexSecreteKey);
            }
            if (this.mTAEncrypt == null) {
                return json;
            }
            String strSubstring = elexSecreteKey.publicKey;
            if (strSubstring.startsWith("EC:")) {
                strSubstring = strSubstring.substring(strSubstring.indexOf(CertificateUtil.DELIMITER) + 1);
            }
            String strEncryptSymmetricKey = this.mTAEncrypt.encryptSymmetricKey(strSubstring);
            if (TextUtils.isEmpty(strEncryptSymmetricKey)) {
                return json;
            }
            String strEncryptDataEvent = this.mTAEncrypt.encryptDataEvent(json.toString());
            if (TextUtils.isEmpty(strEncryptDataEvent)) {
                return json;
            }
            if (Config.debug) {
                Log.i("DMZ", "encryptedKey===" + strEncryptSymmetricKey);
            }
            if (Config.debug) {
                Log.i("DMZ", "encryptData===" + strEncryptDataEvent);
            }
            JSONObject jSONObject = new JSONObject();
            jSONObject.put(ENCRYPTED_KEY, strEncryptSymmetricKey);
            jSONObject.put(ENCRYPTED_KEY_VERSION, elexSecreteKey.version);
            jSONObject.put(ENCRYPT_DATA, strEncryptDataEvent);
            return jSONObject;
        } catch (Exception unused) {
            return json;
        }
    }

    private boolean isSecretKeyNull(ElexSecreteKey secreteKey) {
        return secreteKey == null || TextUtils.isEmpty(secreteKey.publicKey);
    }

    boolean isMatchEncryptType(IElexEncrypt listener, ElexSecreteKey secreteKey) {
        return (listener == null || isSecretKeyNull(secreteKey) || isEncryptorTypeNull(listener) || !listener.asymmetricEncryptType().equals(secreteKey.asymmetricEncryption) || !listener.symmetricEncryptType().equals(secreteKey.symmetricEncryption)) ? false : true;
    }

    private boolean isEncryptorTypeNull(IElexEncrypt mEncrypt) {
        return TextUtils.isEmpty(mEncrypt.asymmetricEncryptType()) || TextUtils.isEmpty(mEncrypt.symmetricEncryptType());
    }

    IElexEncrypt getEncryptListener(ElexSecreteKey secreteKey) {
        if (isSecretKeyNull(secreteKey)) {
            return null;
        }
        for (IElexEncrypt iElexEncrypt : this.mEncrypts) {
            if (iElexEncrypt != null && isMatchEncryptType(iElexEncrypt, secreteKey)) {
                return iElexEncrypt;
            }
        }
        return null;
    }
}
