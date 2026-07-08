package com.parse;

import bolts.Task;
import com.parse.http.ParseHttpRequest;
import com.parse.http.ParseHttpResponse;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.concurrent.Callable;

/* JADX INFO: loaded from: classes5.dex */
class ParseAWSRequest extends ParseRequest<Void> {
    private final File tempFile;

    public ParseAWSRequest(ParseHttpRequest.Method method, String str, File file) {
        super(method, str);
        this.tempFile = file;
    }

    @Override // com.parse.ParseRequest
    protected Task<Void> onResponseAsync(final ParseHttpResponse parseHttpResponse, final ProgressCallback progressCallback) {
        int statusCode = parseHttpResponse.getStatusCode();
        if ((statusCode < 200 || statusCode >= 300) && statusCode != 304) {
            return Task.forError(new ParseException(100, String.format("%s S3 failed. %s", this.method == ParseHttpRequest.Method.GET ? "Download from" : "Upload to", parseHttpResponse.getReasonPhrase())));
        }
        if (this.method != ParseHttpRequest.Method.GET) {
            return null;
        }
        return Task.call(new Callable<Void>() { // from class: com.parse.ParseAWSRequest.1
            @Override // java.util.concurrent.Callable
            public Void call() throws Exception {
                InputStream content;
                long totalSize = parseHttpResponse.getTotalSize();
                InputStream inputStream = null;
                try {
                    content = parseHttpResponse.getContent();
                } catch (Throwable th) {
                    th = th;
                }
                try {
                    FileOutputStream fileOutputStreamOpenOutputStream = ParseFileUtils.openOutputStream(ParseAWSRequest.this.tempFile);
                    byte[] bArr = new byte[32768];
                    long j = 0;
                    while (true) {
                        int i = content.read(bArr, 0, 32768);
                        if (i != -1) {
                            fileOutputStreamOpenOutputStream.write(bArr, 0, i);
                            j += (long) i;
                            if (progressCallback != null && totalSize != -1) {
                                progressCallback.done(Integer.valueOf(Math.round((j / totalSize) * 100.0f)));
                            }
                        } else {
                            ParseIOUtils.closeQuietly(content);
                            return null;
                        }
                    }
                } catch (Throwable th2) {
                    th = th2;
                    inputStream = content;
                    ParseIOUtils.closeQuietly(inputStream);
                    throw th;
                }
            }
        }, ParseExecutors.io());
    }
}
