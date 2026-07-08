package net.aihelp.utils;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.RandomAccessFile;
import java.util.UUID;

/* JADX INFO: loaded from: classes6.dex */
public class DeviceUuidFactory {
    private static final String INSTALLATION = "INSTALLATION";
    private static String sID;

    /* JADX WARN: Removed duplicated region for block: B:12:0x0021 A[Catch: all -> 0x0070, TRY_LEAVE, TryCatch #0 {, blocks: (B:5:0x0007, B:7:0x0011, B:10:0x001d, B:12:0x0021, B:13:0x0034, B:15:0x003a, B:16:0x0041, B:18:0x0047, B:19:0x004a, B:21:0x0054, B:24:0x006c), top: B:30:0x0007, inners: #1 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static synchronized java.lang.String id(android.content.Context r5) {
        /*
            java.lang.String r0 = ""
            java.lang.Class<net.aihelp.utils.DeviceUuidFactory> r1 = net.aihelp.utils.DeviceUuidFactory.class
            monitor-enter(r1)
            if (r5 != 0) goto L1d
            net.aihelp.config.AIHelpContext r5 = net.aihelp.config.AIHelpContext.getInstance()     // Catch: java.lang.Throwable -> L70
            android.content.Context r5 = r5.getContext()     // Catch: java.lang.Throwable -> L70
            if (r5 != 0) goto L1d
            java.util.UUID r5 = java.util.UUID.randomUUID()     // Catch: java.lang.Throwable -> L70
            java.lang.String r5 = r5.toString()     // Catch: java.lang.Throwable -> L70
            net.aihelp.utils.DeviceUuidFactory.sID = r5     // Catch: java.lang.Throwable -> L70
            monitor-exit(r1)
            return r5
        L1d:
            java.lang.String r2 = net.aihelp.utils.DeviceUuidFactory.sID     // Catch: java.lang.Throwable -> L70
            if (r2 != 0) goto L6c
            net.aihelp.utils.SpUtil r2 = net.aihelp.utils.SpUtil.getInstance()     // Catch: java.lang.Throwable -> L70
            java.lang.String r2 = r2.get1_xDeviceId()     // Catch: java.lang.Throwable -> L70
            java.io.File r3 = new java.io.File     // Catch: java.lang.Throwable -> L70
            java.io.File r5 = r5.getFilesDir()     // Catch: java.lang.Throwable -> L70
            java.lang.String r4 = "INSTALLATION"
            r3.<init>(r5, r4)     // Catch: java.lang.Throwable -> L70
            boolean r5 = r3.exists()     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            if (r5 == 0) goto L41
            java.lang.String r5 = readInstallationFile(r3)     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            net.aihelp.utils.DeviceUuidFactory.sID = r5     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            goto L6c
        L41:
            boolean r5 = android.text.TextUtils.isEmpty(r2)     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            if (r5 != 0) goto L4a
            net.aihelp.utils.DeviceUuidFactory.sID = r2     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            goto L6c
        L4a:
            writeInstallationFile(r3)     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            java.lang.String r5 = readInstallationFile(r3)     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            net.aihelp.utils.DeviceUuidFactory.sID = r5     // Catch: java.lang.Exception -> L54 java.lang.Throwable -> L70
            goto L6c
        L54:
            java.lang.StringBuilder r5 = new java.lang.StringBuilder     // Catch: java.lang.Throwable -> L70
            r5.<init>(r0)     // Catch: java.lang.Throwable -> L70
            java.util.UUID r0 = java.util.UUID.randomUUID()     // Catch: java.lang.Throwable -> L70
            java.lang.String r0 = r0.toString()     // Catch: java.lang.Throwable -> L70
            r5.append(r0)     // Catch: java.lang.Throwable -> L70
            java.lang.String r5 = r5.toString()     // Catch: java.lang.Throwable -> L70
            net.aihelp.utils.DeviceUuidFactory.sID = r5     // Catch: java.lang.Throwable -> L70
            monitor-exit(r1)
            return r5
        L6c:
            java.lang.String r5 = net.aihelp.utils.DeviceUuidFactory.sID     // Catch: java.lang.Throwable -> L70
            monitor-exit(r1)
            return r5
        L70:
            r5 = move-exception
            monitor-exit(r1)     // Catch: java.lang.Throwable -> L70
            throw r5
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.utils.DeviceUuidFactory.id(android.content.Context):java.lang.String");
    }

    private static String readInstallationFile(File file) throws IOException {
        RandomAccessFile randomAccessFile = new RandomAccessFile(file, "r");
        byte[] bArr = new byte[(int) randomAccessFile.length()];
        randomAccessFile.readFully(bArr);
        randomAccessFile.close();
        return new String(bArr);
    }

    private static void writeInstallationFile(File file) throws IOException {
        FileOutputStream fileOutputStream = new FileOutputStream(file);
        fileOutputStream.write(UUID.randomUUID().toString().getBytes());
        fileOutputStream.close();
    }
}
