package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Get extends TemplateElement {
    private String name;

    public Get(Attributes attributes) {
        super(new Object[0]);
        this.name = attributes.getValue(0);
    }

    public Get(String str) {
        super(new Object[0]);
        this.name = str;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        if (obj == null || !(obj instanceof Get)) {
            return false;
        }
        return this.name.equals(((Get) obj).name);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public int hashCode() {
        return this.name.hashCode();
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            String str = (String) match.getCallback().getContext().property("predicate." + this.name);
            return str != null ? str : "";
        } catch (NullPointerException unused) {
            return "";
        }
    }
}
