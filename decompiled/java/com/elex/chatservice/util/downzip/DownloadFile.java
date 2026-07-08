package com.elex.chatservice.util.downzip;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

/* JADX INFO: loaded from: classes3.dex */
public class DownloadFile {
    private static final int BUFFER_SIZE = 8192;

    /* JADX WARN: Removed duplicated region for block: B:51:0x004f A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:53:0x005d A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:55:0x0056 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:68:? A[SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void download(java.lang.String r3, java.io.File r4, java.io.File r5) throws java.lang.Throwable {
        /*
            r0 = 0
            java.lang.String r1 = "download"
            java.lang.String r2 = ".tmp"
            java.io.File r5 = java.io.File.createTempFile(r1, r2, r5)     // Catch: java.lang.Throwable -> L3d java.io.IOException -> L41
            java.net.URL r1 = new java.net.URL     // Catch: java.lang.Throwable -> L36 java.io.IOException -> L3a
            r1.<init>(r3)     // Catch: java.lang.Throwable -> L36 java.io.IOException -> L3a
            java.io.InputStream r3 = r1.openStream()     // Catch: java.lang.Throwable -> L36 java.io.IOException -> L3a
            java.io.BufferedOutputStream r1 = new java.io.BufferedOutputStream     // Catch: java.lang.Throwable -> L2f java.io.IOException -> L32
            java.io.FileOutputStream r2 = new java.io.FileOutputStream     // Catch: java.lang.Throwable -> L2f java.io.IOException -> L32
            r2.<init>(r5)     // Catch: java.lang.Throwable -> L2f java.io.IOException -> L32
            r1.<init>(r2)     // Catch: java.lang.Throwable -> L2f java.io.IOException -> L32
            copyStream(r3, r1)     // Catch: java.lang.Throwable -> L2b java.io.IOException -> L2d
            r5.renameTo(r4)     // Catch: java.lang.Throwable -> L2b java.io.IOException -> L2d
            if (r3 == 0) goto L27
            r3.close()     // Catch: java.lang.Exception -> L27
        L27:
            r1.close()     // Catch: java.lang.Exception -> L2a
        L2a:
            return
        L2b:
            r4 = move-exception
            goto L4c
        L2d:
            r4 = move-exception
            goto L34
        L2f:
            r4 = move-exception
            r1 = r0
            goto L4c
        L32:
            r4 = move-exception
            r1 = r0
        L34:
            r0 = r3
            goto L44
        L36:
            r4 = move-exception
            r3 = r0
            r1 = r3
            goto L4c
        L3a:
            r4 = move-exception
            r1 = r0
            goto L44
        L3d:
            r4 = move-exception
            r3 = r0
            r1 = r3
            goto L4d
        L41:
            r4 = move-exception
            r5 = r0
            r1 = r5
        L44:
            java.lang.RuntimeException r3 = new java.lang.RuntimeException     // Catch: java.lang.Throwable -> L4a
            r3.<init>(r4)     // Catch: java.lang.Throwable -> L4a
            throw r3     // Catch: java.lang.Throwable -> L4a
        L4a:
            r4 = move-exception
            r3 = r0
        L4c:
            r0 = r5
        L4d:
            if (r0 == 0) goto L54
            r0.delete()     // Catch: java.lang.Exception -> L53
            goto L54
        L53:
        L54:
            if (r3 == 0) goto L5b
            r3.close()     // Catch: java.lang.Exception -> L5a
            goto L5b
        L5a:
        L5b:
            if (r1 == 0) goto L60
            r1.close()     // Catch: java.lang.Exception -> L60
        L60:
            throw r4
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.util.downzip.DownloadFile.download(java.lang.String, java.io.File, java.io.File):void");
    }

    public static void copyStream(InputStream inputStream, OutputStream outputStream) throws IOException {
        copyStream(inputStream, outputStream, new byte[8192], 8192);
    }

    public static void copyStream(InputStream inputStream, OutputStream outputStream, byte[] bArr, int i) throws IOException {
        while (true) {
            int i2 = inputStream.read(bArr, 0, i);
            if (i2 == -1) {
                return;
            } else {
                outputStream.write(bArr, 0, i2);
            }
        }
    }
}
