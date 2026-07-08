package sfs2x.client.entities.match;

/* JADX INFO: loaded from: classes7.dex */
public enum LogicOperator {
    AND("AND"),
    OR("OR");

    private final String id;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static LogicOperator[] valuesCustom() {
        LogicOperator[] logicOperatorArrValuesCustom = values();
        int length = logicOperatorArrValuesCustom.length;
        LogicOperator[] logicOperatorArr = new LogicOperator[length];
        System.arraycopy(logicOperatorArrValuesCustom, 0, logicOperatorArr, 0, length);
        return logicOperatorArr;
    }

    LogicOperator(String str) {
        this.id = str;
    }

    public String getId() {
        return this.id;
    }
}
