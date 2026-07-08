package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import net.aihelp.core.util.elva.script.Interpreter;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class Javascript extends TemplateElement {
    public Javascript(Attributes attributes) {
        super(new Object[0]);
    }

    public Javascript(Object... objArr) {
        super(objArr);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            Interpreter interpreter = (Interpreter) match.getCallback().getContext().property("javascript.interpreter");
            if (interpreter == null) {
                return "";
            }
            String strProcess = super.process(match);
            interpreter.variable("result", null);
            Object objEvaluate = interpreter.evaluate(strProcess);
            Object objVariable = interpreter.variable("result");
            if (objVariable != null) {
                objEvaluate = objVariable;
            }
            if (objEvaluate == null) {
                return "";
            }
            return objEvaluate.toString();
        } catch (Exception e) {
            throw new RuntimeException("Evaluation error on <javascript> tag", e);
        }
    }
}
