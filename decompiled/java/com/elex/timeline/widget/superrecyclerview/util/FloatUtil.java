package com.elex.timeline.widget.superrecyclerview.util;

/* JADX INFO: loaded from: classes3.dex */
public class FloatUtil {
    private static final float EPSILON = 1.0E-8f;

    public static boolean compareFloats(float f, float f2) {
        return Math.abs(f - f2) <= EPSILON;
    }
}
