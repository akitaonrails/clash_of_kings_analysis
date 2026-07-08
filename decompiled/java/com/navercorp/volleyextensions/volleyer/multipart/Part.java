package com.navercorp.volleyextensions.volleyer.multipart;

import com.navercorp.volleyextensions.volleyer.http.ContentType;
import java.io.IOException;
import java.io.InputStream;

/* JADX INFO: loaded from: classes5.dex */
public interface Part extends Writable {
    InputStream getContent() throws IOException;

    ContentType getContentType();

    String getName();
}
