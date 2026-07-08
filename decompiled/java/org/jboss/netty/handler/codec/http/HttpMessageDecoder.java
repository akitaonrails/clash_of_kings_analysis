package org.jboss.netty.handler.codec.http;

import java.util.List;
import org.jboss.netty.buffer.ChannelBuffer;
import org.jboss.netty.buffer.ChannelBuffers;
import org.jboss.netty.channel.Channel;
import org.jboss.netty.channel.ChannelHandlerContext;
import org.jboss.netty.handler.codec.frame.TooLongFrameException;
import org.jboss.netty.handler.codec.replay.ReplayingDecoder;

/* JADX INFO: loaded from: classes7.dex */
public abstract class HttpMessageDecoder extends ReplayingDecoder<State> {
    static final /* synthetic */ boolean $assertionsDisabled = false;
    private long chunkSize;
    private ChannelBuffer content;
    private int headerSize;
    private final int maxChunkSize;
    private final int maxHeaderSize;
    private final int maxInitialLineLength;
    private HttpMessage message;

    protected enum State {
        SKIP_CONTROL_CHARS,
        READ_INITIAL,
        READ_HEADER,
        READ_VARIABLE_LENGTH_CONTENT,
        READ_VARIABLE_LENGTH_CONTENT_AS_CHUNKS,
        READ_FIXED_LENGTH_CONTENT,
        READ_FIXED_LENGTH_CONTENT_AS_CHUNKS,
        READ_CHUNK_SIZE,
        READ_CHUNKED_CONTENT,
        READ_CHUNKED_CONTENT_AS_CHUNKS,
        READ_CHUNK_DELIMITER,
        READ_CHUNK_FOOTER
    }

    protected abstract HttpMessage createMessage(String[] strArr) throws Exception;

    protected abstract boolean isDecodingRequest();

    protected HttpMessageDecoder() {
        this(4096, 8192, 8192);
    }

    protected HttpMessageDecoder(int i, int i2, int i3) {
        super(State.SKIP_CONTROL_CHARS, true);
        if (i <= 0) {
            throw new IllegalArgumentException("maxInitialLineLength must be a positive integer: " + i);
        }
        if (i2 <= 0) {
            throw new IllegalArgumentException("maxHeaderSize must be a positive integer: " + i2);
        }
        if (i3 < 0) {
            throw new IllegalArgumentException("maxChunkSize must be a positive integer: " + i3);
        }
        this.maxInitialLineLength = i;
        this.maxHeaderSize = i2;
        this.maxChunkSize = i3;
    }

