package net.aihelp.core.util.elva.script;

/* JADX INFO: loaded from: classes6.dex */
public interface Interpreter {
    Object evaluate(String str) throws InterpretingException;

    Object variable(String str) throws InterpretingException;

    void variable(String str, Object obj) throws InterpretingException;
}
