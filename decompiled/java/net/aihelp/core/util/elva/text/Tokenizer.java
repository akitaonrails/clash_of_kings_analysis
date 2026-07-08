package net.aihelp.core.util.elva.text;

import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import net.aihelp.core.util.elva.config.TokenizerConfig;
import net.aihelp.core.util.elva.util.Escaper;

/* JADX INFO: loaded from: classes6.dex */
public class Tokenizer {
    private Boolean ignoreWhitespace;
    private Pattern pattern;
    private String[] splitters;

    public Tokenizer() {
    }

    public Tokenizer(String... strArr) {
        setIgnoreWhitespace(true);
        setSplitters(strArr);
    }

    public Tokenizer(TokenizerConfig tokenizerConfig) {
        this(tokenizerConfig.splitters());
    }

    private void afterSetProperty() {
        String str;
        String str2;
        String[] strArr = this.splitters;
        if (strArr == null || this.ignoreWhitespace == null) {
            return;
        }
        int length = strArr.length;
        String str3 = "";
        int i = 0;
        while (true) {
            str = str3 + Escaper.escapeRegex(this.splitters[i]);
            i++;
            if (i >= length) {
                break;
            }
            str3 = str + '|';
        }
        if (this.ignoreWhitespace.booleanValue()) {
            str2 = "(" + str + ")[ \\s]*|[ \\s]+";
        } else {
            str2 = "(" + str + "|[ \\s]+)";
        }
        this.pattern = Pattern.compile(str2);
    }

    public List<String> tokenize(String str) {
        ArrayList arrayList = new ArrayList();
        Matcher matcher = this.pattern.matcher(str);
        int length = 0;
        while (matcher.find()) {
            try {
                int iStart = matcher.start();
                String strSubstring = str.substring(length, iStart);
                if (strSubstring.length() > 0) {
                    arrayList.add(strSubstring);
                }
                String strGroup = matcher.group(1);
                if (strGroup != null) {
                    arrayList.add(strGroup);
                }
                length = matcher.group().length() + iStart;
            } catch (Exception unused) {
            }
        }
        if (length < str.length()) {
            arrayList.add(str.substring(length));
        }
        return arrayList;
    }

    public String toString(List<String> list) {
        int size = list.size();
        int i = 0;
        String str = list.get(0);
        String str2 = "";
        while (true) {
            String str3 = str2 + str;
            i++;
            if (i >= size) {
                return str3;
            }
            String str4 = list.get(i);
            if (!this.pattern.matcher(str4).matches()) {
                str3 = str3 + ' ';
            }
            str2 = str3;
            str = str4;
        }
    }

    public boolean getIgnoreWhitespace() {
        return this.ignoreWhitespace.booleanValue();
    }

    public void setIgnoreWhitespace(boolean z) {
        this.ignoreWhitespace = Boolean.valueOf(z);
        afterSetProperty();
    }

    public String[] getSplitters() {
        return this.splitters;
    }

    public void setSplitters(String[] strArr) {
        this.splitters = strArr;
        afterSetProperty();
    }
}
