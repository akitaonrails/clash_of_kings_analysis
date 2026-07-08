package sfs2x.client.entities.match;

/* JADX INFO: loaded from: classes7.dex */
public enum NumberMatch implements IMatcher {
    EQUALS("=="),
    NOT_EQUALS("!="),
    GREATER_THAN(">"),
    GREATER_THAN_OR_EQUAL_TO(">="),
    LESS_THAN("<"),
    LESS_THAN_OR_EQUAL_TO("<=");

    private static final int TYPE_ID = 1;
    private String symbol;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static NumberMatch[] valuesCustom() {
        NumberMatch[] numberMatchArrValuesCustom = values();
        int length = numberMatchArrValuesCustom.length;
        NumberMatch[] numberMatchArr = new NumberMatch[length];
        System.arraycopy(numberMatchArrValuesCustom, 0, numberMatchArr, 0, length);
        return numberMatchArr;
    }

    @Override // sfs2x.client.entities.match.IMatcher
    public int getType() {
        return 1;
    }

    NumberMatch(String str) {
        this.symbol = str;
    }

    @Override // sfs2x.client.entities.match.IMatcher
    public String getSymbol() {
        return this.symbol;
    }
}
