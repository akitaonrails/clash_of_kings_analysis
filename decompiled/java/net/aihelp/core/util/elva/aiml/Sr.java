package net.aihelp.core.util.elva.aiml;

import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Sr extends Srai {
    public Sr(Attributes attributes) {
        super(attributes);
        setChildren(new TemplateElement[]{new Star(attributes)});
    }
}