    /* JADX INFO: Access modifiers changed from: protected */
    @Override // org.jboss.netty.handler.codec.replay.ReplayingDecoder
    public Object decode(ChannelHandlerContext channelHandlerContext, Channel channel, ChannelBuffer channelBuffer, State state) throws Exception {
        DefaultHttpChunk defaultHttpChunk;
        long j;
        DefaultHttpChunk defaultHttpChunk2;
        long j2;
        switch (AnonymousClass1.$SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[state.ordinal()]) {
            case 1:
                readFixedLengthContent(channelBuffer);
                return reset();
            case 2:
                if (this.content == null) {
                    this.content = ChannelBuffers.dynamicBuffer(channel.getConfig().getBufferFactory());
                }
                this.content.writeBytes(channelBuffer.readBytes(channelBuffer.readableBytes()));
                return reset();
            case 3:
                try {
                    skipControlCharacters(channelBuffer);
                    checkpoint(State.READ_INITIAL);
                    break;
                } finally {
                    checkpoint();
                }
            case 4:
                String[] strArrSplitInitialLine = splitInitialLine(readLine(channelBuffer, this.maxInitialLineLength));
                if (strArrSplitInitialLine.length < 3) {
                    checkpoint(State.SKIP_CONTROL_CHARS);
                    return null;
                }
                this.message = createMessage(strArrSplitInitialLine);
                checkpoint(State.READ_HEADER);
                break;
            case 5:
                State headers = readHeaders(channelBuffer);
                checkpoint(headers);
                if (headers == State.READ_CHUNK_SIZE) {
                    this.message.setChunked(true);
                    return this.message;
                }
                if (headers == State.SKIP_CONTROL_CHARS) {
                    this.message.removeHeader("Transfer-Encoding");
                    return this.message;
                }
                long contentLength = HttpHeaders.getContentLength(this.message, -1L);
                if (contentLength == 0 || (contentLength == -1 && isDecodingRequest())) {
                    this.content = ChannelBuffers.EMPTY_BUFFER;
                    return reset();
                }
                int i = AnonymousClass1.$SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[headers.ordinal()];
                if (i != 1) {
                    if (i == 2 && channelBuffer.readableBytes() > this.maxChunkSize) {
                        checkpoint(State.READ_VARIABLE_LENGTH_CONTENT_AS_CHUNKS);
                        this.message.setChunked(true);
                        return this.message;
                    }
                } else if (contentLength > this.maxChunkSize) {
                    checkpoint(State.READ_FIXED_LENGTH_CONTENT_AS_CHUNKS);
                    this.message.setChunked(true);
                    this.chunkSize = HttpHeaders.getContentLength(this.message, -1L);
                    return this.message;
                }
                return null;
            case 6:
                DefaultHttpChunk defaultHttpChunk3 = new DefaultHttpChunk(channelBuffer.readBytes(Math.min(this.maxChunkSize, channelBuffer.readableBytes())));
                if (!channelBuffer.readable()) {
                    reset();
                    if (!defaultHttpChunk3.isLast()) {
                        return new Object[]{defaultHttpChunk3, HttpChunk.LAST_CHUNK};
                    }
                }
                return defaultHttpChunk3;
            case 7:
                long j3 = this.chunkSize;
                int i2 = this.maxChunkSize;
                if (j3 > i2) {
                    defaultHttpChunk = new DefaultHttpChunk(channelBuffer.readBytes(i2));
                    j = j3 - ((long) this.maxChunkSize);
                } else {
                    defaultHttpChunk = new DefaultHttpChunk(channelBuffer.readBytes((int) j3));
                    j = 0;
                }
                this.chunkSize = j;
                if (j == 0) {
                    reset();
                    if (!defaultHttpChunk.isLast()) {
                        return new Object[]{defaultHttpChunk, HttpChunk.LAST_CHUNK};
                    }
                }
                return defaultHttpChunk;
            case 8:
                int chunkSize = getChunkSize(readLine(channelBuffer, this.maxInitialLineLength));
                this.chunkSize = chunkSize;
                if (chunkSize == 0) {
                    checkpoint(State.READ_CHUNK_FOOTER);
                    return null;
                }
                if (chunkSize > this.maxChunkSize) {
                    checkpoint(State.READ_CHUNKED_CONTENT_AS_CHUNKS);
                } else {
                    checkpoint(State.READ_CHUNKED_CONTENT);
                }
                break;
            case 9:
                DefaultHttpChunk defaultHttpChunk4 = new DefaultHttpChunk(channelBuffer.readBytes((int) this.chunkSize));
                checkpoint(State.READ_CHUNK_DELIMITER);
                return defaultHttpChunk4;
            case 10:
                long j4 = this.chunkSize;
                int i3 = this.maxChunkSize;
                if (j4 > i3) {
                    defaultHttpChunk2 = new DefaultHttpChunk(channelBuffer.readBytes(i3));
                    j2 = j4 - ((long) this.maxChunkSize);
                } else {
                    defaultHttpChunk2 = new DefaultHttpChunk(channelBuffer.readBytes((int) j4));
                    j2 = 0;
                }
                this.chunkSize = j2;
                if (j2 == 0) {
                    checkpoint(State.READ_CHUNK_DELIMITER);
                }
                if (!defaultHttpChunk2.isLast()) {
                    return defaultHttpChunk2;
                }
            case 11:
                while (true) {
                    byte b = channelBuffer.readByte();
                    if (b == 13) {
                        if (channelBuffer.readByte() == 10) {
                            checkpoint(State.READ_CHUNK_SIZE);
                            return null;
                        }
                    } else if (b == 10) {
                        checkpoint(State.READ_CHUNK_SIZE);
                        return null;
                    }
                }
                break;
            case 12:
                HttpChunkTrailer trailingHeaders = readTrailingHeaders(channelBuffer);
                if (this.maxChunkSize == 0) {
                    return reset();
                }
                reset();
                return trailingHeaders;
            default:
                throw new Error("Shouldn't reach here.");
        }
    }

