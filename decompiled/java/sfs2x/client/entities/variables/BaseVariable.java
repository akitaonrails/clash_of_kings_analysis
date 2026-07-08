package sfs2x.client.entities.variables;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.entities.data.SFSArray;

/* JADX INFO: loaded from: classes7.dex */
public class BaseVariable implements Variable {
    protected String name;
    protected int type;
    protected Object val;

    public BaseVariable(String str, Object obj) {
        this(str, obj, -1);
    }

    public BaseVariable(String str, Object obj, int i) {
        this.name = str;
        if (i > -1) {
            this.val = obj;
            this.type = i;
        } else {
            setValue(obj);
        }
    }

    @Override // sfs2x.client.entities.variables.Variable
    public String getName() {
        return this.name;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public int getType() {
        return this.type;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public Object getValue() {
        return this.val;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public Boolean getBoolValue() {
        return (Boolean) this.val;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public Integer getIntValue() {
        return (Integer) this.val;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public Double getDoubleValue() {
        return (Double) this.val;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public String getStringValue() {
        return (String) this.val;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public ISFSObject getSFSObjectValue() {
        return (ISFSObject) this.val;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public ISFSArray getSFSArrayValue() {
        return (ISFSArray) this.val;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public boolean isNull() {
        return this.type == 0;
    }

    @Override // sfs2x.client.entities.variables.Variable
    public ISFSArray toSFSArray() {
        SFSArray sFSArray = new SFSArray();
        sFSArray.addUtfString(this.name);
        sFSArray.addByte((byte) this.type);
        populateArrayWithValue(sFSArray);
        return sFSArray;
    }

    protected void populateArrayWithValue(ISFSArray iSFSArray) {
        switch (this.type) {
            case 0:
                iSFSArray.addNull();
                break;
            case 1:
                iSFSArray.addBool(getBoolValue().booleanValue());
                break;
            case 2:
                iSFSArray.addInt(getIntValue().intValue());
                break;
            case 3:
                iSFSArray.addDouble(getDoubleValue().doubleValue());
                break;
            case 4:
                iSFSArray.addUtfString(getStringValue());
                break;
            case 5:
                iSFSArray.addSFSObject(getSFSObjectValue());
                break;
            case 6:
                iSFSArray.addSFSArray(getSFSArrayValue());
                break;
        }
    }

    protected void setValue(Object obj) {
        this.val = obj;
        if (obj == null) {
            this.type = 0;
            return;
        }
        if (obj instanceof Boolean) {
            this.type = 1;
            return;
        }
        if (obj instanceof Integer) {
            this.type = 2;
            return;
        }
        if (obj instanceof Double) {
            this.type = 3;
            return;
        }
        if (obj instanceof String) {
            this.type = 4;
            return;
        }
        String simpleName = obj.getClass().getSimpleName();
        if (simpleName.equals("SFSObject")) {
            this.type = 5;
        } else if (simpleName.equals("SFSArray")) {
            this.type = 6;
        } else {
            throw new IllegalArgumentException("Unsupport SFS Variable type: " + simpleName);
        }
    }
}
