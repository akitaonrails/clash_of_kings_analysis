package com.navercorp.volleyextensions.volleyer.multipart;

import com.navercorp.volleyextensions.volleyer.http.ContentType;
import com.navercorp.volleyextensions.volleyer.util.Assert;
import com.navercorp.volleyextensions.volleyer.util.IoUtils;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import net.sf.json.util.JSONUtils;
import org.apache.commons.io.IOUtils;

/* JADX INFO: loaded from: classes5.dex */
public abstract class AbstractPart implements Part {
    private static final byte[] CONTENT_DISPOSITION = "Content-Disposition: form-data;".getBytes();
    private static final int DEFAULT_BUFFER_SIZE = 1024;
    private String name;

    protected abstract byte[] getExtraHeader();

    public AbstractPart(String str) {
        Assert.notNull(str, "Part name");
        this.name = str;
    }

    @Override // com.navercorp.volleyextensions.volleyer.multipart.Writable
    public void write(OutputStream outputStream) throws Throwable {
        writeContentDisposition(outputStream);
        writeName(outputStream);
        writeExtraHeaderIfNotNull(outputStream);
        writeCRLF(outputStream);
        writeContentTypeIfNotNull(outputStream);
        writeCRLF(outputStream);
        writeContent(outputStream);
        writeCRLF(outputStream);
    }

    private void writeName(OutputStream outputStream) throws IOException {
        outputStream.write((" name=\"" + getName() + JSONUtils.DOUBLE_QUOTE).getBytes());
    }

    private void writeContentDisposition(OutputStream outputStream) throws IOException {
        outputStream.write(CONTENT_DISPOSITION);
    }

    private void writeContentTypeIfNotNull(OutputStream outputStream) throws IOException {
        ContentType contentType = getContentType();
        if (contentType == null) {
            return;
        }
        outputStream.write(("Content-Type: " + contentType).getBytes());
        writeCRLF(outputStream);
    }

    protected final void writeExtraHeaderIfNotNull(OutputStream outputStream) throws IOException {
        byte[] extraHeader = getExtraHeader();
        if (extraHeader == null) {
            return;
        }
        outputStream.write(59);
        outputStream.write(extraHeader);
    }

    protected final void writeContent(OutputStream outputStream) throws Throwable {
        InputStream content;
        try {
            content = getContent();
            if (content != null) {
                try {
                    byte[] bArr = new byte[1024];
                    while (true) {
                        int i = content.read(bArr);
                        if (i != -1) {
                            if (i >= 1024) {
                                i = 1024;
                            }
                            outputStream.write(bArr, 0, i);
                        } else {
                            IoUtils.closeQuietly(content);
                            return;
                        }
                    }
                } catch (Throwable th) {
                    th = th;
                    IoUtils.closeQuietly(content);
                    throw th;
                }
            } else {
                IoUtils.closeQuietly(content);
            }
        } catch (Throwable th2) {
            th = th2;
            content = null;
        }
    }

    private void writeLine(OutputStream outputStream, String str) throws IOException {
        outputStream.write((str + "\n").getBytes());
    }

    private void writeCRLF(OutputStream outputStream) throws IOException {
        outputStream.write(IOUtils.LINE_SEPARATOR_WINDOWS.getBytes());
    }

    @Override // com.navercorp.volleyextensions.volleyer.multipart.Part
    public String getName() {
        return this.name;
    }
}
