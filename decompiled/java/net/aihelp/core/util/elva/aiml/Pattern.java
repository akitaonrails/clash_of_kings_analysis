package net.aihelp.core.util.elva.aiml;

import java.util.Arrays;
import java.util.Iterator;
import java.util.List;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Pattern implements AIMLElement {
    private int hashCode;
    private String[] pattern;

    public Pattern() {
    }

    public Pattern(String str) {
        String[] strArrSplit = str.trim().split(" ");
        this.pattern = strArrSplit;
        this.hashCode = Arrays.hashCode(strArrSplit);
    }

    public Pattern(Attributes attributes) {
    }

    @Override // net.aihelp.core.util.elva.aiml.AIMLElement
    public void appendChild(AIMLElement aIMLElement) {
        String string = aIMLElement.toString();
        String[] strArr = this.pattern;
        if (strArr == null) {
            this.pattern = new String[]{string};
            return;
        }
        int length = strArr.length;
        String[] strArr2 = new String[length + 1];
        java.lang.System.arraycopy(strArr, 0, strArr2, 0, length);
        strArr2[length] = string;
        this.pattern = strArr2;
    }

    @Override // net.aihelp.core.util.elva.aiml.AIMLElement
    public void appendChildren(List<AIMLElement> list) {
        StringBuilder sb = new StringBuilder();
        Iterator<AIMLElement> it = list.iterator();
        while (it.hasNext()) {
            sb.append(it.next());
        }
        String[] strArrSplit = sb.toString().trim().split(" ");
        this.pattern = strArrSplit;
        this.hashCode = Arrays.hashCode(strArrSplit);
    }

    public boolean equals(Object obj) {
        if (obj == null || !(obj instanceof Pattern)) {
            return false;
        }
        return Arrays.equals(this.pattern, ((Pattern) obj).pattern);
    }

    public int hashCode() {
        return this.hashCode;
    }

    public String toString() {
        StringBuilder sb = new StringBuilder();
        int length = this.pattern.length;
        int i = 0;
        while (true) {
            sb.append(this.pattern[i]);
            i++;
            if (i < length) {
                sb.append(" ");
            } else {
                return sb.toString();
            }
        }
    }

    public String[] getElements() {
        return this.pattern;
    }

    public void setElements(String[] strArr) {
        this.pattern = strArr;
        this.hashCode = Arrays.hashCode(strArr);
    }
}
