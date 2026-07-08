package net.aihelp.ui.helper;

import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.UUID;

/* JADX INFO: loaded from: classes6.dex */
public class AttachmentHelper {
    public static final int PICK_IMAGE = 1;
    public static final int PICK_VIDEO = 2;

    /* JADX WARN: Removed duplicated region for block: B:26:0x0062  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static net.aihelp.ui.helper.AttachmentPickerFile createPickFileFromUri(android.net.Uri r8) {
        /*
            net.aihelp.config.AIHelpContext r0 = net.aihelp.config.AIHelpContext.getInstance()
            android.content.Context r0 = r0.getContext()
            android.content.ContentResolver r7 = r0.getContentResolver()
            r5 = 0
            r6 = 0
            r3 = 0
            r4 = 0
            r1 = r7
            r2 = r8
            android.database.Cursor r1 = r1.query(r2, r3, r4, r5, r6)
            r2 = 0
            if (r1 == 0) goto L62
            boolean r3 = r1.moveToFirst()     // Catch: java.lang.Throwable -> L5b
            if (r3 == 0) goto L62
            java.lang.String r3 = "_display_name"
            int r3 = r1.getColumnIndex(r3)     // Catch: java.lang.Throwable -> L5b
            if (r3 < 0) goto L2c
            java.lang.String r3 = r1.getString(r3)     // Catch: java.lang.Throwable -> L5b
            goto L2d
        L2c:
            r3 = r2
        L2d:
            java.lang.String r4 = r7.getType(r8)     // Catch: java.lang.Throwable -> L5b
            boolean r5 = android.text.TextUtils.isEmpty(r3)     // Catch: java.lang.Throwable -> L5b
            if (r5 == 0) goto L3f
            java.util.UUID r3 = java.util.UUID.randomUUID()     // Catch: java.lang.Throwable -> L5b
            java.lang.String r3 = r3.toString()     // Catch: java.lang.Throwable -> L5b
        L3f:
            java.lang.String r5 = "_size"
            int r5 = r1.getColumnIndex(r5)     // Catch: java.lang.Throwable -> L5b
            boolean r6 = r1.isNull(r5)     // Catch: java.lang.Throwable -> L5b
            if (r6 != 0) goto L64
            java.lang.String r5 = r1.getString(r5)     // Catch: java.lang.Throwable -> L5b
            if (r5 == 0) goto L64
            java.lang.Long r2 = java.lang.Long.valueOf(r5)     // Catch: java.lang.NumberFormatException -> L56 java.lang.Throwable -> L5b
            goto L64
        L56:
            r5 = move-exception
            r5.printStackTrace()     // Catch: java.lang.Throwable -> L5b
            goto L64
        L5b:
            r8 = move-exception
            if (r1 == 0) goto L61
            r1.close()
        L61:
            throw r8
        L62:
            r3 = r2
            r4 = r3
        L64:
            if (r1 == 0) goto L69
            r1.close()
        L69:
            net.aihelp.ui.helper.AttachmentPickerFile r1 = new net.aihelp.ui.helper.AttachmentPickerFile
            r1.<init>(r8, r3, r2)
            java.lang.String r8 = copyAndGetFilePath(r0, r8)
            r1.filePath = r8
            java.lang.String r8 = r1.filePath
            r0 = 1
            if (r8 == 0) goto L7b
            r8 = 1
            goto L7c
        L7b:
            r8 = 0
        L7c:
            r1.isFileCompressionAndCopyingDone = r8
            if (r4 == 0) goto L8c
            java.lang.String r8 = "video/"
            boolean r8 = r4.startsWith(r8)
            if (r8 == 0) goto L8c
            r8 = 2
            r1.attachmentType = r8
            goto L8e
        L8c:
            r1.attachmentType = r0
        L8e:
            return r1
        */
        throw new UnsupportedOperationException("Method not decompiled: net.aihelp.ui.helper.AttachmentHelper.createPickFileFromUri(android.net.Uri):net.aihelp.ui.helper.AttachmentPickerFile");
    }

    public static String copyAndGetFilePath(Context context, Uri uri) {
        int columnIndex;
        try {
            String string = UUID.randomUUID().toString();
            Cursor cursorQuery = context.getContentResolver().query(uri, null, null, null, null);
            if (cursorQuery != null && cursorQuery.moveToFirst() && (columnIndex = cursorQuery.getColumnIndex("_display_name")) >= 0) {
                string = cursorQuery.getString(columnIndex);
            }
            File file = new File(context.getCacheDir(), string);
            if (file.exists()) {
                return file.getPath();
            }
            InputStream inputStreamOpenInputStream = context.getContentResolver().openInputStream(uri);
            FileOutputStream fileOutputStream = new FileOutputStream(file);
            byte[] bArr = new byte[8192];
            while (true) {
                int i = inputStreamOpenInputStream.read(bArr);
                if (i == -1) {
                    break;
                }
                fileOutputStream.write(bArr, 0, i);
            }
            if (cursorQuery != null) {
                cursorQuery.close();
            }
            inputStreamOpenInputStream.close();
            fileOutputStream.close();
            return file.getPath();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}
