package com.vk.sdk.api.docs.dto;

import com.google.gson.annotations.SerializedName;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: DocsDocPreviewAudioMsg.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000(\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010 \n\u0002\b\u000e\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B+\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0005\u0012\f\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\u00030\b¢\u0006\u0002\u0010\tJ\t\u0010\u0011\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0012\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0013\u001a\u00020\u0005HÆ\u0003J\u000f\u0010\u0014\u001a\b\u0012\u0004\u0012\u00020\u00030\bHÆ\u0003J7\u0010\u0015\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00052\u000e\b\u0002\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\u00030\bHÆ\u0001J\u0013\u0010\u0016\u001a\u00020\u00172\b\u0010\u0018\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0019\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001a\u001a\u00020\u0005HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0006\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\rR\u001c\u0010\u0007\u001a\b\u0012\u0004\u0012\u00020\u00030\b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010¨\u0006\u001b"}, d2 = {"Lcom/vk/sdk/api/docs/dto/DocsDocPreviewAudioMsg;", "", "duration", "", "linkMp3", "", "linkOgg", "waveform", "", "(ILjava/lang/String;Ljava/lang/String;Ljava/util/List;)V", "getDuration", "()I", "getLinkMp3", "()Ljava/lang/String;", "getLinkOgg", "getWaveform", "()Ljava/util/List;", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class DocsDocPreviewAudioMsg {

    @SerializedName("duration")
    private final int duration;

    @SerializedName("link_mp3")
    private final String linkMp3;

    @SerializedName("link_ogg")
    private final String linkOgg;

    @SerializedName("waveform")
    private final List<Integer> waveform;

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ DocsDocPreviewAudioMsg copy$default(DocsDocPreviewAudioMsg docsDocPreviewAudioMsg, int i, String str, String str2, List list, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            i = docsDocPreviewAudioMsg.duration;
        }
        if ((i2 & 2) != 0) {
            str = docsDocPreviewAudioMsg.linkMp3;
        }
        if ((i2 & 4) != 0) {
            str2 = docsDocPreviewAudioMsg.linkOgg;
        }
        if ((i2 & 8) != 0) {
            list = docsDocPreviewAudioMsg.waveform;
        }
        return docsDocPreviewAudioMsg.copy(i, str, str2, list);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getDuration() {
        return this.duration;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getLinkMp3() {
        return this.linkMp3;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getLinkOgg() {
        return this.linkOgg;
    }

    public final List<Integer> component4() {
        return this.waveform;
    }

    public final DocsDocPreviewAudioMsg copy(int duration, String linkMp3, String linkOgg, List<Integer> waveform) {
        Intrinsics.checkNotNullParameter(linkMp3, "linkMp3");
        Intrinsics.checkNotNullParameter(linkOgg, "linkOgg");
        Intrinsics.checkNotNullParameter(waveform, "waveform");
        return new DocsDocPreviewAudioMsg(duration, linkMp3, linkOgg, waveform);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof DocsDocPreviewAudioMsg)) {
            return false;
        }
        DocsDocPreviewAudioMsg docsDocPreviewAudioMsg = (DocsDocPreviewAudioMsg) other;
        return this.duration == docsDocPreviewAudioMsg.duration && Intrinsics.areEqual(this.linkMp3, docsDocPreviewAudioMsg.linkMp3) && Intrinsics.areEqual(this.linkOgg, docsDocPreviewAudioMsg.linkOgg) && Intrinsics.areEqual(this.waveform, docsDocPreviewAudioMsg.waveform);
    }

    public int hashCode() {
        return (((((this.duration * 31) + this.linkMp3.hashCode()) * 31) + this.linkOgg.hashCode()) * 31) + this.waveform.hashCode();
    }

    public String toString() {
        return "DocsDocPreviewAudioMsg(duration=" + this.duration + ", linkMp3=" + this.linkMp3 + ", linkOgg=" + this.linkOgg + ", waveform=" + this.waveform + ')';
    }

    public DocsDocPreviewAudioMsg(int i, String linkMp3, String linkOgg, List<Integer> waveform) {
        Intrinsics.checkNotNullParameter(linkMp3, "linkMp3");
        Intrinsics.checkNotNullParameter(linkOgg, "linkOgg");
        Intrinsics.checkNotNullParameter(waveform, "waveform");
        this.duration = i;
        this.linkMp3 = linkMp3;
        this.linkOgg = linkOgg;
        this.waveform = waveform;
    }

    public final int getDuration() {
        return this.duration;
    }

    public final String getLinkMp3() {
        return this.linkMp3;
    }

    public final String getLinkOgg() {
        return this.linkOgg;
    }

    public final List<Integer> getWaveform() {
        return this.waveform;
    }
}
