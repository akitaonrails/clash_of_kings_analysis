package com.ksyun.ks3.auth;

import com.ksyun.ks3.model.transfer.RequestProgressListener;
import java.io.FilterOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import org.apache.http.entity.BasicHttpEntity;
import org.apache.http.entity.InputStreamEntity;

/* JADX INFO: loaded from: classes5.dex */
public class RepeatableInputStreamRequestEntity extends BasicHttpEntity {
    private InputStream content;
    private long contentLength;
    private boolean firstAttempt = true;
    private InputStreamEntity inputStreamRequestEntity;
    private IOException originalException;
    private RequestProgressListener progressLisener;

    @Override // org.apache.http.entity.AbstractHttpEntity, org.apache.http.HttpEntity
    public boolean isChunked() {
        return false;
    }

    public RepeatableInputStreamRequestEntity(InputStream inputStream, String str) {
        long j;
        setChunked(false);
        if (str != null) {
            try {
                j = Long.parseLong(str);
            } catch (NumberFormatException unused) {
                j = -1;
            }
        } else {
            j = -1;
        }
        InputStreamEntity inputStreamEntity = new InputStreamEntity(inputStream, j);
        this.inputStreamRequestEntity = inputStreamEntity;
        inputStreamEntity.setContentType(this.contentType);
        this.content = inputStream;
        this.contentLength = j;
        setContent(inputStream);
        setContentType(this.contentType);
        setContentLength(j);
    }

    public void setProgressLisener(RequestProgressListener requestProgressListener) {
        this.progressLisener = requestProgressListener;
    }

    @Override // org.apache.http.entity.BasicHttpEntity, org.apache.http.HttpEntity
    public boolean isRepeatable() {
        return this.content.markSupported() || this.inputStreamRequestEntity.isRepeatable();
    }

    @Override // org.apache.http.entity.BasicHttpEntity, org.apache.http.HttpEntity
    public void writeTo(OutputStream outputStream) throws IOException {
        try {
            if (!this.firstAttempt && isRepeatable()) {
                this.content.reset();
            }
            this.firstAttempt = false;
            if (this.progressLisener != null) {
                InputStreamEntity inputStreamEntity = this.inputStreamRequestEntity;
                if (!(outputStream instanceof CountingOutputStream)) {
                    outputStream = new CountingOutputStream(outputStream, this.contentLength, this.progressLisener);
                }
                inputStreamEntity.writeTo(outputStream);
                return;
            }
            this.inputStreamRequestEntity.writeTo(outputStream);
        } catch (IOException e) {
            if (this.originalException == null) {
                this.originalException = e;
            }
            throw this.originalException;
        }
    }

    public static class CountingOutputStream extends FilterOutputStream {
        private long length;
        private final RequestProgressListener listener;
        private long uploaded;

        CountingOutputStream(OutputStream outputStream, long j, RequestProgressListener requestProgressListener) {
            super(outputStream);
            this.listener = requestProgressListener;
            this.length = j;
            this.uploaded = 0L;
        }

        @Override // java.io.FilterOutputStream, java.io.OutputStream
        public void write(byte[] bArr, int i, int i2) throws IOException {
            this.out.write(bArr, i, i2);
            long j = this.uploaded + ((long) i2);
            this.uploaded = j;
            long j2 = this.length;
            if (j2 > 0) {
                double d = j2 > 0 ? ((j * 1.0d) / j2) * 100.0d : -1.0d;
                Double.valueOf(d).getClass();
                this.listener.onTaskProgress(d);
            }
        }

        @Override // java.io.FilterOutputStream, java.io.OutputStream
        public void write(int i) throws IOException {
            this.out.write(i);
            long j = this.uploaded + 1;
            this.uploaded = j;
            long j2 = this.length;
            if (j2 > 0) {
                double d = j2 > 0 ? ((j * 1.0d) / j2) * 100.0d : -1.0d;
                Double.valueOf(d).getClass();
                this.listener.onTaskProgress(d);
            }
        }
    }
}
