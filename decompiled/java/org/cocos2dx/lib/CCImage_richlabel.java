package org.cocos2dx.lib;

import android.graphics.Bitmap;
import android.graphics.Paint;
import android.graphics.Point;
import android.graphics.PointF;
import android.graphics.Typeface;
import android.text.StaticLayout;
import android.text.TextPaint;
import android.text.style.TypefaceSpan;
import com.google.android.gms.location.places.Place;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.List;

/* JADX INFO: loaded from: classes7.dex */
public class CCImage_richlabel {
    private static final int HORIZONTALALIGN_CENTER = 3;
    private static final int HORIZONTALALIGN_LEFT = 1;
    private static final int HORIZONTALALIGN_RIGHT = 2;
    private static final char TAG_END = ']';
    private static final char TAG_START = '[';
    private static final int VERTICALALIGN_BOTTOM = 2;
    private static final int VERTICALALIGN_CENTER = 3;
    private static final int VERTICALALIGN_TOP = 1;

    private enum SpanType {
        UNKNOWN,
        COLOR,
        FONT,
        SIZE,
        BOLD,
        ITALIC,
        UNDERLINE,
        IMAGE,
        LINK
    }

    private enum TagParseState {
        READY,
        START_TAG,
        CLOSE_TAG,
        EQUAL,
        SUCCESS,
        FAIL
    }

    private static native String nativeFullPathForFilename(String str);

    private static native void nativeInitBitmapDC(int i, int i2, byte[] bArr);

    private static native void nativeResetBitmapDC();

    private static native void nativeSaveLinkMeta(int i, int i2, float f, float f2, float f3, float f4, int i3);

    private static native void nativeSaveShadowStrokePadding(float f, float f2);

    static final class LinkMeta {
        float height;
        int normalBgColor;
        int selectedBgColor;
        int tag;
        float width;
        float x;
        float y;

        LinkMeta() {
        }
    }

    static final class Span {
        public boolean close;
        public int color;
        public String fontName;
        public float fontSize;
        public float height;
        public String imageName;
        int normalBgColor;
        public float offsetY;
        public int pos;
        public float scaleX;
        public float scaleY;
        int selectedBgColor;
        public SpanType type;
        public float width;

        Span() {
        }
    }

    static final class TagParseResult {
        boolean close;
        int dataEnd;
        int dataStart;
        int endTagPos;
        SpanType type;

        TagParseResult() {
        }
    }

    static class CustomTypefaceSpan extends TypefaceSpan {
        private final Typeface newType;

        public CustomTypefaceSpan(String str, Typeface typeface) {
            super(str);
            this.newType = typeface;
        }

        @Override // android.text.style.TypefaceSpan, android.text.style.CharacterStyle
        public void updateDrawState(TextPaint textPaint) {
            applyCustomTypeFace(textPaint, this.newType);
        }

        @Override // android.text.style.TypefaceSpan, android.text.style.MetricAffectingSpan
        public void updateMeasureState(TextPaint textPaint) {
            applyCustomTypeFace(textPaint, this.newType);
        }

