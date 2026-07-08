package net.aihelp.core.util.elva.aiml;

import net.aihelp.core.util.elva.Match;
import net.aihelp.core.util.elva.script.Interpreter;
import org.xml.sax.Attributes;

/* JADX INFO: loaded from: classes6.dex */
public class System extends TemplateElement {
    public System(Attributes attributes) {
        super(new Object[0]);
    }

    public System(Object... objArr) {
        super(objArr);
    }

    @Override // net.aihelp.core.util.elva.aiml.TemplateElement
    public String process(Match match) {
        try {
            Interpreter interpreter = (Interpreter) match.getCallback().getContext().property("beanshell.interpreter");
            if (interpreter == null) {
                return "";
            }
            String strProcess = super.process(match);
            interpreter.variable("result", null);
            interpreter.variable("match", match);
            Object objEvaluate = interpreter.evaluate(strProcess);
            Object objVariable = interpreter.variable("result");
            if (objVariable != null) {
                objEvaluate = objVariable;
            }
            interpreter.variable("match", null);
            if (objEvaluate == null) {
                return "";
            }
            return objEvaluate.toString();
        } catch (Exception e) {
            throw new RuntimeException("Evaluation error on <system> tag", e);
        }
    }
}
