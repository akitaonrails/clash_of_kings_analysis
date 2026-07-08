package com.smartfoxserver.v2.protocol.binary;

/* JADX INFO: loaded from: classes5.dex */
public interface IPacketCompressor {
    byte[] compress(byte[] bArr) throws Exception;

    byte[] uncompress(byte[] bArr) throws Exception;
}
