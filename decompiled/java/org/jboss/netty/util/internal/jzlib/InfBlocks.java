package org.jboss.netty.util.internal.jzlib;

import androidx.core.app.FrameMetricsAggregator;
import com.google.android.gms.location.places.Place;

/* JADX INFO: loaded from: classes7.dex */
final class InfBlocks {
    private static final int BAD = 9;
    private static final int BTREE = 4;
    private static final int CODES = 6;
    private static final int DONE = 8;
    private static final int DRY = 7;
    private static final int DTREE = 5;
    private static final int LENS = 1;
    private static final int STORED = 2;
    private static final int TABLE = 3;
    private static final int TYPE = 0;
    int bitb;
    int bitk;
    private int[] blens;
    private long check;
    private final Object checkfn;
    final int end;
    private int index;
    private int last;
    private int left;
    int read;
    private int table;
    byte[] window;
    int write;
    private static final int[] inflate_mask = {0, 1, 3, 7, 15, 31, 63, 127, 255, FrameMetricsAggregator.EVERY_DURATION, Place.TYPE_SUBLOCALITY_LEVEL_1, 2047, 4095, 8191, 16383, 32767, 65535};
    private static final int[] border = {16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15};
    private final int[] bb = new int[1];
    private final int[] tb = new int[1];
    private final InfCodes codes = new InfCodes();
    private final InfTree inftree = new InfTree();
    private int[] hufts = new int[4320];
    private int mode = 0;

    InfBlocks(ZStream zStream, Object obj, int i) {
        this.window = new byte[i];
        this.end = i;
        this.checkfn = obj;
        reset(zStream, null);
    }

    void reset(ZStream zStream, long[] jArr) {
        if (jArr != null) {
            jArr[0] = this.check;
        }
        this.mode = 0;
        this.bitk = 0;
        this.bitb = 0;
        this.write = 0;
        this.read = 0;
        if (this.checkfn != null) {
            long jAdler32 = Adler32.adler32(0L, null, 0, 0);
            this.check = jAdler32;
            zStream.adler = jAdler32;
        }
    }

