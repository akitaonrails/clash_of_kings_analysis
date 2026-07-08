package net.aihelp.core.ui.image;

import java.io.IOException;
import okhttp3.Response;

/* JADX INFO: loaded from: classes6.dex */
public interface Downloader {
    Response load(okhttp3.Request request) throws IOException;

    void shutdown();
}