        private void applyCustomTypeFace(Paint paint, Typeface typeface) {
            Typeface typeface2 = paint.getTypeface();
            int style = (typeface2 == null ? 0 : typeface2.getStyle()) & (~typeface.getStyle());
            if ((style & 1) != 0) {
                paint.setFakeBoldText(true);
            }
            if ((style & 2) != 0) {
                paint.setTextSkewX(-0.25f);
            }
            paint.setTypeface(typeface);
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:158:0x042e A[PHI: r3
      0x042e: PHI (r3v8 int) = (r3v7 int), (r3v20 int) binds: [B:151:0x0419, B:156:0x0426] A[DONT_GENERATE, DONT_INLINE]] */
    /* JADX WARN: Removed duplicated region for block: B:189:0x0180 A[EXC_TOP_SPLITTER, SYNTHETIC] */
    /* JADX WARN: Removed duplicated region for block: B:75:0x01da  */
    /* JADX WARN: Removed duplicated region for block: B:77:0x01de  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public static void createRichLabelBitmap(java.lang.String r26, java.lang.String r27, int r28, float r29, float r30, float r31, int r32, int r33, int r34, boolean r35, float r36, float r37, int r38, float r39, boolean r40, float r41, float r42, float r43, float r44, float r45, boolean r46) {
        /*
            Method dump skipped, instruction units count: 1290
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.cocos2dx.lib.CCImage_richlabel.createRichLabelBitmap(java.lang.String, java.lang.String, int, float, float, float, int, int, int, boolean, float, float, int, float, boolean, float, float, float, float, float, boolean):void");
    }

    private static void extractLinkMeta(StaticLayout staticLayout, List<Span> list, float f) {
        int i;
        Point[] pointArr;
        float primaryHorizontal;
        float primaryHorizontal2;
        StaticLayout staticLayout2 = staticLayout;
        int lineCount = staticLayout.getLineCount();
        float height = staticLayout.getHeight();
        PointF[] pointFArr = new PointF[lineCount];
        for (int i2 = 0; i2 < lineCount; i2++) {
            PointF pointF = new PointF();
            pointFArr[i2] = pointF;
            pointF.x = staticLayout2.getLineLeft(i2) / f;
            pointFArr[i2].y = (height - staticLayout2.getLineBaseline(i2)) / f;
        }
        Point[] pointArr2 = new Point[lineCount];
        for (int i3 = 0; i3 < lineCount; i3++) {
            Point point = new Point();
            pointArr2[i3] = point;
            point.x = staticLayout2.getLineStart(i3);
            pointArr2[i3].y = staticLayout2.getLineEnd(i3);
        }
        LinkMeta linkMeta = new LinkMeta();
        int i4 = 0;
        int i5 = 0;
        int i6 = 0;
        int i7 = 0;
        for (Span span : list) {
            if (span.type != SpanType.LINK) {
                i = lineCount;
                pointArr = pointArr2;
            } else if (!span.close) {
                i4 = span.pos;
                linkMeta.normalBgColor = span.normalBgColor;
                linkMeta.selectedBgColor = span.selectedBgColor;
                i = lineCount;
                pointArr = pointArr2;
            } else {
                int i8 = span.pos;
                int i9 = 0;
                while (true) {
                    if (i9 >= lineCount) {
                        break;
                    }
                    if (i4 >= pointArr2[i9].x && i4 < pointArr2[i9].y) {
                        i5 = i9;
                    }
                    if (i8 >= pointArr2[i9].x && i8 < pointArr2[i9].y) {
                        i7 = i9;
                        break;
                    }
                    i9++;
                }
                int i10 = i5;
                while (i10 <= i7) {
                    float f2 = (-staticLayout2.getLineAscent(i10)) / f;
                    float lineDescent = staticLayout2.getLineDescent(i10) / f;
                    int i11 = i10 < i7 ? pointArr2[i10].y : i8;
                    if (i10 > i5) {
                        primaryHorizontal = staticLayout2.getLineLeft(i10);
                    } else {
                        primaryHorizontal = staticLayout2.getPrimaryHorizontal(i4);
                    }
                    float f3 = primaryHorizontal / f;
                    if (i10 < i7) {
                        primaryHorizontal2 = staticLayout2.getLineRight(i10);
                    } else {
                        primaryHorizontal2 = staticLayout2.getPrimaryHorizontal(i11);
                    }
                    linkMeta.x = f3;
                    linkMeta.y = pointFArr[i10].y - lineDescent;
                    linkMeta.width = (primaryHorizontal2 / f) - linkMeta.x;
                    linkMeta.height = lineDescent + f2;
                    linkMeta.tag = i6;
                    nativeSaveLinkMeta(linkMeta.normalBgColor, linkMeta.selectedBgColor, linkMeta.x, linkMeta.y, linkMeta.width, linkMeta.height, linkMeta.tag);
                    i10++;
                    staticLayout2 = staticLayout;
                    i4 = i11;
                    lineCount = lineCount;
                    pointArr2 = pointArr2;
                }
                i = lineCount;
                pointArr = pointArr2;
                i6++;
                i5 = i10;
            }
            staticLayout2 = staticLayout;
            lineCount = i;
            pointArr2 = pointArr;
        }
    }

    /* JADX WARN: Removed duplicated region for block: B:19:0x0052  */
    /* JADX WARN: Removed duplicated region for block: B:44:0x00be  */
    /* JADX WARN: Removed duplicated region for block: B:51:0x00c2 A[ADDED_TO_REGION, EDGE_INSN: B:51:0x00c2->B:46:0x00c2 BREAK  A[LOOP:0: B:3:0x0018->B:53:?], REMOVE, SYNTHETIC] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static org.cocos2dx.lib.CCImage_richlabel.TagParseResult checkTag(java.lang.String r9, int r10) {
        /*
            Method dump skipped, instruction units count: 203
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: org.cocos2dx.lib.CCImage_richlabel.checkTag(java.lang.String, int):org.cocos2dx.lib.CCImage_richlabel$TagParseResult");
    }

    /* JADX INFO: renamed from: org.cocos2dx.lib.CCImage_richlabel$1, reason: invalid class name */
    static /* synthetic */ class AnonymousClass1 {
        static final /* synthetic */ int[] $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType;
        static final /* synthetic */ int[] $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$TagParseState;

        static {
            int[] iArr = new int[TagParseState.values().length];
            $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$TagParseState = iArr;
            try {
                iArr[TagParseState.READY.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$TagParseState[TagParseState.START_TAG.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$TagParseState[TagParseState.CLOSE_TAG.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$TagParseState[TagParseState.EQUAL.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            int[] iArr2 = new int[SpanType.values().length];
            $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType = iArr2;
            try {
                iArr2[SpanType.COLOR.ordinal()] = 1;
            } catch (NoSuchFieldError unused5) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[SpanType.FONT.ordinal()] = 2;
            } catch (NoSuchFieldError unused6) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[SpanType.BOLD.ordinal()] = 3;
            } catch (NoSuchFieldError unused7) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[SpanType.ITALIC.ordinal()] = 4;
            } catch (NoSuchFieldError unused8) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[SpanType.SIZE.ordinal()] = 5;
            } catch (NoSuchFieldError unused9) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[SpanType.UNDERLINE.ordinal()] = 6;
            } catch (NoSuchFieldError unused10) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[SpanType.IMAGE.ordinal()] = 7;
            } catch (NoSuchFieldError unused11) {
            }
            try {
                $SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[SpanType.LINK.ordinal()] = 8;
            } catch (NoSuchFieldError unused12) {
            }
        }
    }

