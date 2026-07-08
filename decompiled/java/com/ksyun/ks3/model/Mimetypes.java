package com.ksyun.ks3.model;

import android.util.Log;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.ksyun.ks3.util.Constants;
import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.HashMap;
import java.util.StringTokenizer;

/* JADX INFO: loaded from: classes5.dex */
public class Mimetypes {
    public static final String MIMETYPE_GZIP = "application/x-gzip";
    public static final String MIMETYPE_HTML = "text/html";
    public static final String MIMETYPE_OCTET_STREAM = "application/octet-stream";
    public static final String MIMETYPE_XML = "application/xml";
    private static Mimetypes mimetypes;
    private HashMap<String, String> extensionToMimetypeMap = new HashMap<>();

    private Mimetypes() {
    }

    public static synchronized Mimetypes getInstance() {
        String str;
        String str2;
        Mimetypes mimetypes2 = mimetypes;
        if (mimetypes2 != null) {
            return mimetypes2;
        }
        Mimetypes mimetypes3 = new Mimetypes();
        mimetypes = mimetypes3;
        InputStream resourceAsStream = mimetypes3.getClass().getResourceAsStream("/assets/mime.types");
        if (resourceAsStream != null) {
            try {
                try {
                    mimetypes.loadAndReplaceMimetypes(resourceAsStream);
                    try {
                        resourceAsStream.close();
                    } catch (IOException unused) {
                        str = Constants.GLOBLE_LOG_TAG;
                        str2 = "Failed to close inputstream";
                        Log.d(str, str2);
                    }
                } catch (IOException unused2) {
                    str = Constants.GLOBLE_LOG_TAG;
                    str2 = "Failed to close inputstream";
                }
            } catch (IOException unused3) {
                resourceAsStream.close();
            } catch (Throwable th) {
                try {
                    resourceAsStream.close();
                } catch (IOException unused4) {
                    Log.d(Constants.GLOBLE_LOG_TAG, "Failed to close inputstream");
                }
                throw th;
            }
        } else {
            Log.w(Constants.GLOBLE_LOG_TAG, "Unable to find 'mime.types' file in classpath");
        }
        return mimetypes;
    }

    public void loadAndReplaceMimetypes(InputStream inputStream) throws IOException {
        BufferedReader bufferedReader = new BufferedReader(new InputStreamReader(inputStream));
        while (true) {
            String line = bufferedReader.readLine();
            if (line == null) {
                return;
            }
            String strTrim = line.trim();
            if (!strTrim.startsWith("#") && strTrim.length() != 0) {
                StringTokenizer stringTokenizer = new StringTokenizer(strTrim, " \t");
                if (stringTokenizer.countTokens() > 1) {
                    String strNextToken = stringTokenizer.nextToken();
                    while (stringTokenizer.hasMoreTokens()) {
                        this.extensionToMimetypeMap.put(stringTokenizer.nextToken().toLowerCase(), strNextToken);
                    }
                }
            }
        }
    }

    public String getMimetype(String str) {
        int i;
        int iLastIndexOf = str.lastIndexOf(InstructionFileId.DOT);
        if (iLastIndexOf > 0 && (i = iLastIndexOf + 1) < str.length()) {
            String lowerCase = str.substring(i).toLowerCase();
            if (this.extensionToMimetypeMap.keySet().contains(lowerCase)) {
                return this.extensionToMimetypeMap.get(lowerCase);
            }
            return "application/octet-stream";
        }
        return "application/octet-stream";
    }

    public String getMimetype(File file) {
        return getMimetype(file.getName());
    }
}
