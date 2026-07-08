package com.ksyun.ks3.auth;

import android.text.TextUtils;
import android.util.Base64;
import android.util.Log;
import com.facebook.internal.security.CertificateUtil;
import com.ksyun.ks3.model.acl.Authorization;
import com.ksyun.ks3.services.request.Ks3HttpRequest;
import com.ksyun.ks3.util.ByteUtil;
import com.ksyun.ks3.util.Constants;
import com.ksyun.ks3.util.StringUtils;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.security.SignatureException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.Locale;
import java.util.Map;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/* JADX INFO: loaded from: classes5.dex */
public class AuthUtils {
    private static final String HMAC_SHA1_ALGORITHM = "HmacSHA1";

    public static String calcAuthorization(Authorization authorization, Ks3HttpRequest ks3HttpRequest) throws SignatureException {
        return "KSS " + authorization.getAccessKeyId() + CertificateUtil.DELIMITER + calcSignature(authorization.getAccessKeySecret(), ks3HttpRequest);
    }

    private static String calcSignature(String str, Ks3HttpRequest ks3HttpRequest) throws SignatureException {
        String strCanonicalizedKSSResource = CanonicalizedKSSResource(ks3HttpRequest);
        String string = ks3HttpRequest.getHttpMethod().toString();
        String contentMD5 = ks3HttpRequest.getContentMD5();
        String contentType = ks3HttpRequest.getContentType();
        String date = ks3HttpRequest.getDate();
        ArrayList arrayList = new ArrayList();
        arrayList.addAll(Arrays.asList(string, contentMD5, contentType, date));
        String strTrim = CanonicalizedKSSHeaders(ks3HttpRequest).trim();
        if (strTrim != null && !strTrim.equals("")) {
            arrayList.add(strTrim);
        }
        arrayList.add(strCanonicalizedKSSResource);
        String strJoin = StringUtils.join(arrayList.toArray(), "\n");
        String strCalculateRFC2104HMAC = calculateRFC2104HMAC(strJoin, str);
        Log.d(Constants.LOG_TAG, "signStr = " + strJoin);
        return strCalculateRFC2104HMAC;
    }

    public static String calcAuthToken(String str, String str2, String str3, String str4, String str5, String str6, String str7, String str8) throws SignatureException {
        ArrayList arrayList = new ArrayList();
        arrayList.addAll(Arrays.asList(str, str4, str2, str3));
        if (str6 != null && !str6.equals("")) {
            arrayList.add(str6);
        }
        arrayList.add(str5);
        return "KSS " + str7 + CertificateUtil.DELIMITER + calculateRFC2104HMAC(StringUtils.join(arrayList.toArray(), "\n"), str8);
    }

    public static String CanonicalizedKSSResource(Ks3HttpRequest ks3HttpRequest) {
        String strEncode;
        String bucketname = ks3HttpRequest.getBucketname();
        String objectkey = ks3HttpRequest.getObjectkey();
        StringBuffer stringBuffer = new StringBuffer("/");
        if (!TextUtils.isEmpty(bucketname)) {
            stringBuffer.append(bucketname).append("/");
        }
        if (!TextUtils.isEmpty(objectkey)) {
            try {
                strEncode = URLEncoder.encode(objectkey, "UTF-8");
            } catch (UnsupportedEncodingException e) {
                e.printStackTrace();
                strEncode = null;
            }
            stringBuffer.append(strEncode.replace("//", "/%2F"));
        }
        String string = stringBuffer.toString();
        String paramsToSign = ks3HttpRequest.getParamsToSign();
        if (paramsToSign == null || paramsToSign.equals("")) {
            return string;
        }
        return String.valueOf(string) + "?" + paramsToSign;
    }

    public static String CanonicalizedKSSHeaders(Ks3HttpRequest ks3HttpRequest) {
        Map<String, String> header = ks3HttpRequest.getHeader();
        ArrayList arrayList = new ArrayList();
        for (String str : header.keySet()) {
            if (str.toLowerCase(Locale.US).startsWith("x-kss")) {
                arrayList.add(str);
            }
        }
        Collections.sort(arrayList, new Comparator<String>() { // from class: com.ksyun.ks3.auth.AuthUtils.1
            @Override // java.util.Comparator
            public int compare(String str2, String str3) {
                return ByteUtil.compareTo(str2.getBytes(), str3.toString().getBytes());
            }
        });
        StringBuffer stringBuffer = new StringBuffer();
        for (int i = 0; i < arrayList.size(); i++) {
            stringBuffer.append(String.valueOf((String) arrayList.get(i)) + CertificateUtil.DELIMITER + header.get((String) arrayList.get(i)));
            if (i < arrayList.size() - 1) {
                stringBuffer.append("\n");
            }
        }
        Log.d(Constants.LOG_TAG, "header signer str = " + stringBuffer.toString());
        return stringBuffer.toString();
    }

    public static String calculateRFC2104HMAC(String str, String str2) throws SignatureException {
        try {
            SecretKeySpec secretKeySpec = new SecretKeySpec(str2.getBytes(), "HmacSHA1");
            Mac mac = Mac.getInstance("HmacSHA1");
            mac.init(secretKeySpec);
            return Base64.encodeToString(mac.doFinal(str.getBytes()), 0);
        } catch (Exception e) {
            throw new SignatureException("Failed to generate HMAC : " + e);
        }
    }
}
