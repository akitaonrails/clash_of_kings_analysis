package retrofit2;

import java.lang.invoke.MethodHandles;
import java.time.Duration;
import java.util.StringJoiner;
import java.util.concurrent.locks.StampedLock;
import java.util.function.Supplier;

/* JADX INFO: compiled from: D8$$SyntheticClass */
/* JADX INFO: loaded from: classes7.dex */
public final /* synthetic */ class Platform$Java8$$ExternalSyntheticApiModelOutline0 {
    public static /* bridge */ /* synthetic */ Class m() {
        return MethodHandles.Lookup.class;
    }

    public static /* bridge */ /* synthetic */ MethodHandles.Lookup m(Object obj) {
        return (MethodHandles.Lookup) obj;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ Duration m2559m(Object obj) {
        return (Duration) obj;
    }

    public static /* synthetic */ StringJoiner m(CharSequence charSequence) {
        return new StringJoiner(charSequence);
    }

    public static /* synthetic */ StringJoiner m(CharSequence charSequence, CharSequence charSequence2, CharSequence charSequence3) {
        return new StringJoiner(charSequence, charSequence2, charSequence3);
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* synthetic */ StampedLock m2562m() {
        return new StampedLock();
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ Supplier m2563m(Object obj) {
        return (Supplier) obj;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* synthetic */ void m2565m() {
    }
}
