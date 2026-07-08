package com.google.android.gms.awareness.state;

import com.google.android.gms.common.internal.safeparcel.AbstractSafeParcelable;
import com.google.android.gms.internal.contextmanager.zzo;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes3.dex */
public interface BeaconState {

    /* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
    public interface BeaconInfo {
        byte[] getContent();

        String getNamespace();

        String getType();
    }

    /* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
    public static abstract class TypeFilter extends AbstractSafeParcelable {
        protected TypeFilter() {
        }

        public static TypeFilter with(String str, String str2) {
            return new zzo(str, str2);
        }

        public static TypeFilter with(String str, String str2, byte[] bArr) {
            return new zzo(str, str2, bArr);
        }
    }

    List<BeaconInfo> getBeaconInfo();
}