    private static SpanType checkTagName(String str, int i, int i2) {
        int i3 = i2 - i;
        if (i3 == 1) {
            if (str.charAt(i) == 'b') {
                return SpanType.BOLD;
            }
            if (str.charAt(i) == 'i') {
                return SpanType.ITALIC;
            }
            if (str.charAt(i) == 'u') {
                return SpanType.UNDERLINE;
            }
        } else {
            if (i3 != 4) {
                if (i3 == 5) {
                }
            } else {
                if (str.charAt(i) == 'f' && str.charAt(i + 1) == 'o' && str.charAt(i + 2) == 'n' && str.charAt(i + 3) == 't') {
                    return SpanType.FONT;
                }
                if (str.charAt(i) == 's' && str.charAt(i + 1) == 'i' && str.charAt(i + 2) == 'z' && str.charAt(i + 3) == 'e') {
                    return SpanType.SIZE;
                }
                if (str.charAt(i) == 'l' && str.charAt(i + 1) == 'i' && str.charAt(i + 2) == 'n' && str.charAt(i + 3) == 'k') {
                    return SpanType.LINK;
                }
            }
            if (str.charAt(i) == 'c' && str.charAt(i + 1) == 'o' && str.charAt(i + 2) == 'l' && str.charAt(i + 3) == 'o' && str.charAt(i + 4) == 'r') {
                return SpanType.COLOR;
            }
            if (str.charAt(i) == 'i' && str.charAt(i + 1) == 'm' && str.charAt(i + 2) == 'a' && str.charAt(i + 3) == 'g' && str.charAt(i + 4) == 'e') {
                return SpanType.IMAGE;
            }
        }
        return SpanType.UNKNOWN;
    }

