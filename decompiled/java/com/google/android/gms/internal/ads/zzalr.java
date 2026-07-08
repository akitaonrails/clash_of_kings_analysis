package com.google.android.gms.internal.ads;

import java.util.regex.Pattern;
import org.xmlpull.v1.XmlPullParserException;
import org.xmlpull.v1.XmlPullParserFactory;

/* JADX INFO: compiled from: com.google.android.gms:play-services-ads@@23.0.0 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzalr implements zzakr {
    private final XmlPullParserFactory zzi;
    private static final Pattern zzc = Pattern.compile("^([0-9][0-9]+):([0-9][0-9]):([0-9][0-9])(?:(\\.[0-9]+)|:([0-9][0-9])(?:\\.([0-9]+))?)?$");
    private static final Pattern zzd = Pattern.compile("^([0-9]+(?:\\.[0-9]+)?)(h|m|s|ms|f|t)$");
    private static final Pattern zze = Pattern.compile("^(([0-9]*.)?[0-9]+)(px|em|%)$");
    static final Pattern zza = Pattern.compile("^([-+]?\\d+\\.?\\d*?)%$");
    static final Pattern zzb = Pattern.compile("^(\\d+\\.?\\d*?)% (\\d+\\.?\\d*?)%$");
    private static final Pattern zzf = Pattern.compile("^(\\d+\\.?\\d*?)px (\\d+\\.?\\d*?)px$");
    private static final Pattern zzg = Pattern.compile("^(\\d+) (\\d+)$");
    private static final zzalp zzh = new zzalp(30.0f, 1, 1);

    /* JADX WARN: Removed duplicated region for block: B:50:0x00f5  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static long zzc(java.lang.String r13, com.google.android.gms.internal.ads.zzalp r14) throws com.google.android.gms.internal.ads.zzakn {
        /*
            Method dump skipped, instruction units count: 302
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzalr.zzc(java.lang.String, com.google.android.gms.internal.ads.zzalp):long");
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    /* JADX WARN: Removed duplicated region for block: B:20:0x0042  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static android.text.Layout.Alignment zzd(java.lang.String r5) {
        /*
            java.lang.String r5 = com.google.android.gms.internal.ads.zzfwk.zza(r5)
            int r0 = r5.hashCode()
            r1 = 4
            r2 = 3
            r3 = 2
            r4 = 1
            switch(r0) {
                case -1364013995: goto L38;
                case 100571: goto L2e;
                case 3317767: goto L24;
                case 108511772: goto L1a;
                case 109757538: goto L10;
                default: goto Lf;
            }
        Lf:
            goto L42
        L10:
            java.lang.String r0 = "start"
            boolean r5 = r5.equals(r0)
            if (r5 == 0) goto L42
            r5 = 1
            goto L43
        L1a:
            java.lang.String r0 = "right"
            boolean r5 = r5.equals(r0)
            if (r5 == 0) goto L42
            r5 = 2
            goto L43
        L24:
            java.lang.String r0 = "left"
            boolean r5 = r5.equals(r0)
            if (r5 == 0) goto L42
            r5 = 0
            goto L43
        L2e:
            java.lang.String r0 = "end"
            boolean r5 = r5.equals(r0)
            if (r5 == 0) goto L42
            r5 = 3
            goto L43
        L38:
            java.lang.String r0 = "center"
            boolean r5 = r5.equals(r0)
            if (r5 == 0) goto L42
            r5 = 4
            goto L43
        L42:
            r5 = -1
        L43:
            if (r5 == 0) goto L55
            if (r5 == r4) goto L55
            if (r5 == r3) goto L52
            if (r5 == r2) goto L52
            if (r5 == r1) goto L4f
            r5 = 0
            return r5
        L4f:
            android.text.Layout$Alignment r5 = android.text.Layout.Alignment.ALIGN_CENTER
            return r5
        L52:
            android.text.Layout$Alignment r5 = android.text.Layout.Alignment.ALIGN_OPPOSITE
            return r5
        L55:
            android.text.Layout$Alignment r5 = android.text.Layout.Alignment.ALIGN_NORMAL
            return r5
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzalr.zzd(java.lang.String):android.text.Layout$Alignment");
    }

    private static zzalu zze(zzalu zzaluVar) {
        return zzaluVar == null ? new zzalu() : zzaluVar;
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    /* JADX WARN: Removed duplicated region for block: B:52:0x00c5  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static com.google.android.gms.internal.ads.zzalu zzf(org.xmlpull.v1.XmlPullParser r16, com.google.android.gms.internal.ads.zzalu r17) {
        /*
            Method dump skipped, instruction units count: 1144
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzalr.zzf(org.xmlpull.v1.XmlPullParser, com.google.android.gms.internal.ads.zzalu):com.google.android.gms.internal.ads.zzalu");
    }

    private static String[] zzg(String str) {
        String strTrim = str.trim();
        if (strTrim.isEmpty()) {
            return new String[0];
        }
        int i = zzfy.zza;
        return strTrim.split("\\s+", -1);
    }

    @Override // com.google.android.gms.internal.ads.zzakr
    public final void zza(byte[] bArr, int i, int i2, zzakq zzakqVar, zzep zzepVar) {
        zzakl.zza(zzb(bArr, i, i2), zzakqVar, zzepVar);
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Can't wrap try/catch for region: R(11:278|(6:439|279|280|(7:424|282|283|SW:284|(2:306|(2:308|(4:310|(2:312|(1:(1:315)(3:427|316|(3:318|446|319)(0)))(2:322|(1:324)))(2:325|(1:327))|328|474)(4:331|431|332|475))(2:333|476))(2:334|473)|335|477)|472|340)|(3:342|(1:352)(4:344|(1:346)(1:347)|348|(2:350|352)(1:351))|410)(1:355)|356|(2:358|(1:360)(2:(3:362|363|(1:365)(1:366))(0)|410))(1:367)|435|368|369|433|370|(1:372)) */
    /* JADX WARN: Code restructure failed: missing block: B:374:0x0638, code lost:
    
        r0 = e;
     */
    /* JADX WARN: Code restructure failed: missing block: B:376:0x063a, code lost:
    
        r0 = e;
     */
    /* JADX WARN: Code restructure failed: missing block: B:377:0x063b, code lost:
    
        r2 = r25;
     */
    /* JADX WARN: Code restructure failed: missing block: B:380:0x0644, code lost:
    
        r1 = r0;
     */
    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    /* JADX WARN: Removed duplicated region for block: B:177:0x0386 A[Catch: IOException -> 0x06d0, XmlPullParserException -> 0x06da, TRY_LEAVE, TryCatch #17 {IOException -> 0x06d0, XmlPullParserException -> 0x06da, blocks: (B:3:0x0006, B:6:0x0060, B:8:0x006b, B:11:0x0075, B:14:0x007f, B:16:0x0087, B:18:0x008e, B:21:0x0098, B:25:0x00aa, B:27:0x00c9, B:29:0x00d7, B:31:0x00de, B:33:0x00ea, B:35:0x00f5, B:64:0x0182, B:84:0x01db, B:87:0x01e9, B:89:0x01ef, B:91:0x01f7, B:93:0x01ff, B:95:0x0207, B:97:0x020f, B:99:0x0217, B:101:0x021d, B:103:0x0225, B:105:0x022d, B:107:0x0233, B:109:0x0239, B:111:0x0241, B:113:0x0249, B:116:0x0252, B:410:0x06b7, B:117:0x0275, B:119:0x027b, B:121:0x0284, B:123:0x0293, B:125:0x029d, B:127:0x02b1, B:129:0x02b7, B:273:0x04f1, B:130:0x02bb, B:133:0x02c5, B:135:0x02cb, B:137:0x02d6, B:139:0x02dc, B:140:0x02e3, B:143:0x02ef, B:272:0x04ec, B:147:0x02fc, B:149:0x0304, B:153:0x031d, B:155:0x0323, B:157:0x0330, B:175:0x037e, B:177:0x0386, B:180:0x0395, B:182:0x039b, B:184:0x03a8, B:202:0x03f9, B:204:0x0401, B:225:0x0447, B:227:0x044f, B:254:0x0498, B:186:0x03b4, B:188:0x03b6, B:189:0x03b7, B:190:0x03c2, B:193:0x03ca, B:196:0x03d6, B:198:0x03dc, B:200:0x03e7, B:257:0x04a5, B:259:0x04a7, B:260:0x04a8, B:261:0x04b3, B:262:0x04be, B:159:0x033a, B:161:0x033c, B:162:0x033d, B:163:0x0347, B:166:0x0351, B:169:0x035c, B:171:0x0362, B:173:0x036d, B:265:0x04c6, B:267:0x04c8, B:268:0x04c9, B:269:0x04d4, B:270:0x04df, B:279:0x0507, B:282:0x0524, B:335:0x05c6, B:316:0x0580, B:319:0x0589, B:381:0x0645, B:322:0x0593, B:325:0x059d, B:332:0x05b2, B:333:0x05b7, B:334:0x05bf, B:342:0x05da, B:346:0x05e4, B:350:0x05ed, B:360:0x0601, B:368:0x0616, B:370:0x0624, B:372:0x0629, B:362:0x0608, B:67:0x018c, B:69:0x0198, B:72:0x01a3, B:74:0x01a9, B:76:0x01b4, B:78:0x01bf, B:80:0x01c1, B:81:0x01c2, B:39:0x010d, B:41:0x0119, B:44:0x0124, B:46:0x012a, B:48:0x0135, B:54:0x014b, B:56:0x0152, B:63:0x0178, B:58:0x016d, B:60:0x0173, B:386:0x0663, B:388:0x0670, B:391:0x0674, B:393:0x067e, B:395:0x0688, B:399:0x0694, B:397:0x068f, B:403:0x06a8, B:407:0x06b0, B:415:0x06cf), top: B:448:0x0006, inners: #1, #3, #4, #12, #15 }] */
    /* JADX WARN: Removed duplicated region for block: B:204:0x0401 A[Catch: IOException -> 0x06d0, XmlPullParserException -> 0x06da, TRY_LEAVE, TryCatch #17 {IOException -> 0x06d0, XmlPullParserException -> 0x06da, blocks: (B:3:0x0006, B:6:0x0060, B:8:0x006b, B:11:0x0075, B:14:0x007f, B:16:0x0087, B:18:0x008e, B:21:0x0098, B:25:0x00aa, B:27:0x00c9, B:29:0x00d7, B:31:0x00de, B:33:0x00ea, B:35:0x00f5, B:64:0x0182, B:84:0x01db, B:87:0x01e9, B:89:0x01ef, B:91:0x01f7, B:93:0x01ff, B:95:0x0207, B:97:0x020f, B:99:0x0217, B:101:0x021d, B:103:0x0225, B:105:0x022d, B:107:0x0233, B:109:0x0239, B:111:0x0241, B:113:0x0249, B:116:0x0252, B:410:0x06b7, B:117:0x0275, B:119:0x027b, B:121:0x0284, B:123:0x0293, B:125:0x029d, B:127:0x02b1, B:129:0x02b7, B:273:0x04f1, B:130:0x02bb, B:133:0x02c5, B:135:0x02cb, B:137:0x02d6, B:139:0x02dc, B:140:0x02e3, B:143:0x02ef, B:272:0x04ec, B:147:0x02fc, B:149:0x0304, B:153:0x031d, B:155:0x0323, B:157:0x0330, B:175:0x037e, B:177:0x0386, B:180:0x0395, B:182:0x039b, B:184:0x03a8, B:202:0x03f9, B:204:0x0401, B:225:0x0447, B:227:0x044f, B:254:0x0498, B:186:0x03b4, B:188:0x03b6, B:189:0x03b7, B:190:0x03c2, B:193:0x03ca, B:196:0x03d6, B:198:0x03dc, B:200:0x03e7, B:257:0x04a5, B:259:0x04a7, B:260:0x04a8, B:261:0x04b3, B:262:0x04be, B:159:0x033a, B:161:0x033c, B:162:0x033d, B:163:0x0347, B:166:0x0351, B:169:0x035c, B:171:0x0362, B:173:0x036d, B:265:0x04c6, B:267:0x04c8, B:268:0x04c9, B:269:0x04d4, B:270:0x04df, B:279:0x0507, B:282:0x0524, B:335:0x05c6, B:316:0x0580, B:319:0x0589, B:381:0x0645, B:322:0x0593, B:325:0x059d, B:332:0x05b2, B:333:0x05b7, B:334:0x05bf, B:342:0x05da, B:346:0x05e4, B:350:0x05ed, B:360:0x0601, B:368:0x0616, B:370:0x0624, B:372:0x0629, B:362:0x0608, B:67:0x018c, B:69:0x0198, B:72:0x01a3, B:74:0x01a9, B:76:0x01b4, B:78:0x01bf, B:80:0x01c1, B:81:0x01c2, B:39:0x010d, B:41:0x0119, B:44:0x0124, B:46:0x012a, B:48:0x0135, B:54:0x014b, B:56:0x0152, B:63:0x0178, B:58:0x016d, B:60:0x0173, B:386:0x0663, B:388:0x0670, B:391:0x0674, B:393:0x067e, B:395:0x0688, B:399:0x0694, B:397:0x068f, B:403:0x06a8, B:407:0x06b0, B:415:0x06cf), top: B:448:0x0006, inners: #1, #3, #4, #12, #15 }] */
    /* JADX WARN: Removed duplicated region for block: B:216:0x0428  */
    /* JADX WARN: Removed duplicated region for block: B:218:0x042b  */
    /* JADX WARN: Removed duplicated region for block: B:222:0x0436  */
    /* JADX WARN: Removed duplicated region for block: B:223:0x0440  */
    /* JADX WARN: Removed duplicated region for block: B:227:0x044f A[Catch: IOException -> 0x06d0, XmlPullParserException -> 0x06da, TRY_LEAVE, TryCatch #17 {IOException -> 0x06d0, XmlPullParserException -> 0x06da, blocks: (B:3:0x0006, B:6:0x0060, B:8:0x006b, B:11:0x0075, B:14:0x007f, B:16:0x0087, B:18:0x008e, B:21:0x0098, B:25:0x00aa, B:27:0x00c9, B:29:0x00d7, B:31:0x00de, B:33:0x00ea, B:35:0x00f5, B:64:0x0182, B:84:0x01db, B:87:0x01e9, B:89:0x01ef, B:91:0x01f7, B:93:0x01ff, B:95:0x0207, B:97:0x020f, B:99:0x0217, B:101:0x021d, B:103:0x0225, B:105:0x022d, B:107:0x0233, B:109:0x0239, B:111:0x0241, B:113:0x0249, B:116:0x0252, B:410:0x06b7, B:117:0x0275, B:119:0x027b, B:121:0x0284, B:123:0x0293, B:125:0x029d, B:127:0x02b1, B:129:0x02b7, B:273:0x04f1, B:130:0x02bb, B:133:0x02c5, B:135:0x02cb, B:137:0x02d6, B:139:0x02dc, B:140:0x02e3, B:143:0x02ef, B:272:0x04ec, B:147:0x02fc, B:149:0x0304, B:153:0x031d, B:155:0x0323, B:157:0x0330, B:175:0x037e, B:177:0x0386, B:180:0x0395, B:182:0x039b, B:184:0x03a8, B:202:0x03f9, B:204:0x0401, B:225:0x0447, B:227:0x044f, B:254:0x0498, B:186:0x03b4, B:188:0x03b6, B:189:0x03b7, B:190:0x03c2, B:193:0x03ca, B:196:0x03d6, B:198:0x03dc, B:200:0x03e7, B:257:0x04a5, B:259:0x04a7, B:260:0x04a8, B:261:0x04b3, B:262:0x04be, B:159:0x033a, B:161:0x033c, B:162:0x033d, B:163:0x0347, B:166:0x0351, B:169:0x035c, B:171:0x0362, B:173:0x036d, B:265:0x04c6, B:267:0x04c8, B:268:0x04c9, B:269:0x04d4, B:270:0x04df, B:279:0x0507, B:282:0x0524, B:335:0x05c6, B:316:0x0580, B:319:0x0589, B:381:0x0645, B:322:0x0593, B:325:0x059d, B:332:0x05b2, B:333:0x05b7, B:334:0x05bf, B:342:0x05da, B:346:0x05e4, B:350:0x05ed, B:360:0x0601, B:368:0x0616, B:370:0x0624, B:372:0x0629, B:362:0x0608, B:67:0x018c, B:69:0x0198, B:72:0x01a3, B:74:0x01a9, B:76:0x01b4, B:78:0x01bf, B:80:0x01c1, B:81:0x01c2, B:39:0x010d, B:41:0x0119, B:44:0x0124, B:46:0x012a, B:48:0x0135, B:54:0x014b, B:56:0x0152, B:63:0x0178, B:58:0x016d, B:60:0x0173, B:386:0x0663, B:388:0x0670, B:391:0x0674, B:393:0x067e, B:395:0x0688, B:399:0x0694, B:397:0x068f, B:403:0x06a8, B:407:0x06b0, B:415:0x06cf), top: B:448:0x0006, inners: #1, #3, #4, #12, #15 }] */
    /* JADX WARN: Removed duplicated region for block: B:244:0x0484  */
    /* JADX WARN: Removed duplicated region for block: B:246:0x0487  */
    /* JADX WARN: Removed duplicated region for block: B:252:0x0491  */
    /* JADX WARN: Removed duplicated region for block: B:253:0x0494  */
    /* JADX WARN: Removed duplicated region for block: B:262:0x04be A[Catch: IOException -> 0x06d0, XmlPullParserException -> 0x06da, TRY_LEAVE, TryCatch #17 {IOException -> 0x06d0, XmlPullParserException -> 0x06da, blocks: (B:3:0x0006, B:6:0x0060, B:8:0x006b, B:11:0x0075, B:14:0x007f, B:16:0x0087, B:18:0x008e, B:21:0x0098, B:25:0x00aa, B:27:0x00c9, B:29:0x00d7, B:31:0x00de, B:33:0x00ea, B:35:0x00f5, B:64:0x0182, B:84:0x01db, B:87:0x01e9, B:89:0x01ef, B:91:0x01f7, B:93:0x01ff, B:95:0x0207, B:97:0x020f, B:99:0x0217, B:101:0x021d, B:103:0x0225, B:105:0x022d, B:107:0x0233, B:109:0x0239, B:111:0x0241, B:113:0x0249, B:116:0x0252, B:410:0x06b7, B:117:0x0275, B:119:0x027b, B:121:0x0284, B:123:0x0293, B:125:0x029d, B:127:0x02b1, B:129:0x02b7, B:273:0x04f1, B:130:0x02bb, B:133:0x02c5, B:135:0x02cb, B:137:0x02d6, B:139:0x02dc, B:140:0x02e3, B:143:0x02ef, B:272:0x04ec, B:147:0x02fc, B:149:0x0304, B:153:0x031d, B:155:0x0323, B:157:0x0330, B:175:0x037e, B:177:0x0386, B:180:0x0395, B:182:0x039b, B:184:0x03a8, B:202:0x03f9, B:204:0x0401, B:225:0x0447, B:227:0x044f, B:254:0x0498, B:186:0x03b4, B:188:0x03b6, B:189:0x03b7, B:190:0x03c2, B:193:0x03ca, B:196:0x03d6, B:198:0x03dc, B:200:0x03e7, B:257:0x04a5, B:259:0x04a7, B:260:0x04a8, B:261:0x04b3, B:262:0x04be, B:159:0x033a, B:161:0x033c, B:162:0x033d, B:163:0x0347, B:166:0x0351, B:169:0x035c, B:171:0x0362, B:173:0x036d, B:265:0x04c6, B:267:0x04c8, B:268:0x04c9, B:269:0x04d4, B:270:0x04df, B:279:0x0507, B:282:0x0524, B:335:0x05c6, B:316:0x0580, B:319:0x0589, B:381:0x0645, B:322:0x0593, B:325:0x059d, B:332:0x05b2, B:333:0x05b7, B:334:0x05bf, B:342:0x05da, B:346:0x05e4, B:350:0x05ed, B:360:0x0601, B:368:0x0616, B:370:0x0624, B:372:0x0629, B:362:0x0608, B:67:0x018c, B:69:0x0198, B:72:0x01a3, B:74:0x01a9, B:76:0x01b4, B:78:0x01bf, B:80:0x01c1, B:81:0x01c2, B:39:0x010d, B:41:0x0119, B:44:0x0124, B:46:0x012a, B:48:0x0135, B:54:0x014b, B:56:0x0152, B:63:0x0178, B:58:0x016d, B:60:0x0173, B:386:0x0663, B:388:0x0670, B:391:0x0674, B:393:0x067e, B:395:0x0688, B:399:0x0694, B:397:0x068f, B:403:0x06a8, B:407:0x06b0, B:415:0x06cf), top: B:448:0x0006, inners: #1, #3, #4, #12, #15 }] */
    /* JADX WARN: Removed duplicated region for block: B:272:0x04ec A[Catch: IOException -> 0x06d0, XmlPullParserException -> 0x06da, TryCatch #17 {IOException -> 0x06d0, XmlPullParserException -> 0x06da, blocks: (B:3:0x0006, B:6:0x0060, B:8:0x006b, B:11:0x0075, B:14:0x007f, B:16:0x0087, B:18:0x008e, B:21:0x0098, B:25:0x00aa, B:27:0x00c9, B:29:0x00d7, B:31:0x00de, B:33:0x00ea, B:35:0x00f5, B:64:0x0182, B:84:0x01db, B:87:0x01e9, B:89:0x01ef, B:91:0x01f7, B:93:0x01ff, B:95:0x0207, B:97:0x020f, B:99:0x0217, B:101:0x021d, B:103:0x0225, B:105:0x022d, B:107:0x0233, B:109:0x0239, B:111:0x0241, B:113:0x0249, B:116:0x0252, B:410:0x06b7, B:117:0x0275, B:119:0x027b, B:121:0x0284, B:123:0x0293, B:125:0x029d, B:127:0x02b1, B:129:0x02b7, B:273:0x04f1, B:130:0x02bb, B:133:0x02c5, B:135:0x02cb, B:137:0x02d6, B:139:0x02dc, B:140:0x02e3, B:143:0x02ef, B:272:0x04ec, B:147:0x02fc, B:149:0x0304, B:153:0x031d, B:155:0x0323, B:157:0x0330, B:175:0x037e, B:177:0x0386, B:180:0x0395, B:182:0x039b, B:184:0x03a8, B:202:0x03f9, B:204:0x0401, B:225:0x0447, B:227:0x044f, B:254:0x0498, B:186:0x03b4, B:188:0x03b6, B:189:0x03b7, B:190:0x03c2, B:193:0x03ca, B:196:0x03d6, B:198:0x03dc, B:200:0x03e7, B:257:0x04a5, B:259:0x04a7, B:260:0x04a8, B:261:0x04b3, B:262:0x04be, B:159:0x033a, B:161:0x033c, B:162:0x033d, B:163:0x0347, B:166:0x0351, B:169:0x035c, B:171:0x0362, B:173:0x036d, B:265:0x04c6, B:267:0x04c8, B:268:0x04c9, B:269:0x04d4, B:270:0x04df, B:279:0x0507, B:282:0x0524, B:335:0x05c6, B:316:0x0580, B:319:0x0589, B:381:0x0645, B:322:0x0593, B:325:0x059d, B:332:0x05b2, B:333:0x05b7, B:334:0x05bf, B:342:0x05da, B:346:0x05e4, B:350:0x05ed, B:360:0x0601, B:368:0x0616, B:370:0x0624, B:372:0x0629, B:362:0x0608, B:67:0x018c, B:69:0x0198, B:72:0x01a3, B:74:0x01a9, B:76:0x01b4, B:78:0x01bf, B:80:0x01c1, B:81:0x01c2, B:39:0x010d, B:41:0x0119, B:44:0x0124, B:46:0x012a, B:48:0x0135, B:54:0x014b, B:56:0x0152, B:63:0x0178, B:58:0x016d, B:60:0x0173, B:386:0x0663, B:388:0x0670, B:391:0x0674, B:393:0x067e, B:395:0x0688, B:399:0x0694, B:397:0x068f, B:403:0x06a8, B:407:0x06b0, B:415:0x06cf), top: B:448:0x0006, inners: #1, #3, #4, #12, #15 }] */
    /* JADX WARN: Removed duplicated region for block: B:277:0x04fd A[LOOP:1: B:119:0x027b->B:277:0x04fd, LOOP_END] */
    /* JADX WARN: Removed duplicated region for block: B:304:0x056d  */
    /* JADX WARN: Removed duplicated region for block: B:315:0x057e  */
    /* JADX WARN: Removed duplicated region for block: B:366:0x0611  */
    /* JADX WARN: Removed duplicated region for block: B:468:0x04f9 A[SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:66:0x018a  */
    /* JADX WARN: Removed duplicated region for block: B:67:0x018c A[Catch: IOException -> 0x06d0, XmlPullParserException -> 0x06da, TryCatch #17 {IOException -> 0x06d0, XmlPullParserException -> 0x06da, blocks: (B:3:0x0006, B:6:0x0060, B:8:0x006b, B:11:0x0075, B:14:0x007f, B:16:0x0087, B:18:0x008e, B:21:0x0098, B:25:0x00aa, B:27:0x00c9, B:29:0x00d7, B:31:0x00de, B:33:0x00ea, B:35:0x00f5, B:64:0x0182, B:84:0x01db, B:87:0x01e9, B:89:0x01ef, B:91:0x01f7, B:93:0x01ff, B:95:0x0207, B:97:0x020f, B:99:0x0217, B:101:0x021d, B:103:0x0225, B:105:0x022d, B:107:0x0233, B:109:0x0239, B:111:0x0241, B:113:0x0249, B:116:0x0252, B:410:0x06b7, B:117:0x0275, B:119:0x027b, B:121:0x0284, B:123:0x0293, B:125:0x029d, B:127:0x02b1, B:129:0x02b7, B:273:0x04f1, B:130:0x02bb, B:133:0x02c5, B:135:0x02cb, B:137:0x02d6, B:139:0x02dc, B:140:0x02e3, B:143:0x02ef, B:272:0x04ec, B:147:0x02fc, B:149:0x0304, B:153:0x031d, B:155:0x0323, B:157:0x0330, B:175:0x037e, B:177:0x0386, B:180:0x0395, B:182:0x039b, B:184:0x03a8, B:202:0x03f9, B:204:0x0401, B:225:0x0447, B:227:0x044f, B:254:0x0498, B:186:0x03b4, B:188:0x03b6, B:189:0x03b7, B:190:0x03c2, B:193:0x03ca, B:196:0x03d6, B:198:0x03dc, B:200:0x03e7, B:257:0x04a5, B:259:0x04a7, B:260:0x04a8, B:261:0x04b3, B:262:0x04be, B:159:0x033a, B:161:0x033c, B:162:0x033d, B:163:0x0347, B:166:0x0351, B:169:0x035c, B:171:0x0362, B:173:0x036d, B:265:0x04c6, B:267:0x04c8, B:268:0x04c9, B:269:0x04d4, B:270:0x04df, B:279:0x0507, B:282:0x0524, B:335:0x05c6, B:316:0x0580, B:319:0x0589, B:381:0x0645, B:322:0x0593, B:325:0x059d, B:332:0x05b2, B:333:0x05b7, B:334:0x05bf, B:342:0x05da, B:346:0x05e4, B:350:0x05ed, B:360:0x0601, B:368:0x0616, B:370:0x0624, B:372:0x0629, B:362:0x0608, B:67:0x018c, B:69:0x0198, B:72:0x01a3, B:74:0x01a9, B:76:0x01b4, B:78:0x01bf, B:80:0x01c1, B:81:0x01c2, B:39:0x010d, B:41:0x0119, B:44:0x0124, B:46:0x012a, B:48:0x0135, B:54:0x014b, B:56:0x0152, B:63:0x0178, B:58:0x016d, B:60:0x0173, B:386:0x0663, B:388:0x0670, B:391:0x0674, B:393:0x067e, B:395:0x0688, B:399:0x0694, B:397:0x068f, B:403:0x06a8, B:407:0x06b0, B:415:0x06cf), top: B:448:0x0006, inners: #1, #3, #4, #12, #15 }] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final com.google.android.gms.internal.ads.zzakm zzb(byte[] r42, int r43, int r44) {
        /*
            Method dump skipped, instruction units count: 1790
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.internal.ads.zzalr.zzb(byte[], int, int):com.google.android.gms.internal.ads.zzakm");
    }

    public zzalr() {
        try {
            XmlPullParserFactory xmlPullParserFactoryNewInstance = XmlPullParserFactory.newInstance();
            this.zzi = xmlPullParserFactoryNewInstance;
            xmlPullParserFactoryNewInstance.setNamespaceAware(true);
        } catch (XmlPullParserException e) {
            throw new RuntimeException("Couldn't create XmlPullParserFactory instance", e);
        }
    }
}
