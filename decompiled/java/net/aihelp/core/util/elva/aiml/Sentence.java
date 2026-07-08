package net.aihelp.core.util.elva.aiml;

import java.util.regex.Matcher;
import net.aihelp.core.util.elva.Match;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Sentence extends TemplateElement {
    public Sentence(Attributes attributes) {
        super(new Object[0]);
    }

    public Sentence(Object... objArr) {
        super(objArr);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        String strProcess = super.process(match);
        if (strProcess == null || "".equals(strProcess.trim())) {
            return "";
        }
        Matcher matcher = java.util.regex.Pattern.compile("(^[ \\s]*[a-z]|[\\.\\?!]+[ \\s]*[a-z])").matcher(strProcess);
        StringBuffer stringBuffer = new StringBuffer();
        while (matcher.find()) {
            matcher.appendReplacement(stringBuffer, matcher.group().toUpperCase());
        }
        matcher.appendTail(stringBuffer);
        return stringBuffer.toString();
    }
}
