package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import net.sf.json.util.JSONUtils;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Srai extends TemplateElement {
    private String externalName;
    private String id;
    private String type;
    private String url;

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

    public String getExternalName() {
        return this.externalName;
    }

    public void setExternalName(String str) {
        this.externalName = str;
    }

    public String getUrl() {
        return this.url;
    }

    public void setUrl(String str) {
        this.url = str;
    }

    public Srai() {
        super(new Object[0]);
    }

    public Srai(Attributes attributes) {
        super(new Object[0]);
        this.id = attributes.getValue("id");
        this.type = attributes.getValue("type");
        this.externalName = attributes.getValue("externalName");
        this.url = attributes.getValue("url");
    }

    public Srai(String str, String str2, String str3, String str4, Object... objArr) {
        super(objArr);
        this.id = str;
        this.type = str2;
        this.externalName = str3;
        this.url = str4;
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
        Srai srai = (Srai) obj;
        return isEquals(this.id, srai.id) && isEquals(this.type, srai.type) && isEquals(this.externalName, srai.externalName) && isEquals(this.url, srai.url);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            return String.format("<srai id='%s' type='%s' externalName='%s' url='%s'></srai>", this.id.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), this.type.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), this.externalName.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), this.url.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"));
        } catch (NullPointerException unused) {
            return "";
        }
    }
}
