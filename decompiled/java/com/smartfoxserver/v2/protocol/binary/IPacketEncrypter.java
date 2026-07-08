package com.smartfoxserver.v2.protocol.binary;

import com.smartfoxserver.bitswarm.sessions.ISession;

/* JADX INFO: loaded from: classes5.dex */
public interface IPacketEncrypter {
    byte[] decrypt(ISession iSession, byte[] bArr);

    byte[] encrypt(ISession iSession, byte[] bArr);
}
