package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import net.sf.json.util.JSONUtils;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Alicekm extends TemplateElement {
    private String id;
    private String type;

    public Alicekm() {
        super(new Object[0]);
    }

    public Alicekm(Attributes attributes) {
        super(new Object[0]);
        this.id = attributes.getValue("id");
        this.type = attributes.getValue("type");
    }

    public Alicekm(String str, String str2, Object... objArr) {
        super(objArr);
        this.id = str;
        this.type = str2;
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
        Alicekm alicekm = (Alicekm) obj;
        return isEquals(this.id, alicekm.id) && isEquals(this.type, alicekm.type);
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getType() {
        return this.type;
    }

    public void setType(String str) {
        this.type = str;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            return String.format("<alicekm id='%s' type='%s'></alicekm>", this.id.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), this.type.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"));
        } catch (NullPointerException unused) {
            return "";
        }
    }
}