    /* JADX INFO: renamed from: org.jboss.netty.handler.codec.http.HttpMessageDecoder$1, reason: invalid class name */
    static /* synthetic */ class AnonymousClass1 {
        static final /* synthetic */ int[] $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State;

        static {
            int[] iArr = new int[State.values().length];
            $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State = iArr;
            try {
                iArr[State.READ_FIXED_LENGTH_CONTENT.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_VARIABLE_LENGTH_CONTENT.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.SKIP_CONTROL_CHARS.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_INITIAL.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_HEADER.ordinal()] = 5;
            } catch (NoSuchFieldError unused5) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_VARIABLE_LENGTH_CONTENT_AS_CHUNKS.ordinal()] = 6;
            } catch (NoSuchFieldError unused6) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_FIXED_LENGTH_CONTENT_AS_CHUNKS.ordinal()] = 7;
            } catch (NoSuchFieldError unused7) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_CHUNK_SIZE.ordinal()] = 8;
            } catch (NoSuchFieldError unused8) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_CHUNKED_CONTENT.ordinal()] = 9;
            } catch (NoSuchFieldError unused9) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_CHUNKED_CONTENT_AS_CHUNKS.ordinal()] = 10;
            } catch (NoSuchFieldError unused10) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_CHUNK_DELIMITER.ordinal()] = 11;
            } catch (NoSuchFieldError unused11) {
            }
            try {
                $SwitchMap$org$jboss$netty$handler$codec$http$HttpMessageDecoder$State[State.READ_CHUNK_FOOTER.ordinal()] = 12;
            } catch (NoSuchFieldError unused12) {
            }
        }
    }

    protected boolean isContentAlwaysEmpty(HttpMessage httpMessage) {
        if (!(httpMessage instanceof HttpResponse)) {
            return false;
        }
        int code = ((HttpResponse) httpMessage).getStatus().getCode();
        return code < 200 || code == 204 || code == 205 || code == 304;
    }

    private Object reset() {
        HttpMessage httpMessage = this.message;
        ChannelBuffer channelBuffer = this.content;
        if (channelBuffer != null) {
            httpMessage.setContent(channelBuffer);
            this.content = null;
        }
        this.message = null;
        checkpoint(State.SKIP_CONTROL_CHARS);
        return httpMessage;
    }

    private void skipControlCharacters(ChannelBuffer channelBuffer) {
        while (true) {
            char unsignedByte = (char) channelBuffer.readUnsignedByte();
            if (!Character.isISOControl(unsignedByte) && !Character.isWhitespace(unsignedByte)) {
                channelBuffer.readerIndex(channelBuffer.readerIndex() - 1);
                return;
            }
        }
    }

    private void readFixedLengthContent(ChannelBuffer channelBuffer) {
        long contentLength = HttpHeaders.getContentLength(this.message, -1L);
        ChannelBuffer channelBuffer2 = this.content;
        if (channelBuffer2 == null) {
            this.content = channelBuffer.readBytes((int) contentLength);
        } else {
            channelBuffer2.writeBytes(channelBuffer.readBytes((int) contentLength));
        }
    }

    private State readHeaders(ChannelBuffer channelBuffer) throws TooLongFrameException {
        String str;
        this.headerSize = 0;
        HttpMessage httpMessage = this.message;
        String header = readHeader(channelBuffer);
        if (header.length() != 0) {
            httpMessage.clearHeaders();
            String str2 = null;
            String str3 = null;
            do {
                char cCharAt = header.charAt(0);
                if (str2 != null && (cCharAt == ' ' || cCharAt == '\t')) {
                    str = str3 + ' ' + header.trim();
                } else {
                    if (str2 != null) {
                        httpMessage.addHeader(str2, str3);
                    }
                    String[] strArrSplitHeader = splitHeader(header);
                    str2 = strArrSplitHeader[0];
                    str = strArrSplitHeader[1];
                }
                str3 = str;
                header = readHeader(channelBuffer);
            } while (header.length() != 0);
            if (str2 != null) {
                httpMessage.addHeader(str2, str3);
            }
        }
        if (isContentAlwaysEmpty(httpMessage)) {
            return State.SKIP_CONTROL_CHARS;
        }
        if (httpMessage.isChunked()) {
            return State.READ_CHUNK_SIZE;
        }
        if (HttpHeaders.getContentLength(httpMessage, -1L) >= 0) {
            return State.READ_FIXED_LENGTH_CONTENT;
        }
        return State.READ_VARIABLE_LENGTH_CONTENT;
    }

    private HttpChunkTrailer readTrailingHeaders(ChannelBuffer channelBuffer) throws TooLongFrameException {
        this.headerSize = 0;
        String header = readHeader(channelBuffer);
        if (header.length() != 0) {
            DefaultHttpChunkTrailer defaultHttpChunkTrailer = new DefaultHttpChunkTrailer();
            String str = null;
            do {
                char cCharAt = header.charAt(0);
                if (str != null && (cCharAt == ' ' || cCharAt == '\t')) {
                    List<String> headers = defaultHttpChunkTrailer.getHeaders(str);
                    if (headers.size() != 0) {
                        int size = headers.size() - 1;
                        headers.set(size, headers.get(size) + header.trim());
                    }
                } else {
                    String[] strArrSplitHeader = splitHeader(header);
                    str = strArrSplitHeader[0];
                    if (!str.equalsIgnoreCase("Content-Length") && !str.equalsIgnoreCase("Transfer-Encoding") && !str.equalsIgnoreCase("Trailer")) {
                        defaultHttpChunkTrailer.addHeader(str, strArrSplitHeader[1]);
                    }
                }
                header = readHeader(channelBuffer);
            } while (header.length() != 0);
            return defaultHttpChunkTrailer;
        }
        return HttpChunk.LAST_CHUNK;
    }

    /* JADX WARN: Code restructure failed: missing block: B:16:0x0047, code lost:
    
        r6.headerSize = r3;
     */
    /* JADX WARN: Code restructure failed: missing block: B:17:0x004d, code lost:
    
        return r0.toString();
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private java.lang.String readHeader(org.jboss.netty.buffer.ChannelBuffer r7) throws org.jboss.netty.handler.codec.frame.TooLongFrameException {
        /*
            r6 = this;
            java.lang.StringBuilder r0 = new java.lang.StringBuilder
            r1 = 64
            r0.<init>(r1)
            int r1 = r6.headerSize
        L9:
            byte r2 = r7.readByte()
            char r2 = (char) r2
            int r3 = r1 + 1
            r4 = 10
            if (r2 == r4) goto L47
            r5 = 13
            if (r2 == r5) goto L1a
        L18:
            r1 = r3
            goto L24
        L1a:
            byte r2 = r7.readByte()
            char r2 = (char) r2
            int r3 = r1 + 2
            if (r2 != r4) goto L18
            goto L47
        L24:
            int r3 = r6.maxHeaderSize
            if (r1 >= r3) goto L2c
            r0.append(r2)
            goto L9
        L2c:
            org.jboss.netty.handler.codec.frame.TooLongFrameException r7 = new org.jboss.netty.handler.codec.frame.TooLongFrameException
            java.lang.StringBuilder r0 = new java.lang.StringBuilder
            java.lang.String r1 = "HTTP header is larger than "
            r0.<init>(r1)
            int r1 = r6.maxHeaderSize
            r0.append(r1)
            java.lang.String r1 = " bytes."
            r0.append(r1)
            java.lang.String r0 = r0.toString()
            r7.<init>(r0)
            throw r7
        L47:
            r6.headerSize = r3
            java.lang.String r7 = r0.toString()
            return r7
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.handler.codec.http.HttpMessageDecoder.readHeader(org.jboss.netty.buffer.ChannelBuffer):java.lang.String");
    }

    private int getChunkSize(String str) {
        String strTrim = str.trim();
        for (int i = 0; i < strTrim.length(); i++) {
            char cCharAt = strTrim.charAt(i);
            if (cCharAt == ';' || Character.isWhitespace(cCharAt) || Character.isISOControl(cCharAt)) {
                strTrim = strTrim.substring(0, i);
                break;
            }
        }
        return Integer.parseInt(strTrim, 16);
    }

    private String readLine(ChannelBuffer channelBuffer, int i) throws TooLongFrameException {
        StringBuilder sb = new StringBuilder(64);
        int i2 = 0;
        while (true) {
            byte b = channelBuffer.readByte();
            if (b == 13) {
                if (channelBuffer.readByte() == 10) {
                    return sb.toString();
                }
            } else {
                if (b == 10) {
                    return sb.toString();
                }
                if (i2 >= i) {
                    throw new TooLongFrameException("An HTTP line is larger than " + i + " bytes.");
                }
                i2++;
                sb.append((char) b);
            }
        }
    }

    private String[] splitInitialLine(String str) {
        int iFindNonWhitespace = findNonWhitespace(str, 0);
        int iFindWhitespace = findWhitespace(str, iFindNonWhitespace);
        int iFindNonWhitespace2 = findNonWhitespace(str, iFindWhitespace);
        int iFindWhitespace2 = findWhitespace(str, iFindNonWhitespace2);
        int iFindNonWhitespace3 = findNonWhitespace(str, iFindWhitespace2);
        int iFindEndOfString = findEndOfString(str);
        return new String[]{str.substring(iFindNonWhitespace, iFindWhitespace), str.substring(iFindNonWhitespace2, iFindWhitespace2), iFindNonWhitespace3 < iFindEndOfString ? str.substring(iFindNonWhitespace3, iFindEndOfString) : ""};
    }

    private String[] splitHeader(String str) {
        char cCharAt;
        int length = str.length();
        int iFindNonWhitespace = findNonWhitespace(str, 0);
        int i = iFindNonWhitespace;
        while (i < length && (cCharAt = str.charAt(i)) != ':' && !Character.isWhitespace(cCharAt)) {
            i++;
        }
        int i2 = i;
        while (true) {
            if (i2 >= length) {
                break;
            }
            if (str.charAt(i2) == ':') {
                i2++;
                break;
            }
            i2++;
        }
        int iFindNonWhitespace2 = findNonWhitespace(str, i2);
        if (iFindNonWhitespace2 == length) {
            return new String[]{str.substring(iFindNonWhitespace, i), ""};
        }
        return new String[]{str.substring(iFindNonWhitespace, i), str.substring(iFindNonWhitespace2, findEndOfString(str))};
    }

    private int findNonWhitespace(String str, int i) {
        while (i < str.length() && Character.isWhitespace(str.charAt(i))) {
            i++;
        }
        return i;
    }

    private int findWhitespace(String str, int i) {
        while (i < str.length() && !Character.isWhitespace(str.charAt(i))) {
            i++;
        }
        return i;
    }

    private int findEndOfString(String str) {
        int length = str.length();
        while (length > 0 && Character.isWhitespace(str.charAt(length - 1))) {
            length--;
        }
        return length;
    }
}
