package com.gamelumi.sdk.interf;

import java.io.IOException;

/* JADX INFO: loaded from: classes3.dex */
public interface OnNetServiceListener {
    void onFailure(String str, IOException iOException);

    void onNetDisconnected(String str, String str2);

    void onResponse(String str) throws Exception;
}
