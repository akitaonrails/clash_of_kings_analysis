package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Uppercase extends TemplateElement {
    public Uppercase(Attributes attributes) {
        super(new Object[0]);
    }

    public Uppercase(Object... objArr) {
        super(objArr);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        String strProcess = super.process(match);
        if (strProcess != null) {
            return strProcess.toUpperCase();
        }
        return "";
    }
}
