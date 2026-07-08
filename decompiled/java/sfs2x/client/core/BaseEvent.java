package sfs2x.client.core;

import com.amazonaws.services.s3.internal.Constants;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes7.dex */
public class BaseEvent {
    private Map<String, Object> arguments;
    protected Object target;
    protected String type;

    public Object getTarget() {
        return this.target;
    }

    public void setTarget(Object obj) {
        this.target = obj;
    }

    public String getType() {
        return this.type;
    }

    public String toString() {
        StringBuilder sb = new StringBuilder(String.valueOf(this.type));
        sb.append(" [ ");
        Object obj = this.target;
        sb.append(obj != null ? obj.toString() : Constants.NULL_VERSION_ID);
        sb.append(" ]");
        return sb.toString();
    }

    public BaseEvent clone() {
        return new BaseEvent(this.type, getArguments());
    }

    public BaseEvent(String str) {
        this.type = str;
        if (getArguments() == null) {
            setArguments(new HashMap());
        }
    }

    public BaseEvent(String str, Map<String, Object> map) {
        this.type = str;
        setArguments(map);
        if (getArguments() == null) {
            setArguments(new HashMap());
        }
    }

    public void setArguments(Map<String, Object> map) {
        this.arguments = map;
    }

    public Map<String, Object> getArguments() {
        return this.arguments;
    }
}
