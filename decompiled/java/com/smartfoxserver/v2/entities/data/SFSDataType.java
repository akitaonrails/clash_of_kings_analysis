package com.smartfoxserver.v2.entities.data;

/* JADX INFO: loaded from: classes5.dex */
public enum SFSDataType {
    NULL(0),
    BOOL(1),
    BYTE(2),
    SHORT(3),
    INT(4),
    LONG(5),
    FLOAT(6),
    DOUBLE(7),
    UTF_STRING(8),
    BOOL_ARRAY(9),
    BYTE_ARRAY(10),
    SHORT_ARRAY(11),
    INT_ARRAY(12),
    LONG_ARRAY(13),
    FLOAT_ARRAY(14),
    DOUBLE_ARRAY(15),
    UTF_STRING_ARRAY(16),
    SFS_ARRAY(17),
    SFS_OBJECT(18),
    CLASS(19);

    private int typeID;

    public static SFSDataType fromClass(Class cls) {
        return null;
    }

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static SFSDataType[] valuesCustom() {
        SFSDataType[] sFSDataTypeArrValuesCustom = values();
        int length = sFSDataTypeArrValuesCustom.length;
        SFSDataType[] sFSDataTypeArr = new SFSDataType[length];
        System.arraycopy(sFSDataTypeArrValuesCustom, 0, sFSDataTypeArr, 0, length);
        return sFSDataTypeArr;
    }

    SFSDataType(int i) {
        this.typeID = i;
    }

    public static SFSDataType fromTypeId(int i) {
        for (SFSDataType sFSDataType : valuesCustom()) {
            if (sFSDataType.getTypeID() == i) {
                return sFSDataType;
            }
        }
        throw new IllegalArgumentException("Unknown typeId for SFSDataType");
    }

    public int getTypeID() {
        return this.typeID;
    }
}
