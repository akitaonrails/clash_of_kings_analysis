package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Gossip extends TemplateElement {
    public Gossip(Attributes attributes) {
        super(new Object[0]);
    }

    public Gossip(Object... objArr) {
        super(objArr);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        if (match != null) {
            try {
                match.getCallback().getContext().print(super.process(match));
                return "";
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        }
        return "";
    }
}
