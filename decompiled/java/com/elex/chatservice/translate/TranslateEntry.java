package com.elex.chatservice.translate;

import android.text.TextUtils;
import com.amazon.identity.auth.device.datastore.AESEncryptionHelper;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateEntry {
    public final String dstLang;
    public final String hash;
    public final String message;
    public final String srcLang;

    public TranslateEntry(String str, String str2) {
        this.message = str;
        this.srcLang = "";
        this.dstLang = str2;
        this.hash = generateHash();
    }

    public TranslateEntry(String str, String str2, String str3) {
        this.message = str;
        this.srcLang = str2;
        this.dstLang = str3;
        this.hash = generateHash();
    }

    public String getMessage() {
        return this.message;
    }

    private String generateHash() {
        StringBuffer stringBuffer = new StringBuffer();
        if (!TextUtils.isEmpty(this.message)) {
            stringBuffer.append(this.message);
        }
        stringBuffer.append(AESEncryptionHelper.SEPARATOR);
        if (!TextUtils.isEmpty(this.dstLang)) {
            stringBuffer.append(this.dstLang);
        }
        stringBuffer.append(AESEncryptionHelper.SEPARATOR);
        return stringBuffer.toString();
    }

    public int hashCode() {
        return this.hash.hashCode();
    }

    public boolean equals(Object obj) {
        if (obj == null || !(obj instanceof TranslateEntry)) {
            return false;
        }
        TranslateEntry translateEntry = (TranslateEntry) obj;
        if (TextUtils.isEmpty(translateEntry.hash)) {
            return TextUtils.isEmpty(this.hash);
        }
        return translateEntry.hash.equals(this.hash);
    }
}