    /* JADX WARN: Code restructure failed: missing block: B:121:0x03a8, code lost:
    
        r34.blens = null;
        r34.mode = 9;
        r35.msg = "invalid bit length repeat";
        r34.bitb = r1;
        r34.bitk = r15;
        r35.avail_in = r9;
        r35.total_in += (long) (r3 - r35.next_in_index);
        r35.next_in_index = r3;
        r34.write = r7;
     */
    /* JADX WARN: Code restructure failed: missing block: B:122:0x03cb, code lost:
    
        return inflate_flush(r35, -3);
     */
    /* JADX WARN: Code restructure failed: missing block: B:124:0x03d0, code lost:
    
        r34.mode = r1;
        r35.msg = "too many length or distance symbols";
        r34.bitb = r4;
        r34.bitk = r5;
        r35.avail_in = r3;
        r35.total_in += (long) (r2 - r35.next_in_index);
        r35.next_in_index = r2;
        r34.write = r7;
     */
    /* JADX WARN: Code restructure failed: missing block: B:125:0x03ee, code lost:
    
        return inflate_flush(r35, r14);
     */
    /* JADX WARN: Code restructure failed: missing block: B:77:0x026b, code lost:
    
        r34.write = r13;
        r1 = inflate_flush(r35, r1);
        r13 = r34.write;
     */
    /* JADX WARN: Code restructure failed: missing block: B:78:0x0275, code lost:
    
        if (r34.read == r13) goto L81;
     */
    /* JADX WARN: Code restructure failed: missing block: B:79:0x0277, code lost:
    
        r34.bitb = r4;
        r34.bitk = r5;
        r35.avail_in = r3;
        r35.total_in += (long) (r2 - r35.next_in_index);
        r35.next_in_index = r2;
        r34.write = r13;
     */
    /* JADX WARN: Code restructure failed: missing block: B:80:0x028f, code lost:
    
        return inflate_flush(r35, r1);
     */
    /* JADX WARN: Code restructure failed: missing block: B:81:0x0290, code lost:
    
        r34.mode = 8;
     */
    /* JADX WARN: Code restructure failed: missing block: B:82:0x0294, code lost:
    
        r34.bitb = r4;
        r34.bitk = r5;
        r35.avail_in = r3;
        r35.total_in += (long) (r2 - r35.next_in_index);
        r35.next_in_index = r2;
        r34.write = r13;
     */
    /* JADX WARN: Code restructure failed: missing block: B:83:0x02ad, code lost:
    
        return inflate_flush(r35, 1);
     */
    /* JADX WARN: Removed duplicated region for block: B:235:0x018e A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:246:0x0139 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:39:0x00e2 A[ADDED_TO_REGION, LOOP:6: B:39:0x00e2->B:41:0x00e6, LOOP_START, PHI: r4 r5 r6 r7 r14
      0x00e2: PHI (r4v27 int) = (r4v22 int), (r4v29 int) binds: [B:38:0x00e0, B:41:0x00e6] A[DONT_GENERATE, DONT_INLINE]
      0x00e2: PHI (r5v42 int) = (r5v40 int), (r5v44 int) binds: [B:38:0x00e0, B:41:0x00e6] A[DONT_GENERATE, DONT_INLINE]
      0x00e2: PHI (r6v29 int) = (r6v27 int), (r6v30 int) binds: [B:38:0x00e0, B:41:0x00e6] A[DONT_GENERATE, DONT_INLINE]
      0x00e2: PHI (r7v18 int) = (r7v16 int), (r7v19 int) binds: [B:38:0x00e0, B:41:0x00e6] A[DONT_GENERATE, DONT_INLINE]
      0x00e2: PHI (r14v10 int) = (r14v9 int), (r14v11 int) binds: [B:38:0x00e0, B:41:0x00e6] A[DONT_GENERATE, DONT_INLINE]] */
    /* JADX WARN: Removed duplicated region for block: B:47:0x012c A[LOOP:7: B:45:0x0126->B:47:0x012c, LOOP_END] */
    /* JADX WARN: Removed duplicated region for block: B:84:0x02ae  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    int proc(org.jboss.netty.util.internal.jzlib.ZStream r35, int r36) {
        /*
            Method dump skipped, instruction units count: 1466
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.util.internal.jzlib.InfBlocks.proc(org.jboss.netty.util.internal.jzlib.ZStream, int):int");
    }

    void free(ZStream zStream) {
        reset(zStream, null);
        this.window = null;
        this.hufts = null;
    }

    void set_dictionary(byte[] bArr, int i, int i2) {
        System.arraycopy(bArr, i, this.window, 0, i2);
        this.write = i2;
        this.read = i2;
    }

    int sync_point() {
        return this.mode == 1 ? 1 : 0;
    }

    int inflate_flush(ZStream zStream, int i) {
        int i2 = zStream.next_out_index;
        int i3 = this.read;
        int i4 = this.write;
        if (i3 > i4) {
            i4 = this.end;
        }
        int i5 = i4 - i3;
        if (i5 > zStream.avail_out) {
            i5 = zStream.avail_out;
        }
        if (i5 != 0 && i == -5) {
            i = 0;
        }
        zStream.avail_out -= i5;
        zStream.total_out += (long) i5;
        if (this.checkfn != null) {
            long jAdler32 = Adler32.adler32(this.check, this.window, i3, i5);
            this.check = jAdler32;
            zStream.adler = jAdler32;
        }
        System.arraycopy(this.window, i3, zStream.next_out, i2, i5);
        int i6 = i2 + i5;
        int i7 = i3 + i5;
        int i8 = this.end;
        if (i7 == i8) {
            if (this.write == i8) {
                this.write = 0;
            }
            i7 = this.write;
            if (i7 > zStream.avail_out) {
                i7 = zStream.avail_out;
            }
            if (i7 != 0 && i == -5) {
                i = 0;
            }
            zStream.avail_out -= i7;
            zStream.total_out += (long) i7;
            if (this.checkfn != null) {
                long jAdler322 = Adler32.adler32(this.check, this.window, 0, i7);
                this.check = jAdler322;
                zStream.adler = jAdler322;
            }
            System.arraycopy(this.window, 0, zStream.next_out, i6, i7);
            i6 += i7;
        }
        zStream.next_out_index = i6;
        this.read = i7;
        return i;
    }
}
