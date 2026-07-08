package com.google.android.gms.cast.internal;

import android.os.SystemClock;
import androidx.mediarouter.media.MediaRouteProviderProtocol;
import com.google.android.gms.cast.AdBreakStatus;
import com.google.android.gms.cast.MediaError;
import com.google.android.gms.cast.MediaInfo;
import com.google.android.gms.cast.MediaLiveSeekableRange;
import com.google.android.gms.cast.MediaLoadRequestData;
import com.google.android.gms.cast.MediaQueueItem;
import com.google.android.gms.cast.MediaSeekOptions;
import com.google.android.gms.cast.MediaStatus;
import com.google.android.gms.cast.TextTrackStyle;
import com.google.android.gms.cast.internal.media.MediaCommon;
import com.google.android.gms.common.internal.Preconditions;
import com.google.android.gms.tasks.Task;
import com.google.android.gms.tasks.TaskCompletionSource;
import com.google.android.gms.tasks.Tasks;
import com.google.firebase.analytics.FirebaseAnalytics;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: compiled from: com.google.android.gms:play-services-cast@@21.2.0 */
/* JADX INFO: loaded from: classes3.dex */
public final class zzas extends zzd {
    public static final String zzb = CastUtils.zzc("com.google.cast.media");
    private int zzA;
    private TaskCompletionSource zzB;
    final zzaw zzc;
    final zzaw zzd;
    final zzaw zze;
    final zzaw zzf;
    final zzaw zzg;
    final zzaw zzh;
    final zzaw zzi;
    final zzaw zzj;
    final zzaw zzk;
    final zzaw zzl;
    final zzaw zzm;
    final zzaw zzn;
    final zzaw zzo;
    final zzaw zzp;
    final zzaw zzq;
    final zzaw zzr;
    final zzaw zzs;
    final zzaw zzt;
    final zzaw zzu;
    final zzaw zzv;
    private long zzw;
    private MediaStatus zzx;
    private Long zzy;
    private zzap zzz;

    public zzas(String str) {
        super(zzb, "MediaControlChannel", null);
        this.zzA = -1;
        zzaw zzawVar = new zzaw(86400000L);
        this.zzc = zzawVar;
        zzaw zzawVar2 = new zzaw(86400000L);
        this.zzd = zzawVar2;
        zzaw zzawVar3 = new zzaw(86400000L);
        this.zze = zzawVar3;
        zzaw zzawVar4 = new zzaw(86400000L);
        this.zzf = zzawVar4;
        zzaw zzawVar5 = new zzaw(10000L);
        this.zzg = zzawVar5;
        zzaw zzawVar6 = new zzaw(86400000L);
        this.zzh = zzawVar6;
        zzaw zzawVar7 = new zzaw(86400000L);
        this.zzi = zzawVar7;
        zzaw zzawVar8 = new zzaw(86400000L);
        this.zzj = zzawVar8;
        zzaw zzawVar9 = new zzaw(86400000L);
        this.zzk = zzawVar9;
        zzaw zzawVar10 = new zzaw(86400000L);
        this.zzl = zzawVar10;
        zzaw zzawVar11 = new zzaw(86400000L);
        this.zzm = zzawVar11;
        zzaw zzawVar12 = new zzaw(86400000L);
        this.zzn = zzawVar12;
        zzaw zzawVar13 = new zzaw(86400000L);
        this.zzo = zzawVar13;
        zzaw zzawVar14 = new zzaw(86400000L);
        this.zzp = zzawVar14;
        zzaw zzawVar15 = new zzaw(86400000L);
        this.zzq = zzawVar15;
        zzaw zzawVar16 = new zzaw(86400000L);
        this.zzs = zzawVar16;
        this.zzr = new zzaw(86400000L);
        zzaw zzawVar17 = new zzaw(86400000L);
        this.zzt = zzawVar17;
        zzaw zzawVar18 = new zzaw(86400000L);
        this.zzu = zzawVar18;
        zzaw zzawVar19 = new zzaw(86400000L);
        this.zzv = zzawVar19;
        zzc(zzawVar);
        zzc(zzawVar2);
        zzc(zzawVar3);
        zzc(zzawVar4);
        zzc(zzawVar5);
        zzc(zzawVar6);
        zzc(zzawVar7);
        zzc(zzawVar8);
        zzc(zzawVar9);
        zzc(zzawVar10);
        zzc(zzawVar11);
        zzc(zzawVar12);
        zzc(zzawVar13);
        zzc(zzawVar14);
        zzc(zzawVar15);
        zzc(zzawVar16);
        zzc(zzawVar16);
        zzc(zzawVar17);
        zzc(zzawVar18);
        zzc(zzawVar19);
        zzV();
    }

