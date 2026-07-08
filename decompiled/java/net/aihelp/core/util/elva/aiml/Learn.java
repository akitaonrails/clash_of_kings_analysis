package net.aihelp.core.util.elva.aiml;

import java.net.URL;
import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Learn extends TemplateElement {
    public Learn(Attributes attributes) {
        super(new Object[0]);
    }

    public Learn(Object... objArr) {
        super(objArr);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            new AIMLParser().parse(match.getCallback().getGraphmaster(), new URL(super.process(match)).openStream());
            return "";
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }
}
