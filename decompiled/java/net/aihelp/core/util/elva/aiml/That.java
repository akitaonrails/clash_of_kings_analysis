package net.aihelp.core.util.elva.aiml;

import java.util.Arrays;
import java.util.Iterator;
import java.util.LinkedList;
import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class That extends TemplateElement {
    private static final String[] STRING_ARRAY = new String[0];
    private int responseIndex;
    private int sentenceIndex;

    public That(Attributes attributes) {
        super(new Object[0]);
        this.responseIndex = 1;
        this.sentenceIndex = 1;
        String value = attributes.getValue(0);
        if (value == null) {
            return;
        }
        String[] strArrSplit = value.split(",");
        this.responseIndex = Integer.parseInt(strArrSplit[0].trim());
        if (strArrSplit.length > 1) {
            this.sentenceIndex = Integer.parseInt(strArrSplit[1].trim());
        }
    }

    public That(Object... objArr) {
        super(objArr);
        this.responseIndex = 1;
        this.sentenceIndex = 1;
    }

    public That(int i, int i2) {
        super(new Object[0]);
        this.responseIndex = i;
        this.sentenceIndex = i2;
    }

    public String[] elements() {
        TemplateElement[] children = getChildren();
        LinkedList linkedList = new LinkedList();
        try {
            for (TemplateElement templateElement : children) {
                linkedList.addAll(Arrays.asList(templateElement.toString().trim().split(" ")));
            }
        } catch (Exception unused) {
        }
        return (String[]) linkedList.toArray(STRING_ARRAY);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        if (obj == null || !(obj instanceof That)) {
            return false;
        }
        That that = (That) obj;
        return this.responseIndex == that.responseIndex && this.sentenceIndex == that.sentenceIndex;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public int hashCode() {
        return this.responseIndex + this.sentenceIndex;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        if (match == null) {
            return "";
        }
        return match.getCallback().getContext().getResponses(this.responseIndex - 1).getSentences(this.sentenceIndex - 1).trimOriginal();
    }

    public String toString() {
        if (children().size() == 0) {
            return "<that index=\"" + this.responseIndex + ", " + this.sentenceIndex + "\"/>";
        }
        StringBuilder sb = new StringBuilder("<that>");
        Iterator<TemplateElement> it = children().iterator();
        while (it.hasNext()) {
            sb.append(it.next());
        }
        sb.append("</that>");
        return sb.toString();
    }
}
