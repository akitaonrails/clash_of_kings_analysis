package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import net.sf.json.util.JSONUtils;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Action extends TemplateElement {
    private String name;
    private String reply;

    public Action() {
        super(new Object[0]);
    }

    public Action(Attributes attributes) {
        super(new Object[0]);
        this.name = attributes.getValue("name");
        this.reply = attributes.getValue("reply");
    }

    public Action(String str, String str2, Object... objArr) {
        super(objArr);
        this.name = str;
        this.reply = str2;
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
        Action action = (Action) obj;
        return isEquals(this.name, action.name) && isEquals(this.reply, action.reply);
    }

    public String getTitle() {
        return this.name;
    }

    public void setTitle(String str) {
        this.name = str;
    }

    public String getContent() {
        return this.reply;
    }

    public void setContent(String str) {
        this.reply = str;
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            return String.format("<action name='%s' reply='%s'></action>", this.name.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"), this.reply.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace(JSONUtils.DOUBLE_QUOTE, "&quot;").replace(JSONUtils.SINGLE_QUOTE, "&apos;"));
        } catch (NullPointerException unused) {
            return "";
        }
    }
}
