package com.google.zxing.client.result;

import com.google.zxing.Result;
import com.indicative.client.android.Indicative;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;

/* JADX INFO: loaded from: classes5.dex */
public final class WifiResultParser extends ResultParser {
    @Override // com.google.zxing.client.result.ResultParser
    public WifiParsedResult parse(Result result) {
        String strSubstring;
        String strMatchSinglePrefixedField;
        String massagedText = getMassagedText(result);
        if (!massagedText.startsWith("WIFI:") || (strMatchSinglePrefixedField = matchSinglePrefixedField("S:", (strSubstring = massagedText.substring(5)), DefaultObjectDumpFormatter.TOKEN_DIVIDER, false)) == null || strMatchSinglePrefixedField.isEmpty()) {
            return null;
        }
        String strMatchSinglePrefixedField2 = matchSinglePrefixedField("P:", strSubstring, DefaultObjectDumpFormatter.TOKEN_DIVIDER, false);
        String strMatchSinglePrefixedField3 = matchSinglePrefixedField("T:", strSubstring, DefaultObjectDumpFormatter.TOKEN_DIVIDER, false);
        if (strMatchSinglePrefixedField3 == null) {
            strMatchSinglePrefixedField3 = "nopass";
        }
        return new WifiParsedResult(strMatchSinglePrefixedField3, strMatchSinglePrefixedField, strMatchSinglePrefixedField2, Boolean.parseBoolean(matchSinglePrefixedField("H:", strSubstring, DefaultObjectDumpFormatter.TOKEN_DIVIDER, false)), matchSinglePrefixedField("I:", strSubstring, DefaultObjectDumpFormatter.TOKEN_DIVIDER, false), matchSinglePrefixedField(Indicative.Alias.PAYLOAD_PREFIX, strSubstring, DefaultObjectDumpFormatter.TOKEN_DIVIDER, false), matchSinglePrefixedField("E:", strSubstring, DefaultObjectDumpFormatter.TOKEN_DIVIDER, false), matchSinglePrefixedField("H:", strSubstring, DefaultObjectDumpFormatter.TOKEN_DIVIDER, false));
    }
}
