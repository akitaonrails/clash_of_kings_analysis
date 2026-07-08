package com.naver.glink.android.sdk.api.request;

import android.text.TextUtils;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.navercorp.volleyextensions.volleyer.http.ContentType;
import com.navercorp.volleyextensions.volleyer.multipart.FilePart;
import java.io.File;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes5.dex */
public class RenameFilePart extends FilePart {
    public RenameFilePart(String str, File file, ContentType contentType) {
        super(str, file, contentType);
    }

    @Override // com.navercorp.volleyextensions.volleyer.multipart.FilePart, com.navercorp.volleyextensions.volleyer.multipart.AbstractPart
    protected byte[] getExtraHeader() {
        return ("filename=\"" + getFilename() + JSONUtils.DOUBLE_QUOTE).getBytes();
    }

    @Override // com.navercorp.volleyextensions.volleyer.multipart.FilePart
    public String getFilename() {
        String[] strArrSplit = TextUtils.split(getContentType().toString(), "/");
        if (strArrSplit.length == 0) {
            return super.getFilename();
        }
        return System.currentTimeMillis() + InstructionFileId.DOT + strArrSplit[strArrSplit.length - 1];
    }
}