    private final long zzT(double d, long j, long j2) {
        long jElapsedRealtime = SystemClock.elapsedRealtime() - this.zzw;
        if (jElapsedRealtime < 0) {
            jElapsedRealtime = 0;
        }
        if (jElapsedRealtime == 0) {
            return j;
        }
        long j3 = j + ((long) (jElapsedRealtime * d));
        if (j2 > 0 && j3 > j2) {
            return j2;
        }
        if (j3 >= 0) {
            return j3;
        }
        return 0L;
    }

    private static zzar zzU(JSONObject jSONObject) {
        MediaError mediaErrorZza = MediaError.zza(jSONObject);
        zzar zzarVar = new zzar();
        zzarVar.zza = CastUtils.zzg(jSONObject, "customData");
        zzarVar.zzb = mediaErrorZza;
        return zzarVar;
    }

    private final void zzV() {
        this.zzw = 0L;
        this.zzx = null;
        Iterator it = zza().iterator();
        while (it.hasNext()) {
            ((zzaw) it.next()).zzc(2002);
        }
    }

    private final void zzW(JSONObject jSONObject, String str) {
        if (jSONObject.has("sequenceNumber")) {
            this.zzA = jSONObject.optInt("sequenceNumber", -1);
        } else {
            this.zza.w(str.concat(" message is missing a sequence number."), new Object[0]);
        }
    }

    private final void zzX() {
        zzap zzapVar = this.zzz;
        if (zzapVar != null) {
            zzapVar.zzc();
        }
    }

    private final void zzY() {
        zzap zzapVar = this.zzz;
        if (zzapVar != null) {
            zzapVar.zzd();
        }
    }

    private final void zzZ() {
        zzap zzapVar = this.zzz;
        if (zzapVar != null) {
            zzapVar.zzk();
        }
    }

    private final void zzaa() {
        zzap zzapVar = this.zzz;
        if (zzapVar != null) {
            zzapVar.zzm();
        }
    }

    private final boolean zzab() {
        return this.zzA != -1;
    }

    private static int[] zzac(JSONArray jSONArray) throws JSONException {
        if (jSONArray == null) {
            return null;
        }
        int[] iArr = new int[jSONArray.length()];
        for (int i = 0; i < jSONArray.length(); i++) {
            iArr[i] = jSONArray.getInt(i);
        }
        return iArr;
    }

