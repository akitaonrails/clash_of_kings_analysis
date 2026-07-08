package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Id extends TemplateElement {
    public Id() {
        super(new Object[0]);
    }

    public Id(Attributes attributes) {
        super(new Object[0]);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        if (super.equals(obj)) {
            return toString().equals(obj.toString());
        }
        return false;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public int hashCode() {
        return process(null).hashCode();
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        if (match == null) {
            return "unknown";
        }
        return match.getCallback().getContext().id();
    }
}
