package androidx.appcompat.widget;

import android.app.NotificationChannel;
import android.content.Context;
import android.media.session.MediaSession;
import android.os.Bundle;
import android.view.inspector.InspectionCompanion;
import android.view.textclassifier.TextClassificationManager;

/* JADX INFO: compiled from: D8$$SyntheticClass */
/* JADX INFO: loaded from: classes.dex */
public final /* synthetic */ class SearchView$$ExternalSyntheticApiModelOutline0 {
    public static /* synthetic */ NotificationChannel m(String str, CharSequence charSequence, int i) {
        return new NotificationChannel(str, charSequence, i);
    }

    public static /* synthetic */ MediaSession m(Context context, String str, Bundle bundle) {
        return new MediaSession(context, str, bundle);
    }

    public static /* synthetic */ InspectionCompanion.UninitializedPropertyMapException m() {
        return new InspectionCompanion.UninitializedPropertyMapException();
    }

    public static /* bridge */ /* synthetic */ TextClassificationManager m(Object obj) {
        return (TextClassificationManager) obj;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ android.widget.ThemedSpinnerAdapter m5m(Object obj) {
        return (android.widget.ThemedSpinnerAdapter) obj;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ Class m6m() {
        return TextClassificationManager.class;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ boolean m8m(Object obj) {
        return obj instanceof android.widget.ThemedSpinnerAdapter;
    }
}
