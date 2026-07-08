package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Star extends TemplateElement {
    private int index;

    public Star(Attributes attributes) {
        super(new Object[0]);
        String value = attributes.getValue(0);
        this.index = value != null ? Integer.parseInt(value) : 1;
    }

    public Star(int i) {
        super(new Object[0]);
        this.index = i;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        return obj != null && (obj instanceof Star) && this.index == ((Star) obj).index;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public int hashCode() {
        return this.index;
    }

    public String toString() {
        return "<star index=\"" + this.index + "\"/>";
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        String strWildcard = match.wildcard(Match.Section.PATTERN, this.index);
        return strWildcard != null ? strWildcard.trim() : "";
    }
}
