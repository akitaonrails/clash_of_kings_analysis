package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Topicstar extends TemplateElement {
    private int index;

    public Topicstar(Attributes attributes) {
        super(new Object[0]);
        String value = attributes.getValue(0);
        if (value == null) {
            this.index = 1;
        } else {
            this.index = Integer.parseInt(value);
        }
    }

    public Topicstar(int i) {
        super(new Object[0]);
        this.index = i;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        return super.equals(obj) && this.index == ((Topicstar) obj).index;
    }

    public String toString() {
        return "<topicstar index=\"" + this.index + "\">";
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        String strWildcard = match.wildcard(Match.Section.TOPIC, this.index);
        return strWildcard != null ? strWildcard.trim() : "";
    }
}