    public final long zzB(zzau zzauVar) throws IllegalStateException {
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "GET_STATUS");
            MediaStatus mediaStatus = this.zzx;
            if (mediaStatus != null) {
                jSONObject.put("mediaSessionId", mediaStatus.zzb());
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzj.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzC(zzau zzauVar, MediaSeekOptions mediaSeekOptions) throws IllegalStateException, zzaq {
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        long position = mediaSeekOptions.isSeekToInfinite() ? 4294967296000L : mediaSeekOptions.getPosition();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "SEEK");
            jSONObject.put("mediaSessionId", zzn());
            jSONObject.put("currentTime", CastUtils.millisecToSec(position));
            if (mediaSeekOptions.getResumeState() == 1) {
                jSONObject.put("resumeState", "PLAYBACK_START");
            } else if (mediaSeekOptions.getResumeState() == 2) {
                jSONObject.put("resumeState", "PLAYBACK_PAUSE");
            }
            if (mediaSeekOptions.getCustomData() != null) {
                jSONObject.put("customData", mediaSeekOptions.getCustomData());
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzy = Long.valueOf(position);
        this.zzg.zzb(jZzd, new zzam(this, zzauVar));
        return jZzd;
    }

    public final long zzE(zzau zzauVar, double d, JSONObject jSONObject) throws IllegalStateException, zzaq {
        if (this.zzx == null) {
            throw new zzaq();
        }
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "SET_PLAYBACK_RATE");
            jSONObject2.put("playbackRate", d);
            Preconditions.checkNotNull(this.zzx, "mediaStatus should not be null");
            jSONObject2.put("mediaSessionId", this.zzx.zzb());
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzt.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzF(zzau zzauVar, boolean z, JSONObject jSONObject) throws IllegalStateException, zzaq {
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "SET_VOLUME");
            jSONObject2.put("mediaSessionId", zzn());
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("muted", z);
            jSONObject2.put(MediaRouteProviderProtocol.CLIENT_DATA_VOLUME, jSONObject3);
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzi.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzG(zzau zzauVar, double d, JSONObject jSONObject) throws IllegalStateException, IllegalArgumentException, zzaq {
        if (Double.isInfinite(d) || Double.isNaN(d)) {
            throw new IllegalArgumentException("Volume cannot be " + d);
        }
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "SET_VOLUME");
            jSONObject2.put("mediaSessionId", zzn());
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put(FirebaseAnalytics.Param.LEVEL, d);
            jSONObject2.put(MediaRouteProviderProtocol.CLIENT_DATA_VOLUME, jSONObject3);
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzh.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzI(zzau zzauVar) throws IllegalStateException, zzaq {
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "SKIP_AD");
            jSONObject.put("mediaSessionId", zzn());
        } catch (JSONException e) {
            this.zza.w(String.format(Locale.ROOT, "Error creating SkipAd message: %s", e.getMessage()), new Object[0]);
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzu.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzJ(zzau zzauVar, JSONObject jSONObject) throws IllegalStateException, zzaq {
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "STOP");
            jSONObject2.put("mediaSessionId", zzn());
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzf.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final MediaInfo zzK() {
        MediaStatus mediaStatus = this.zzx;
        if (mediaStatus == null) {
            return null;
        }
        return mediaStatus.getMediaInfo();
    }

    public final MediaStatus zzL() {
        return this.zzx;
    }

    public final Task zzN(JSONObject jSONObject) {
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "STORE_SESSION");
            JSONObject jSONObject3 = new JSONObject();
            jSONObject3.put("assistant_supported", true);
            jSONObject3.put("display_supported", true);
            jSONObject3.put("is_group", false);
            jSONObject2.put("targetDeviceCapabilities", jSONObject3);
        } catch (JSONException e) {
            this.zza.w(e, "store session failed to create JSON message", new Object[0]);
        }
        try {
            zzg(jSONObject2.toString(), jZzd, null);
            this.zzv.zzb(jZzd, new zzan(this));
            TaskCompletionSource taskCompletionSource = new TaskCompletionSource();
            this.zzB = taskCompletionSource;
            return taskCompletionSource.getTask();
        } catch (IllegalStateException e2) {
            return Tasks.forException(e2);
        }
    }

    /* JADX WARN: Can't fix incorrect switch cases order, some code will duplicate */
    /* JADX WARN: Failed to restore switch over string. Please report as a decompilation issue */
    /* JADX WARN: Removed duplicated region for block: B:134:0x0285 A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:138:0x028f A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:141:0x02a2 A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:144:0x02b2 A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:147:0x02bf A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:150:0x02c9 A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:153:0x02d0 A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:156:0x02d7 A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:159:0x02de A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:164:0x02ef A[Catch: JSONException -> 0x0320, TryCatch #0 {JSONException -> 0x0320, blocks: (B:3:0x0014, B:41:0x00a1, B:43:0x00aa, B:45:0x00b2, B:47:0x00bc, B:49:0x00c8, B:50:0x00d5, B:52:0x00db, B:53:0x00ed, B:55:0x00f3, B:57:0x00ff, B:59:0x0113, B:80:0x014e, B:82:0x0163, B:84:0x017f, B:86:0x0185, B:88:0x018b, B:90:0x0191, B:92:0x0197, B:94:0x01a3, B:96:0x01ad, B:98:0x01b3, B:99:0x01bb, B:101:0x01c1, B:102:0x01d1, B:105:0x01d7, B:107:0x01e1, B:108:0x01f2, B:110:0x01f8, B:111:0x0208, B:113:0x0214, B:115:0x0220, B:116:0x0231, B:118:0x0237, B:119:0x0247, B:121:0x0254, B:123:0x0266, B:134:0x0285, B:137:0x028a, B:139:0x029e, B:141:0x02a2, B:142:0x02ae, B:144:0x02b2, B:145:0x02bb, B:147:0x02bf, B:148:0x02c5, B:150:0x02c9, B:151:0x02cc, B:153:0x02d0, B:154:0x02d3, B:156:0x02d7, B:157:0x02da, B:159:0x02de, B:161:0x02e8, B:162:0x02eb, B:164:0x02ef, B:166:0x0307, B:167:0x030f, B:169:0x0315, B:138:0x028f, B:127:0x0271, B:129:0x0279, B:165:0x02f9), top: B:175:0x0014 }] */
    /* JADX WARN: Removed duplicated region for block: B:37:0x0098  */
    /* JADX WARN: Removed duplicated region for block: B:74:0x0143  */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    public final void zzQ(java.lang.String r17) {
        /*
            Method dump skipped, instruction units count: 904
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.google.android.gms.cast.internal.zzas.zzQ(java.lang.String):void");
    }

    public final void zzR(long j, int i) {
        Iterator it = zza().iterator();
        while (it.hasNext()) {
            ((zzaw) it.next()).zzd(j, i, null);
        }
    }

    public final void zzS(zzap zzapVar) {
        this.zzz = zzapVar;
    }

    @Override // com.google.android.gms.cast.internal.zzp
    public final void zzf() {
        zzb();
        zzV();
    }

    public final long zzj() {
        MediaStatus mediaStatus;
        AdBreakStatus adBreakStatus;
        if (this.zzw == 0 || (mediaStatus = this.zzx) == null || (adBreakStatus = mediaStatus.getAdBreakStatus()) == null) {
            return 0L;
        }
        double playbackRate = mediaStatus.getPlaybackRate();
        if (playbackRate == 0.0d) {
            playbackRate = 1.0d;
        }
        return zzT(mediaStatus.getPlayerState() != 2 ? 0.0d : playbackRate, adBreakStatus.getCurrentBreakClipTimeInMs(), 0L);
    }

    public final long zzk() {
        MediaLiveSeekableRange liveSeekableRange;
        MediaStatus mediaStatus = this.zzx;
        if (mediaStatus == null || (liveSeekableRange = mediaStatus.getLiveSeekableRange()) == null) {
            return 0L;
        }
        long endTime = liveSeekableRange.getEndTime();
        return !liveSeekableRange.isLiveDone() ? zzT(1.0d, endTime, -1L) : endTime;
    }

    public final long zzl() {
        MediaLiveSeekableRange liveSeekableRange;
        MediaStatus mediaStatus = this.zzx;
        if (mediaStatus == null || (liveSeekableRange = mediaStatus.getLiveSeekableRange()) == null) {
            return 0L;
        }
        long startTime = liveSeekableRange.getStartTime();
        if (liveSeekableRange.isMovingWindow()) {
            startTime = zzT(1.0d, startTime, -1L);
        }
        return liveSeekableRange.isLiveDone() ? Math.min(startTime, liveSeekableRange.getEndTime()) : startTime;
    }

    public final long zzm() {
        MediaStatus mediaStatus;
        MediaInfo mediaInfoZzK = zzK();
        if (mediaInfoZzK == null || (mediaStatus = this.zzx) == null) {
            return 0L;
        }
        Long l = this.zzy;
        if (l == null) {
            if (this.zzw == 0) {
                return 0L;
            }
            double playbackRate = mediaStatus.getPlaybackRate();
            long streamPosition = mediaStatus.getStreamPosition();
            return (playbackRate == 0.0d || mediaStatus.getPlayerState() != 2) ? streamPosition : zzT(playbackRate, streamPosition, mediaInfoZzK.getStreamDuration());
        }
        if (l.equals(4294967296000L)) {
            if (this.zzx.getLiveSeekableRange() != null) {
                return Math.min(l.longValue(), zzk());
            }
            if (zzo() >= 0) {
                return Math.min(l.longValue(), zzo());
            }
        }
        return l.longValue();
    }

    public final long zzn() throws zzaq {
        MediaStatus mediaStatus = this.zzx;
        if (mediaStatus != null) {
            return mediaStatus.zzb();
        }
        throw new zzaq();
    }

    public final long zzo() {
        MediaInfo mediaInfoZzK = zzK();
        if (mediaInfoZzK != null) {
            return mediaInfoZzK.getStreamDuration();
        }
        return 0L;
    }

    public final long zzp(zzau zzauVar, MediaLoadRequestData mediaLoadRequestData) throws IllegalStateException, IllegalArgumentException {
        if (mediaLoadRequestData.getMediaInfo() == null && mediaLoadRequestData.getQueueData() == null) {
            throw new IllegalArgumentException("MediaInfo and MediaQueueData should not be both null");
        }
        JSONObject json = mediaLoadRequestData.toJson();
        if (json == null) {
            throw new IllegalArgumentException("Failed to jsonify the load request due to malformed request");
        }
        long jZzd = zzd();
        try {
            json.put("requestId", jZzd);
            json.put("type", "LOAD");
        } catch (JSONException unused) {
        }
        zzg(json.toString(), jZzd, null);
        this.zzc.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzq(zzau zzauVar, JSONObject jSONObject) throws IllegalStateException, zzaq {
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "PAUSE");
            jSONObject2.put("mediaSessionId", zzn());
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzd.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzr(zzau zzauVar, JSONObject jSONObject) throws IllegalStateException, zzaq {
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "PLAY");
            jSONObject2.put("mediaSessionId", zzn());
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zze.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzs(String str, List list) throws IllegalStateException {
        long jZzd = zzd();
        JSONObject jSONObject = new JSONObject();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "PRECACHE");
            jSONObject.put("precacheData", str);
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        return jZzd;
    }

    public final long zzt(zzau zzauVar, int i, int i2, int i3) throws IllegalArgumentException, zzaq {
        if (i2 > 0 && i3 == 0) {
            i3 = 0;
        } else if (i2 != 0 || i3 <= 0) {
            throw new IllegalArgumentException("Exactly one of nextCount and prevCount must be positive and the other must be zero");
        }
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "QUEUE_GET_ITEM_RANGE");
            jSONObject.put("mediaSessionId", zzn());
            jSONObject.put("itemId", i);
            if (i2 > 0) {
                jSONObject.put("nextCount", i2);
            }
            if (i3 > 0) {
                jSONObject.put("prevCount", i3);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzs.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzu(zzau zzauVar) throws IllegalStateException, zzaq {
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "QUEUE_GET_ITEM_IDS");
            jSONObject.put("mediaSessionId", zzn());
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzq.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzv(zzau zzauVar, int[] iArr) throws IllegalArgumentException, zzaq {
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "QUEUE_GET_ITEMS");
            jSONObject.put("mediaSessionId", zzn());
            JSONArray jSONArray = new JSONArray();
            for (int i : iArr) {
                jSONArray.put(i);
            }
            jSONObject.put("itemIds", jSONArray);
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzr.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzD(zzau zzauVar, long[] jArr) throws IllegalStateException, zzaq {
        if (jArr == null) {
            throw new IllegalArgumentException("trackIds cannot be null");
        }
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "EDIT_TRACKS_INFO");
            jSONObject.put("mediaSessionId", zzn());
            JSONArray jSONArray = new JSONArray();
            for (int i = 0; i < jArr.length; i++) {
                jSONArray.put(i, jArr[i]);
            }
            jSONObject.put("activeTrackIds", jSONArray);
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzk.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzH(zzau zzauVar, TextTrackStyle textTrackStyle) throws IllegalStateException, zzaq {
        if (textTrackStyle == null) {
            throw new IllegalArgumentException("trackStyle cannot be null");
        }
        JSONObject jSONObject = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject.put("requestId", jZzd);
            jSONObject.put("type", "EDIT_TRACKS_INFO");
            jSONObject.put("textTrackStyle", textTrackStyle.zza());
            jSONObject.put("mediaSessionId", zzn());
        } catch (JSONException unused) {
        }
        zzg(jSONObject.toString(), jZzd, null);
        this.zzl.zzb(jZzd, zzauVar);
        return jZzd;
    }

    public final long zzy(zzau zzauVar, int[] iArr, JSONObject jSONObject) throws IllegalStateException, IllegalArgumentException, zzaq {
        if (iArr == null || iArr.length == 0) {
            throw new IllegalArgumentException("itemIdsToRemove must not be null or empty.");
        }
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "QUEUE_REMOVE");
            jSONObject2.put("mediaSessionId", zzn());
            JSONArray jSONArray = new JSONArray();
            for (int i = 0; i < iArr.length; i++) {
                jSONArray.put(i, iArr[i]);
            }
            jSONObject2.put("itemIds", jSONArray);
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
            if (zzab()) {
                jSONObject2.put("sequenceNumber", this.zzA);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzo.zzb(jZzd, new zzao(this, zzauVar));
        return jZzd;
    }

    public final long zzz(zzau zzauVar, int[] iArr, int i, JSONObject jSONObject) throws IllegalStateException, IllegalArgumentException, zzaq {
        if (iArr == null || iArr.length == 0) {
            throw new IllegalArgumentException("itemIdsToReorder must not be null or empty.");
        }
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "QUEUE_REORDER");
            jSONObject2.put("mediaSessionId", zzn());
            JSONArray jSONArray = new JSONArray();
            for (int i2 = 0; i2 < iArr.length; i2++) {
                jSONArray.put(i2, iArr[i2]);
            }
            jSONObject2.put("itemIds", jSONArray);
            if (i != 0) {
                jSONObject2.put("insertBefore", i);
            }
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
            if (zzab()) {
                jSONObject2.put("sequenceNumber", this.zzA);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzp.zzb(jZzd, new zzao(this, zzauVar));
        return jZzd;
    }

    public final long zzw(zzau zzauVar, MediaQueueItem[] mediaQueueItemArr, int i, int i2, int i3, long j, JSONObject jSONObject) throws IllegalStateException, IllegalArgumentException, zzaq {
        if (mediaQueueItemArr == null || mediaQueueItemArr.length == 0) {
            throw new IllegalArgumentException("itemsToInsert must not be null or empty.");
        }
        if (j != -1 && j < 0) {
            throw new IllegalArgumentException("playPosition can not be negative: " + j);
        }
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "QUEUE_INSERT");
            jSONObject2.put("mediaSessionId", zzn());
            JSONArray jSONArray = new JSONArray();
            for (int i4 = 0; i4 < mediaQueueItemArr.length; i4++) {
                jSONArray.put(i4, mediaQueueItemArr[i4].toJson());
            }
            jSONObject2.put(FirebaseAnalytics.Param.ITEMS, jSONArray);
            if (i != 0) {
                jSONObject2.put("insertBefore", i);
            }
            if (i3 != -1) {
                jSONObject2.put("currentItemIndex", 0);
            }
            if (j != -1) {
                jSONObject2.put("currentTime", CastUtils.millisecToSec(j));
            }
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
            if (zzab()) {
                jSONObject2.put("sequenceNumber", this.zzA);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzm.zzb(jZzd, new zzao(this, zzauVar));
        return jZzd;
    }

    public final long zzA(zzau zzauVar, int i, long j, MediaQueueItem[] mediaQueueItemArr, int i2, Boolean bool, Integer num, JSONObject jSONObject) throws IllegalStateException, IllegalArgumentException, zzaq {
        if (j != -1 && j < 0) {
            throw new IllegalArgumentException("playPosition cannot be negative: " + j);
        }
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "QUEUE_UPDATE");
            jSONObject2.put("mediaSessionId", zzn());
            if (i != 0) {
                jSONObject2.put("currentItemId", i);
            }
            if (i2 != 0) {
                jSONObject2.put("jump", i2);
            }
            if (mediaQueueItemArr != null && mediaQueueItemArr.length > 0) {
                JSONArray jSONArray = new JSONArray();
                for (int i3 = 0; i3 < mediaQueueItemArr.length; i3++) {
                    jSONArray.put(i3, mediaQueueItemArr[i3].toJson());
                }
                jSONObject2.put(FirebaseAnalytics.Param.ITEMS, jSONArray);
            }
            if (bool != null) {
                jSONObject2.put("shuffle", bool);
            }
            String strZza = MediaCommon.zza(num);
            if (strZza != null) {
                jSONObject2.put("repeatMode", strZza);
            }
            if (j != -1) {
                jSONObject2.put("currentTime", CastUtils.millisecToSec(j));
            }
            if (jSONObject != null) {
                jSONObject2.put("customData", jSONObject);
            }
            if (zzab()) {
                jSONObject2.put("sequenceNumber", this.zzA);
            }
        } catch (JSONException unused) {
        }
        zzg(jSONObject2.toString(), jZzd, null);
        this.zzn.zzb(jZzd, new zzao(this, zzauVar));
        return jZzd;
    }

    public final long zzx(zzau zzauVar, MediaQueueItem[] mediaQueueItemArr, int i, int i2, long j, JSONObject jSONObject) throws IllegalStateException, IllegalArgumentException {
        int length;
        String strZza;
        if (mediaQueueItemArr == null || (length = mediaQueueItemArr.length) == 0) {
            throw new IllegalArgumentException("items must not be null or empty.");
        }
        if (i < 0 || i >= length) {
            throw new IllegalArgumentException("Invalid startIndex: " + i);
        }
        if (j != -1 && j < 0) {
            throw new IllegalArgumentException("playPosition can not be negative: " + j);
        }
        JSONObject jSONObject2 = new JSONObject();
        long jZzd = zzd();
        this.zzc.zzb(jZzd, zzauVar);
        try {
            jSONObject2.put("requestId", jZzd);
            jSONObject2.put("type", "QUEUE_LOAD");
            JSONArray jSONArray = new JSONArray();
            for (int i3 = 0; i3 < mediaQueueItemArr.length; i3++) {
                jSONArray.put(i3, mediaQueueItemArr[i3].toJson());
            }
            jSONObject2.put(FirebaseAnalytics.Param.ITEMS, jSONArray);
            strZza = MediaCommon.zza(Integer.valueOf(i2));
        } catch (JSONException unused) {
        }
        if (strZza == null) {
            throw new IllegalArgumentException("Invalid repeat mode: " + i2);
        }
        jSONObject2.put("repeatMode", strZza);
        jSONObject2.put("startIndex", i);
        if (j != -1) {
            jSONObject2.put("currentTime", CastUtils.millisecToSec(j));
        }
        if (jSONObject != null) {
            jSONObject2.put("customData", jSONObject);
        }
        if (zzab()) {
            jSONObject2.put("sequenceNumber", this.zzA);
        }
        zzg(jSONObject2.toString(), jZzd, null);
        return jZzd;
    }
}
