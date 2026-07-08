package com.google.zxing.client.result;

import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;

/* JADX INFO: loaded from: classes5.dex */
abstract class AbstractDoCoMoResultParser extends ResultParser {
    AbstractDoCoMoResultParser() {
    }

    static String[] matchDoCoMoPrefixedField(String str, String str2, boolean z) {
        return matchPrefixedField(str, str2, DefaultObjectDumpFormatter.TOKEN_DIVIDER, z);
    }

    static String matchSingleDoCoMoPrefixedField(String str, String str2, boolean z) {
        return matchSinglePrefixedField(str, str2, DefaultObjectDumpFormatter.TOKEN_DIVIDER, z);
    }
}
