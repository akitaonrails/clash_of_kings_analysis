package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Size extends TemplateElement {
    public Size() {
        super(new Object[0]);
    }

    public Size(Attributes attributes) {
        super(new Object[0]);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            return Integer.toString(match.getCallback().getGraphmaster().size());
        } catch (NullPointerException unused) {
            return "0";
        }
    }
}
