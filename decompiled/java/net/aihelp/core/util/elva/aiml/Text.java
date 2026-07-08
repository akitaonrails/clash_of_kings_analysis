package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;

/* JADX INFO: loaded from: classes6.dex */
public class Text extends TemplateElement {
    private final String value;

    public Text(String str) {
        super(new Object[0]);
        this.value = str;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        if (obj == null) {
            return false;
        }
        String string = obj.toString();
        if (string != null) {
            return string.equals(this.value);
        }
        return this.value == null;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public int hashCode() {
        String str = this.value;
        if (str == null) {
            return 0;
        }
        return str.hashCode();
    }

    public String toString() {
        return this.value;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        return this.value;
    }
}