    private static String buildSpan(String str, List<Span> list) {
        List<Span> list2;
        int length = str.length();
        StringBuilder sb = new StringBuilder();
        int i = 0;
        boolean z = false;
        while (i < length) {
            char cCharAt = str.charAt(i);
            switch (cCharAt) {
                case Place.TYPE_TAXI_STAND /* 91 */:
                    Span span = new Span();
                    TagParseResult tagParseResultCheckTag = checkTag(str, i);
                    if (tagParseResultCheckTag.type != SpanType.UNKNOWN && (!z || (tagParseResultCheckTag.close && tagParseResultCheckTag.type == SpanType.IMAGE))) {
                        span.type = tagParseResultCheckTag.type;
                        span.close = tagParseResultCheckTag.close;
                        span.pos = sb.length();
                        if (!tagParseResultCheckTag.close) {
                            int i2 = AnonymousClass1.$SwitchMap$org$cocos2dx$lib$CCImage_richlabel$SpanType[span.type.ordinal()];
                            if (i2 == 1) {
                                span.color = parseColor(str, tagParseResultCheckTag.dataStart, tagParseResultCheckTag.dataEnd - tagParseResultCheckTag.dataStart);
                            } else if (i2 == 2) {
                                span.fontName = str.substring(tagParseResultCheckTag.dataStart, tagParseResultCheckTag.dataEnd);
                            } else if (i2 == 5) {
                                try {
                                    span.fontSize = Integer.parseInt(str.substring(tagParseResultCheckTag.dataStart, tagParseResultCheckTag.dataEnd));
                                } catch (NumberFormatException unused) {
                                    span.fontSize = 16.0f;
                                }
                                break;
                            } else if (i2 == 7) {
                                String[] strArrSplit = str.substring(tagParseResultCheckTag.dataStart, tagParseResultCheckTag.dataEnd).split(" ");
                                span.imageName = strArrSplit[0];
                                span.scaleY = 1.0f;
                                span.scaleX = 1.0f;
                                span.height = 0.0f;
                                span.width = 0.0f;
                                span.offsetY = 0.0f;
                                if (strArrSplit.length > 1) {
                                    for (int i3 = 1; i3 < strArrSplit.length; i3++) {
                                        String[] strArrSplit2 = strArrSplit[i3].split("=");
                                        if (strArrSplit2.length == 2) {
                                            try {
                                                if ("scale".equals(strArrSplit2[0])) {
                                                    float f = Float.parseFloat(strArrSplit2[1]);
                                                    span.scaleY = f;
                                                    span.scaleX = f;
                                                } else if ("scalex".equals(strArrSplit2[0])) {
                                                    span.scaleX = Float.parseFloat(strArrSplit2[1]);
                                                } else if ("scaley".equals(strArrSplit2[0])) {
                                                    span.scaleY = Float.parseFloat(strArrSplit2[1]);
                                                } else if ("w".equals(strArrSplit2[0])) {
                                                    span.width = Float.parseFloat(strArrSplit2[1]);
                                                } else if ("h".equals(strArrSplit2[0])) {
                                                    span.height = Float.parseFloat(strArrSplit2[1]);
                                                } else if ("offsety".equals(strArrSplit2[0])) {
                                                    span.offsetY = Float.parseFloat(strArrSplit2[1]);
                                                }
                                            } catch (NumberFormatException unused2) {
                                            }
                                        }
                                    }
                                }
                                list2 = list;
                                z = true;
                                list2.add(span);
                                i = tagParseResultCheckTag.endTagPos;
                            } else if (i2 == 8) {
                                for (String str2 : str.substring(tagParseResultCheckTag.dataStart, tagParseResultCheckTag.dataEnd).split(" ")) {
                                    String[] strArrSplit3 = str2.split("=");
                                    if (strArrSplit3.length == 2) {
                                        if ("bg".equals(strArrSplit3[0])) {
                                            String str3 = strArrSplit3[1];
                                            span.normalBgColor = parseColor(str3, 0, str3.length());
                                        } else if ("bg_click".equals(strArrSplit3[0])) {
                                            String str4 = strArrSplit3[1];
                                            span.selectedBgColor = parseColor(str4, 0, str4.length());
                                        }
                                    }
                                }
                            }
                            list2 = list;
                            list2.add(span);
                            i = tagParseResultCheckTag.endTagPos;
                        } else {
                            if (z) {
                                sb.append((char) 65532);
                                span.pos++;
                                list2 = list;
                                z = false;
                            } else {
                                list2 = list;
                            }
                            list2.add(span);
                            i = tagParseResultCheckTag.endTagPos;
                        }
                    }
                    i++;
                    break;
                case Place.TYPE_TRAIN_STATION /* 92 */:
                    if (i < length - 1) {
                        int i4 = i + 1;
                        char cCharAt2 = str.charAt(i4);
                        if (cCharAt2 == '[' || cCharAt2 == ']') {
                            sb.append(cCharAt2);
                            i = i4;
                        }
                    } else {
                        sb.append(cCharAt);
                    }
                    break;
                case Place.TYPE_TRAVEL_AGENCY /* 93 */:
                    break;
                default:
                    if (z) {
                        continue;
                    } else {
                        sb.append(cCharAt);
                    }
                    i++;
                    break;
            }
            i++;
        }
        return sb.toString();
    }

    private static int parseColor(String str, int i, int i2) {
        int i3;
        int i4 = i2 + i;
        int i5 = 0;
        while (i < i4) {
            i5 <<= 4;
            char cCharAt = str.charAt(i);
            if (cCharAt >= '0' && cCharAt <= '9') {
                i3 = cCharAt - '0';
            } else if (cCharAt >= 'a' && cCharAt <= 'f') {
                i3 = cCharAt - 'W';
            } else if (cCharAt < 'A' || cCharAt > 'F') {
                i++;
            } else {
                i3 = cCharAt - '7';
            }
            i5 |= i3;
            i++;
        }
        return i5;
    }

    private static byte[] getPixels(Bitmap bitmap) {
        if (bitmap == null) {
            return null;
        }
        byte[] bArr = new byte[bitmap.getWidth() * bitmap.getHeight() * 4];
        ByteBuffer byteBufferWrap = ByteBuffer.wrap(bArr);
        byteBufferWrap.order(ByteOrder.nativeOrder());
        bitmap.copyPixelsToBuffer(byteBufferWrap);
        return bArr;
    }

    private static void initNativeObject(Bitmap bitmap) {
        byte[] pixels = getPixels(bitmap);
        if (pixels == null) {
            return;
        }
        nativeInitBitmapDC(bitmap.getWidth(), bitmap.getHeight(), pixels);
    }
}
