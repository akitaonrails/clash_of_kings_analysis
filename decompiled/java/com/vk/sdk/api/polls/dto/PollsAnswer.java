package com.vk.sdk.api.polls.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PollsAnswer.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u0007\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u000f\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001B%\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\u0003¢\u0006\u0002\u0010\tJ\t\u0010\u0011\u001a\u00020\u0003HÆ\u0003J\t\u0010\u0012\u001a\u00020\u0005HÆ\u0003J\t\u0010\u0013\u001a\u00020\u0007HÆ\u0003J\t\u0010\u0014\u001a\u00020\u0003HÆ\u0003J1\u0010\u0015\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\u0016\u001a\u00020\u00172\b\u0010\u0018\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0019\u001a\u00020\u0003HÖ\u0001J\t\u0010\u001a\u001a\u00020\u0007HÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\f\u0010\rR\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000e\u0010\u000fR\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u000b¨\u0006\u001b"}, d2 = {"Lcom/vk/sdk/api/polls/dto/PollsAnswer;", "", "id", "", "rate", "", "text", "", "votes", "(IFLjava/lang/String;I)V", "getId", "()I", "getRate", "()F", "getText", "()Ljava/lang/String;", "getVotes", "component1", "component2", "component3", "component4", "copy", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PollsAnswer {

    @SerializedName("id")
    private final int id;

    @SerializedName("rate")
    private final float rate;

    @SerializedName("text")
    private final String text;

    @SerializedName("votes")
    private final int votes;

    public static /* synthetic */ PollsAnswer copy$default(PollsAnswer pollsAnswer, int i, float f, String str, int i2, int i3, Object obj) {
        if ((i3 & 1) != 0) {
            i = pollsAnswer.id;
        }
        if ((i3 & 2) != 0) {
            f = pollsAnswer.rate;
        }
        if ((i3 & 4) != 0) {
            str = pollsAnswer.text;
        }
        if ((i3 & 8) != 0) {
            i2 = pollsAnswer.votes;
        }
        return pollsAnswer.copy(i, f, str, i2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final float getRate() {
        return this.rate;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getText() {
        return this.text;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getVotes() {
        return this.votes;
    }

    public final PollsAnswer copy(int id, float rate, String text, int votes) {
        Intrinsics.checkNotNullParameter(text, "text");
        return new PollsAnswer(id, rate, text, votes);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PollsAnswer)) {
            return false;
        }
        PollsAnswer pollsAnswer = (PollsAnswer) other;
        return this.id == pollsAnswer.id && Float.compare(this.rate, pollsAnswer.rate) == 0 && Intrinsics.areEqual(this.text, pollsAnswer.text) && this.votes == pollsAnswer.votes;
    }

    public int hashCode() {
        return (((((this.id * 31) + Float.floatToIntBits(this.rate)) * 31) + this.text.hashCode()) * 31) + this.votes;
    }

    public String toString() {
        return "PollsAnswer(id=" + this.id + ", rate=" + this.rate + ", text=" + this.text + ", votes=" + this.votes + ')';
    }

    public PollsAnswer(int i, float f, String text, int i2) {
        Intrinsics.checkNotNullParameter(text, "text");
        this.id = i;
        this.rate = f;
        this.text = text;
        this.votes = i2;
    }

    public final int getId() {
        return this.id;
    }

    public final float getRate() {
        return this.rate;
    }

    public final String getText() {
        return this.text;
    }

    public final int getVotes() {
        return this.votes;
    }
}
