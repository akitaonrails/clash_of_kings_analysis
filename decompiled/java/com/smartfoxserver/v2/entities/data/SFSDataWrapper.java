package com.smartfoxserver.v2.entities.data;

/* JADX INFO: loaded from: classes5.dex */
public class SFSDataWrapper {
    private Object object;
    private SFSDataType typeId;

    public SFSDataWrapper(SFSDataType sFSDataType, Object obj) {
        this.typeId = sFSDataType;
        this.object = obj;
    }

    public SFSDataType getTypeId() {
        return this.typeId;
    }

    public Object getObject() {
        return this.object;
    }
}
