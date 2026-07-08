package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Context;
import net.aihelp.core.util.elva.ElvaBot;
import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Set extends TemplateElement {
    private String name;

    public Set(Attributes attributes) {
        super(new Object[0]);
        this.name = attributes.getValue(0);
    }

    public Set(String str, Object... objArr) {
        super(objArr);
        this.name = str;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        if (obj == null) {
            return false;
        }
        Set set = (Set) obj;
        if (this.name.equals(set.name)) {
            return super.equals(set);
        }
        return false;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        String strProcess = super.process(match);
        if (match == null) {
            return "<set name=\"" + this.name + "\">" + strProcess + "</set>";
        }
        ElvaBot callback = match.getCallback();
        Context context = callback != null ? callback.getContext() : null;
        if (context == null) {
            return strProcess;
        }
        context.property("predicate." + this.name, strProcess);
        return strProcess;
    }
}
