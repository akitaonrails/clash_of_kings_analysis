package androidx.tracing;

import android.adservices.topics.GetTopicsRequest;
import android.adservices.topics.GetTopicsResponse;
import android.adservices.topics.Topic;
import android.adservices.topics.TopicsManager;
import android.app.ApplicationExitInfo;
import android.app.job.JobInfo;
import android.net.Uri;
import android.security.keystore.KeyGenParameterSpec;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.OffsetDateTime;
import java.time.OffsetTime;
import java.time.Period;
import java.time.ZoneId;
import java.time.ZonedDateTime;

/* JADX INFO: compiled from: D8$$SyntheticClass */
/* JADX INFO: loaded from: classes.dex */
public final /* synthetic */ class Trace$$ExternalSyntheticApiModelOutline0 {
    public static /* synthetic */ GetTopicsRequest.Builder m() {
        return new GetTopicsRequest.Builder();
    }

    public static /* bridge */ /* synthetic */ GetTopicsResponse m(Object obj) {
        return (GetTopicsResponse) obj;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ Topic m227m(Object obj) {
        return (Topic) obj;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ TopicsManager m228m(Object obj) {
        return (TopicsManager) obj;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ ApplicationExitInfo m229m(Object obj) {
        return (ApplicationExitInfo) obj;
    }

    public static /* synthetic */ JobInfo.TriggerContentUri m(Uri uri, int i) {
        return new JobInfo.TriggerContentUri(uri, i);
    }

    public static /* synthetic */ KeyGenParameterSpec.Builder m(String str, int i) {
        return new KeyGenParameterSpec.Builder(str, i);
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ Class m232m() {
        return TopicsManager.class;
    }

    /* JADX INFO: renamed from: m, reason: collision with other method in class */
    public static /* synthetic */ void m243m() {
    }

    /* JADX INFO: renamed from: m$1, reason: collision with other method in class */
    public static /* bridge */ /* synthetic */ Class m249m$1() {
        return LocalDateTime.class;
    }

    /* JADX INFO: renamed from: m$1, reason: collision with other method in class */
    public static /* synthetic */ void m250m$1() {
    }

    public static /* bridge */ /* synthetic */ Class m$10() {
        return OffsetDateTime.class;
    }

    public static /* bridge */ /* synthetic */ Class m$2() {
        return OffsetTime.class;
    }

    public static /* bridge */ /* synthetic */ Class m$3() {
        return ZoneId.class;
    }

    public static /* bridge */ /* synthetic */ Class m$4() {
        return Period.class;
    }

    public static /* bridge */ /* synthetic */ Class m$5() {
        return Duration.class;
    }

    public static /* bridge */ /* synthetic */ Class m$6() {
        return Instant.class;
    }

    public static /* bridge */ /* synthetic */ Class m$7() {
        return LocalDate.class;
    }

    public static /* bridge */ /* synthetic */ Class m$8() {
        return LocalTime.class;
    }

    public static /* bridge */ /* synthetic */ Class m$9() {
        return ZonedDateTime.class;
    }
}
