package sfs2x.client.entities.match;

/* JADX INFO: loaded from: classes7.dex */
public enum StringMatch implements IMatcher {
    EQUALS("=="),
    NOT_EQUALS("!="),
    CONTAINS("contains"),
    STARTS_WITH("startsWith"),
    ENDS_WITH("endsWith");

    private static final int TYPE_ID = 2;
    private String symbol;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static StringMatch[] valuesCustom() {
        StringMatch[] stringMatchArrValuesCustom = values();
        int length = stringMatchArrValuesCustom.length;
        StringMatch[] stringMatchArr = new StringMatch[length];
        System.arraycopy(stringMatchArrValuesCustom, 0, stringMatchArr, 0, length);
        return stringMatchArr;
    }

    @Override // sfs2x.client.entities.match.IMatcher
    public int getType() {
        return 2;
    }

    StringMatch(String str) {
        this.symbol = str;
    }

    @Override // sfs2x.client.entities.match.IMatcher
    public String getSymbol() {
        return this.symbol;
    }
}
