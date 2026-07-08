package com.bi.demo.encrypt;

import android.text.TextUtils;
import android.util.Base64;
import android.util.Log;
import com.amazonaws.services.s3.internal.crypto.JceEncryptionConstants;
import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.spec.X509EncodedKeySpec;
import java.util.Random;
import javax.crypto.Cipher;
import javax.crypto.spec.SecretKeySpec;
import org.json.JSONArray;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public class ElexEncryptUtils {
    private static final String DEFAULT_CIPHER_ALGORITHM_AES = "AES/ECB/PKCS7Padding";
    private static final String DEFAULT_CIPHER_ALGORITHM_RSA = "RSA/ECB/PKCS1Padding";
    private static final String TAG = "ElexEncryptUtils";

    static String generateAESKey(int length) {
        Random random = new Random();
        StringBuffer stringBuffer = new StringBuffer();
        for (int i = 0; i < length; i++) {
            stringBuffer.append("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789".charAt(random.nextInt(62)));
        }
        return stringBuffer.toString();
    }

    static String rsaEncrypt(String publicKey, String content) {
        if (TextUtils.isEmpty(publicKey)) {
            Log.i(TAG, "PublicKey is null.");
            return null;
        }
        try {
            PublicKey publicKeyGeneratePublic = KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(Base64.decode(publicKey, 2)));
            Cipher cipher = Cipher.getInstance(DEFAULT_CIPHER_ALGORITHM_RSA);
            cipher.init(1, publicKeyGeneratePublic);
            return Base64.encodeToString(cipher.doFinal(content.getBytes()), 2);
        } catch (Exception e) {
            Log.d(TAG, "RSA加密失败:" + e.getMessage());
            return null;
        }
    }

    static String aesEncrypt(String key, String content) {
        if (key != null && content != null) {
            try {
                byte[] bytes = content.getBytes();
                SecretKeySpec secretKeySpec = new SecretKeySpec(key.getBytes(), JceEncryptionConstants.SYMMETRIC_KEY_ALGORITHM);
                Cipher cipher = Cipher.getInstance(DEFAULT_CIPHER_ALGORITHM_AES);
                cipher.init(1, secretKeySpec);
                return Base64.encodeToString(cipher.doFinal(bytes), 2);
            } catch (Exception e) {
                Log.d(TAG, "AES加密失败:" + e.getMessage());
            }
        }
        return null;
    }

    public static boolean hasEncryptedData(JSONArray array) {
        for (int i = 0; i < array.length(); i++) {
            try {
                if (isEncryptedData(array.getJSONObject(i))) {
                    return true;
                }
            } catch (Exception unused) {
            }
        }
        return false;
    }

    public static boolean isEncryptedData(JSONObject json) {
        return json != null && json.length() == 3 && json.has(ElexDataEncrypt.ENCRYPTED_KEY) && json.has(ElexDataEncrypt.ENCRYPTED_KEY_VERSION) && json.has(ElexDataEncrypt.ENCRYPT_DATA);
    }
}
