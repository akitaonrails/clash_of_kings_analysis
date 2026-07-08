package com.vk.sdk.api.messages.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: MessagesAudioMessage.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010 \n\u0002\b\u001c\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001BS\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003\u0012\u0006\u0010\u0005\u001a\u00020\u0006\u0012\u0006\u0010\u0007\u001a\u00020\u0006\u0012\u0006\u0010\b\u001a\u00020\t\u0012\f\u0010\n\u001a\b\u0012\u0004\u0012\u00020\u00030\u000b\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0006\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u000eJ\t\u0010\u001d\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001e\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001f\u001a\u00020\u0006HÆ\u0003J\t\u0010 \u001a\u00020\u0006HÆ\u0003J\t\u0010!\u001a\u00020\tHÆ\u0003J\u000f\u0010\"\u001a\b\u0012\u0004\u0012\u00020\u00030\u000bHÆ\u0003J\u000b\u0010#\u001a\u0004\u0018\u00010\u0006HÆ\u0003J\u0010\u0010$\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010\u0019Jh\u0010%\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00032\b\b\u0002\u0010\u0005\u001a\u00020\u00062\b\b\u0002\u0010\u0007\u001a\u00020\u00062\b\b\u0002\u0010\b\u001a\u00020\t2\u000e\b\u0002\u0010\n\u001a\b\u0012\u0004\u0012\u00020\u00030\u000b2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00062\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0003HÆ\u0001¢\u0006\u0002\u0010&J\u0013\u0010'\u001a\u00020(2\b\u0010)\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010*\u001a\u00020\u0003HÖ\u0001J\t\u0010+\u001a\u00020\u0006HÖ\u0001R\u0018\u0010\f\u001a\u0004\u0018\u00010\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0012R\u0016\u0010\u0005\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0014\u0010\u0010R\u0016\u0010\u0007\u001a\u00020\u00068\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0010R\u0016\u0010\b\u001a\u00020\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u001a\u001a\u0004\b\u0018\u0010\u0019R\u001c\u0010\n\u001a\b\u0012\u0004\u0012\u00020\u00030\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001b\u0010\u001c¨\u0006,"}, d2 = {"Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;", "", "duration", "", "id", "linkMp3", "", "linkOgg", "ownerId", "Lcom/vk/dto/common/id/UserId;", "waveform", "", "accessKey", "transcriptError", "(IILjava/lang/String;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Ljava/util/List;Ljava/lang/String;Ljava/lang/Integer;)V", "getAccessKey", "()Ljava/lang/String;", "getDuration", "()I", "getId", "getLinkMp3", "getLinkOgg", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getTranscriptError", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getWaveform", "()Ljava/util/List;", "component1", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "copy", "(IILjava/lang/String;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Ljava/util/List;Ljava/lang/String;Ljava/lang/Integer;)Lcom/vk/sdk/api/messages/dto/MessagesAudioMessage;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class MessagesAudioMessage {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName("duration")
    private final int duration;

    @SerializedName("id")
    private final int id;

    @SerializedName("link_mp3")
    private final String linkMp3;

    @SerializedName("link_ogg")
    private final String linkOgg;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("transcript_error")
    private final Integer transcriptError;

    @SerializedName("waveform")
    private final List<Integer> waveform;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getDuration() {
        return this.duration;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getLinkMp3() {
        return this.linkMp3;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getLinkOgg() {
        return this.linkOgg;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final List<Integer> component6() {
        return this.waveform;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getTranscriptError() {
        return this.transcriptError;
    }

    public final MessagesAudioMessage copy(int duration, int id, String linkMp3, String linkOgg, UserId ownerId, List<Integer> waveform, String accessKey, Integer transcriptError) {
        Intrinsics.checkNotNullParameter(linkMp3, "linkMp3");
        Intrinsics.checkNotNullParameter(linkOgg, "linkOgg");
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(waveform, "waveform");
        return new MessagesAudioMessage(duration, id, linkMp3, linkOgg, ownerId, waveform, accessKey, transcriptError);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MessagesAudioMessage)) {
            return false;
        }
        MessagesAudioMessage messagesAudioMessage = (MessagesAudioMessage) other;
        return this.duration == messagesAudioMessage.duration && this.id == messagesAudioMessage.id && Intrinsics.areEqual(this.linkMp3, messagesAudioMessage.linkMp3) && Intrinsics.areEqual(this.linkOgg, messagesAudioMessage.linkOgg) && Intrinsics.areEqual(this.ownerId, messagesAudioMessage.ownerId) && Intrinsics.areEqual(this.waveform, messagesAudioMessage.waveform) && Intrinsics.areEqual(this.accessKey, messagesAudioMessage.accessKey) && Intrinsics.areEqual(this.transcriptError, messagesAudioMessage.transcriptError);
    }

    public int hashCode() {
        int iHashCode = ((((((((((this.duration * 31) + this.id) * 31) + this.linkMp3.hashCode()) * 31) + this.linkOgg.hashCode()) * 31) + this.ownerId.hashCode()) * 31) + this.waveform.hashCode()) * 31;
        String str = this.accessKey;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        Integer num = this.transcriptError;
        return iHashCode2 + (num != null ? num.hashCode() : 0);
    }

    public String toString() {
        return "MessagesAudioMessage(duration=" + this.duration + ", id=" + this.id + ", linkMp3=" + this.linkMp3 + ", linkOgg=" + this.linkOgg + ", ownerId=" + this.ownerId + ", waveform=" + this.waveform + ", accessKey=" + this.accessKey + ", transcriptError=" + this.transcriptError + ')';
    }

    public MessagesAudioMessage(int i, int i2, String linkMp3, String linkOgg, UserId ownerId, List<Integer> waveform, String str, Integer num) {
        Intrinsics.checkNotNullParameter(linkMp3, "linkMp3");
        Intrinsics.checkNotNullParameter(linkOgg, "linkOgg");
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(waveform, "waveform");
        this.duration = i;
        this.id = i2;
        this.linkMp3 = linkMp3;
        this.linkOgg = linkOgg;
        this.ownerId = ownerId;
        this.waveform = waveform;
        this.accessKey = str;
        this.transcriptError = num;
    }

    public /* synthetic */ MessagesAudioMessage(int i, int i2, String str, String str2, UserId userId, List list, String str3, Integer num, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, i2, str, str2, userId, list, (i3 & 64) != 0 ? null : str3, (i3 & 128) != 0 ? null : num);
    }

    public final int getDuration() {
        return this.duration;
    }

    public final int getId() {
        return this.id;
    }

    public final String getLinkMp3() {
        return this.linkMp3;
    }

    public final String getLinkOgg() {
        return this.linkOgg;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final List<Integer> getWaveform() {
        return this.waveform;
    }

    public final String getAccessKey() {
        return this.accessKey;
    }

    public final Integer getTranscriptError() {
        return this.transcriptError;
    }
}
