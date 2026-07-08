package com.alibaba.fastjson.parser;

import com.amazonaws.services.s3.model.InstructionFileId;
import java.lang.reflect.Type;
import sfs2x.client.entities.variables.SFSBuddyVariable;

/* JADX INFO: loaded from: classes.dex */
public class ParseContext {
    private final Object fieldName;
    private Object object;
    private final ParseContext parent;
    private Type type;

    public ParseContext(ParseContext parseContext, Object obj, Object obj2) {
        this.parent = parseContext;
        this.object = obj;
        this.fieldName = obj2;
    }

    public Type getType() {
        return this.type;
    }

    public void setType(Type type) {
        this.type = type;
    }

    public Object getObject() {
        return this.object;
    }

    public void setObject(Object obj) {
        this.object = obj;
    }

    public ParseContext getParentContext() {
        return this.parent;
    }

    public String getPath() {
        if (this.parent == null) {
            return SFSBuddyVariable.OFFLINE_PREFIX;
        }
        if (this.fieldName instanceof Integer) {
            return this.parent.getPath() + "[" + this.fieldName + "]";
        }
        return this.parent.getPath() + InstructionFileId.DOT + this.fieldName;
    }

    public String toString() {
        return getPath();
    }
}
