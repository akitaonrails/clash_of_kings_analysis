package org.jboss.netty.util;

/* JADX INFO: loaded from: classes7.dex */
public class ExternalResourceUtil {
    public static void release(ExternalResourceReleasable... externalResourceReleasableArr) {
        int length = externalResourceReleasableArr.length;
        ExternalResourceReleasable[] externalResourceReleasableArr2 = new ExternalResourceReleasable[length];
        for (int i = 0; i < externalResourceReleasableArr.length; i++) {
            ExternalResourceReleasable externalResourceReleasable = externalResourceReleasableArr[i];
            if (externalResourceReleasable == null) {
                throw new NullPointerException("releasables[" + i + "]");
            }
            externalResourceReleasableArr2[i] = externalResourceReleasable;
        }
        for (int i2 = 0; i2 < length; i2++) {
            externalResourceReleasableArr2[i2].releaseExternalResources();
        }
    }

    private ExternalResourceUtil() {
    }
}
