package com.vk.sdk.api.newsfeed.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: NewsfeedItemWallpostFeedbackAnswer.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u0015\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0003¢\u0006\u0002\u0010\u0005J\t\u0010\t\u001a\u00020\u0003HÆ\u0003J\t\u0010\n\u001a\u00020\u0003HÆ\u0003J\u001d\u0010\u000b\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u0003HÆ\u0001J\u0013\u0010\f\u001a\u00020\r2\b\u0010\u000e\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u000f\u001a\u00020\u0010HÖ\u0001J\t\u0010\u0011\u001a\u00020\u0003HÖ\u0001R\u0016\u0010\u0004\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0006\u0010\u0007R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\b\u0010\u0007¨\u0006\u0012"}, d2 = {"Lcom/vk/sdk/api/newsfeed/dto/NewsfeedItemWallpostFeedbackAnswer;", "", "title", "", "id", "(Ljava/lang/String;Ljava/lang/String;)V", "getId", "()Ljava/lang/String;", "getTitle", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class NewsfeedItemWallpostFeedbackAnswer {

    @SerializedName("id")
    private final String id;

    @SerializedName("title")
    private final String title;

    public static /* synthetic */ NewsfeedItemWallpostFeedbackAnswer copy$default(NewsfeedItemWallpostFeedbackAnswer newsfeedItemWallpostFeedbackAnswer, String str, String str2, int i, Object obj) {
        if ((i & 1) != 0) {
            str = newsfeedItemWallpostFeedbackAnswer.title;
        }
        if ((i & 2) != 0) {
            str2 = newsfeedItemWallpostFeedbackAnswer.id;
        }
        return newsfeedItemWallpostFeedbackAnswer.copy(str, str2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getId() {
        return this.id;
    }

    public final NewsfeedItemWallpostFeedbackAnswer copy(String title, String id) {
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(id, "id");
        return new NewsfeedItemWallpostFeedbackAnswer(title, id);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof NewsfeedItemWallpostFeedbackAnswer)) {
            return false;
        }
        NewsfeedItemWallpostFeedbackAnswer newsfeedItemWallpostFeedbackAnswer = (NewsfeedItemWallpostFeedbackAnswer) other;
        return Intrinsics.areEqual(this.title, newsfeedItemWallpostFeedbackAnswer.title) && Intrinsics.areEqual(this.id, newsfeedItemWallpostFeedbackAnswer.id);
    }

    public int hashCode() {
        return (this.title.hashCode() * 31) + this.id.hashCode();
    }

    public String toString() {
        return "NewsfeedItemWallpostFeedbackAnswer(title=" + this.title + ", id=" + this.id + ')';
    }

    public NewsfeedItemWallpostFeedbackAnswer(String title, String id) {
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(id, "id");
        this.title = title;
        this.id = id;
    }

    public final String getTitle() {
        return this.title;
    }

    public final String getId() {
        return this.id;
    }
}
