package sfs2x.client.entities.match;

/* JADX INFO: loaded from: classes7.dex */
public enum BoolMatch implements IMatcher {
    EQUALS("=="),
    NOT_EQUALS("!=");

    private static final int TYPE_ID = 0;
    private String symbol;

    /* JADX INFO: renamed from: values, reason: to resolve conflict with enum method */
    public static BoolMatch[] valuesCustom() {
        BoolMatch[] boolMatchArrValuesCustom = values();
        int length = boolMatchArrValuesCustom.length;
        BoolMatch[] boolMatchArr = new BoolMatch[length];
        System.arraycopy(boolMatchArrValuesCustom, 0, boolMatchArr, 0, length);
        return boolMatchArr;
    }

    @Override // sfs2x.client.entities.match.IMatcher
    public int getType() {
        return 0;
    }

    BoolMatch(String str) {
        this.symbol = str;
    }

    @Override // sfs2x.client.entities.match.IMatcher
    public String getSymbol() {
        return this.symbol;
    }
}
