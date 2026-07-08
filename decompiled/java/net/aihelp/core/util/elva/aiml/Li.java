package net.aihelp.core.util.elva.aiml;

import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Li extends TemplateElement {
    private String name;
    private String value;

    public Li() {
        super(new Object[0]);
    }

    public Li(Attributes attributes) {
        super(new Object[0]);
        this.name = attributes.getValue("name");
        this.value = attributes.getValue("value");
    }

    public Li(String str, String str2, Object... objArr) {
        super(objArr);
        this.name = str;
        this.value = str2;
    }

    private boolean isEquals(Object obj, Object obj2) {
        if (obj == null) {
            return obj2 == null;
        }
        return obj.equals(obj2);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public boolean equals(Object obj) {
        if (!super.equals(obj)) {
            return false;
        }
        Li li = (Li) obj;
        return isEquals(this.name, li.name) && isEquals(this.value, li.value);
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public String getValue() {
        return this.value;
    }

    public void setValue(String str) {
        this.value = str;
    }
}
