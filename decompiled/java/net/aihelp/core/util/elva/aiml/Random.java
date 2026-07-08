package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Random extends TemplateElement {
    public Random() {
        super(new Object[0]);
    }

    public Random(Attributes attributes) {
        super(new Object[0]);
    }

    public Random(Object... objArr) {
        super(objArr);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        return getChildren(match.getCallback().getContext().random().nextInt(children().size())).process(match);
    }
}
