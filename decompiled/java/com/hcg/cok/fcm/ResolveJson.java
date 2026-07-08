package com.hcg.cok.fcm;

import android.content.Context;
import android.util.Log;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.HashMap;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
public class ResolveJson {
    private static HashMap<String, String> hashMap = new HashMap<>();

    protected static HashMap<String, String> resolve(Context context, String str) {
        InputStream inputStreamOpen;
        ByteArrayOutputStream byteArrayOutputStream;
        byte[] bArr;
        try {
            inputStreamOpen = context.getResources().getAssets().open(str);
            byteArrayOutputStream = new ByteArrayOutputStream();
            bArr = new byte[1024];
        } catch (Exception e) {
            e.printStackTrace();
        }
        while (true) {
            int i = inputStreamOpen.read(bArr);
            if (i == -1) {
                break;
            }
            byteArrayOutputStream.write(bArr, 0, i);
            return hashMap;
        }
        byteArrayOutputStream.flush();
        createHashMap(new String(byteArrayOutputStream.toByteArray(), "ISO-8859-1"));
        byteArrayOutputStream.close();
        inputStreamOpen.close();
        return hashMap;
    }

    private static void createHashMap(String str) throws Exception {
        Log.d("COK_FCM", "fcm json string: " + str);
        JSONObject jSONObject = new JSONObject(str);
        JSONObject jSONObject2 = jSONObject.getJSONObject("project_info");
        JSONObject jSONObject3 = jSONObject.getJSONArray("client").getJSONObject(0);
        JSONObject jSONObject4 = jSONObject3.getJSONArray("api_key").getJSONObject(0);
        hashMap.put("ProjectId", jSONObject2.getString("project_id"));
        hashMap.put("ApiKey", jSONObject4.getString("current_key"));
        hashMap.put("ApplicationId", jSONObject3.getJSONObject("client_info").getString("mobilesdk_app_id"));
        hashMap.put("DatabaseUrl", jSONObject2.getString("firebase_url"));
        hashMap.put("GcmSenderId", jSONObject2.getString("project_number"));
    }
}
