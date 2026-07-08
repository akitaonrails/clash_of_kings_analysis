package com.tencent.bugly.proguard;

/* JADX INFO: compiled from: BUGLY */
/* JADX INFO: loaded from: classes5.dex */
public final class am extends k implements Cloneable {
    private static byte[] d;

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private byte f617a;
    private String b;
    private byte[] c;

    @Override // com.tencent.bugly.proguard.k
    public final void a(StringBuilder sb, int i) {
    }

    public am() {
        this.f617a = (byte) 0;
        this.b = "";
        this.c = null;
    }

    public am(byte b, String str, byte[] bArr) {
        this.f617a = b;
        this.b = str;
        this.c = bArr;
    }

    @Override // com.tencent.bugly.proguard.k
    public final void a(j jVar) {
        jVar.a(this.f617a, 0);
        jVar.a(this.b, 1);
        byte[] bArr = this.c;
        if (bArr != null) {
            jVar.a(bArr, 2);
        }
    }

    @Override // com.tencent.bugly.proguard.k
    public final void a(i iVar) {
        this.f617a = iVar.a(this.f617a, 0, true);
        this.b = iVar.b(1, true);
        if (d == null) {
            d = new byte[]{0};
        }
        this.c = iVar.c(2, false);
    }
}
