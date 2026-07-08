package com.elex.chatservice.util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.URL;
import java.net.URLConnection;
import sfs2x.client.core.SFSEvent;

/* JADX INFO: loaded from: classes3.dex */
public class HttpRequestUtil {
    public static String sendGet(String str, String str2) throws Throwable {
        String str3 = "";
        BufferedReader bufferedReader = null;
        try {
            try {
                try {
                    URLConnection uRLConnectionOpenConnection = new URL(str + "?" + str2).openConnection();
                    uRLConnectionOpenConnection.setRequestProperty("accept", "*/*");
                    uRLConnectionOpenConnection.setRequestProperty(SFSEvent.CONNECTION, "Keep-Alive");
                    uRLConnectionOpenConnection.setRequestProperty("user-agent", "Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.1;SV1)");
                    uRLConnectionOpenConnection.connect();
                    BufferedReader bufferedReader2 = new BufferedReader(new InputStreamReader(uRLConnectionOpenConnection.getInputStream()));
                    while (true) {
                        try {
                            String line = bufferedReader2.readLine();
                            if (line == null) {
                                break;
                            }
                            str3 = str3 + line;
                        } catch (Exception e) {
                            e = e;
                            bufferedReader = bufferedReader2;
                            LogUtil.printException(e, true);
                            if (bufferedReader != null) {
                                bufferedReader.close();
                            }
                            return str3;
                        } catch (Throwable th) {
                            th = th;
                            bufferedReader = bufferedReader2;
                            if (bufferedReader != null) {
                                try {
                                    bufferedReader.close();
                                } catch (Exception e2) {
                                    LogUtil.printException(e2);
                                }
                            }
                            throw th;
                        }
                    }
                    bufferedReader2.close();
                } catch (Exception e3) {
                    e = e3;
                }
            } catch (Throwable th2) {
                th = th2;
            }
        } catch (Exception e4) {
            LogUtil.printException(e4);
        }
        return str3;
    }

    /* JADX WARN: Removed duplicated region for block: B:42:0x009b A[Catch: IOException -> 0x0097, TRY_LEAVE, TryCatch #3 {IOException -> 0x0097, blocks: (B:38:0x0093, B:42:0x009b), top: B:48:0x0093 }] */
    /* JADX WARN: Removed duplicated region for block: B:48:0x0093 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static java.lang.String sendPost(java.lang.String r4, java.lang.String r5, boolean r6) throws java.lang.Throwable {
        /*
            java.lang.String r0 = ""
            r1 = 0
            java.net.URL r2 = new java.net.URL     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            r2.<init>(r4)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            java.net.URLConnection r4 = r2.openConnection()     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            java.lang.String r2 = "accept"
        */
        //  java.lang.String r3 = "*/*"
        /*
            r4.setRequestProperty(r2, r3)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            java.lang.String r2 = "connection"
            java.lang.String r3 = "Keep-Alive"
            r4.setRequestProperty(r2, r3)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            java.lang.String r2 = "user-agent"
            java.lang.String r3 = "Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.1;SV1)"
            r4.setRequestProperty(r2, r3)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            if (r6 == 0) goto L2b
            java.lang.String r6 = "content-type"
            java.lang.String r2 = "charset=UTF-8"
            r4.setRequestProperty(r6, r2)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
        L2b:
            r6 = 1
            r4.setDoOutput(r6)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            r4.setDoInput(r6)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            java.io.PrintWriter r6 = new java.io.PrintWriter     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            java.io.OutputStream r2 = r4.getOutputStream()     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            r6.<init>(r2)     // Catch: java.lang.Throwable -> L7d java.lang.Exception -> L80
            r6.print(r5)     // Catch: java.lang.Throwable -> L75 java.lang.Exception -> L79
            r6.flush()     // Catch: java.lang.Throwable -> L75 java.lang.Exception -> L79
            java.io.BufferedReader r5 = new java.io.BufferedReader     // Catch: java.lang.Throwable -> L75 java.lang.Exception -> L79
            java.io.InputStreamReader r2 = new java.io.InputStreamReader     // Catch: java.lang.Throwable -> L75 java.lang.Exception -> L79
            java.io.InputStream r4 = r4.getInputStream()     // Catch: java.lang.Throwable -> L75 java.lang.Exception -> L79
            r2.<init>(r4)     // Catch: java.lang.Throwable -> L75 java.lang.Exception -> L79
            r5.<init>(r2)     // Catch: java.lang.Throwable -> L75 java.lang.Exception -> L79
        L4f:
            java.lang.String r4 = r5.readLine()     // Catch: java.lang.Throwable -> L71 java.lang.Exception -> L73
            if (r4 == 0) goto L65
            java.lang.StringBuilder r1 = new java.lang.StringBuilder     // Catch: java.lang.Throwable -> L71 java.lang.Exception -> L73
            r1.<init>()     // Catch: java.lang.Throwable -> L71 java.lang.Exception -> L73
            r1.append(r0)     // Catch: java.lang.Throwable -> L71 java.lang.Exception -> L73
            r1.append(r4)     // Catch: java.lang.Throwable -> L71 java.lang.Exception -> L73
            java.lang.String r0 = r1.toString()     // Catch: java.lang.Throwable -> L71 java.lang.Exception -> L73
            goto L4f
        L65:
            r6.close()     // Catch: java.io.IOException -> L6c
            r5.close()     // Catch: java.io.IOException -> L6c
            goto L8f
        L6c:
            r4 = move-exception
            com.elex.chatservice.util.LogUtil.printException(r4)
            goto L8f
        L71:
            r4 = move-exception
            goto L77
        L73:
            r4 = move-exception
            goto L7b
        L75:
            r4 = move-exception
            r5 = r1
        L77:
            r1 = r6
            goto L91
        L79:
            r4 = move-exception
            r5 = r1
        L7b:
            r1 = r6
            goto L82
        L7d:
            r4 = move-exception
            r5 = r1
            goto L91
        L80:
            r4 = move-exception
            r5 = r1
        L82:
            com.elex.chatservice.util.LogUtil.printException(r4)     // Catch: java.lang.Throwable -> L90
            if (r1 == 0) goto L8a
            r1.close()     // Catch: java.io.IOException -> L6c
        L8a:
            if (r5 == 0) goto L8f
            r5.close()     // Catch: java.io.IOException -> L6c
        L8f:
            return r0
        L90:
            r4 = move-exception
        L91:
            if (r1 == 0) goto L99
            r1.close()     // Catch: java.io.IOException -> L97
            goto L99
        L97:
            r5 = move-exception
            goto L9f
        L99:
            if (r5 == 0) goto La2
            r5.close()     // Catch: java.io.IOException -> L97
            goto La2
        L9f:
            com.elex.chatservice.util.LogUtil.printException(r5)
        La2:
            throw r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.util.HttpRequestUtil.sendPost(java.lang.String, java.lang.String, boolean):java.lang.String");
    }

    public static String sendPost(String str, String str2) {
        return sendPost(str, str2, false);
    }
}
