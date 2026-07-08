package com.vk.sdk.api.polls.dto;

import com.facebook.internal.NativeProtocol;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import java.util.List;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PollsPoll.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000B\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000b\n\u0000\n\u0002\u0010\b\n\u0002\b\u0007\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\bA\b\u0086\b\u0018\u00002\u00020\u0001Bï\u0001\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0003\u0012\u0006\u0010\u0007\u001a\u00020\u0003\u0012\u0006\u0010\b\u001a\u00020\u0003\u0012\u0006\u0010\t\u001a\u00020\u0003\u0012\u0006\u0010\n\u001a\u00020\u0003\u0012\u0006\u0010\u000b\u001a\u00020\u0003\u0012\f\u0010\f\u001a\b\u0012\u0004\u0012\u00020\u000e0\r\u0012\u0006\u0010\u000f\u001a\u00020\u0005\u0012\u0006\u0010\u0010\u001a\u00020\u0005\u0012\u0006\u0010\u0011\u001a\u00020\u0012\u0012\u0006\u0010\u0013\u001a\u00020\u0014\u0012\u0006\u0010\u0015\u001a\u00020\u0005\u0012\u0006\u0010\u0016\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0003\u0012\u0010\b\u0002\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u0019\u0018\u00010\r\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u0005\u0012\u0010\b\u0002\u0010\u001b\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\r\u0012\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u0014\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u001e\u0012\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010\u001e¢\u0006\u0002\u0010!J\t\u0010B\u001a\u00020\u0003HÆ\u0003J\t\u0010C\u001a\u00020\u0005HÆ\u0003J\t\u0010D\u001a\u00020\u0005HÆ\u0003J\t\u0010E\u001a\u00020\u0012HÆ\u0003J\t\u0010F\u001a\u00020\u0014HÆ\u0003J\t\u0010G\u001a\u00020\u0005HÆ\u0003J\t\u0010H\u001a\u00020\u0003HÆ\u0003J\u0010\u0010I\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u0010#J\u0011\u0010J\u001a\n\u0012\u0004\u0012\u00020\u0019\u0018\u00010\rHÆ\u0003J\u0010\u0010K\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010&J\u0011\u0010L\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\rHÆ\u0003J\t\u0010M\u001a\u00020\u0005HÆ\u0003J\u000b\u0010N\u001a\u0004\u0018\u00010\u0014HÆ\u0003J\u000b\u0010O\u001a\u0004\u0018\u00010\u001eHÆ\u0003J\u0010\u0010P\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010&J\u000b\u0010Q\u001a\u0004\u0018\u00010\u001eHÆ\u0003J\t\u0010R\u001a\u00020\u0003HÆ\u0003J\t\u0010S\u001a\u00020\u0003HÆ\u0003J\t\u0010T\u001a\u00020\u0003HÆ\u0003J\t\u0010U\u001a\u00020\u0003HÆ\u0003J\t\u0010V\u001a\u00020\u0003HÆ\u0003J\t\u0010W\u001a\u00020\u0003HÆ\u0003J\u000f\u0010X\u001a\b\u0012\u0004\u0012\u00020\u000e0\rHÆ\u0003J\u0096\u0002\u0010Y\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00032\b\b\u0002\u0010\u0007\u001a\u00020\u00032\b\b\u0002\u0010\b\u001a\u00020\u00032\b\b\u0002\u0010\t\u001a\u00020\u00032\b\b\u0002\u0010\n\u001a\u00020\u00032\b\b\u0002\u0010\u000b\u001a\u00020\u00032\u000e\b\u0002\u0010\f\u001a\b\u0012\u0004\u0012\u00020\u000e0\r2\b\b\u0002\u0010\u000f\u001a\u00020\u00052\b\b\u0002\u0010\u0010\u001a\u00020\u00052\b\b\u0002\u0010\u0011\u001a\u00020\u00122\b\b\u0002\u0010\u0013\u001a\u00020\u00142\b\b\u0002\u0010\u0015\u001a\u00020\u00052\b\b\u0002\u0010\u0016\u001a\u00020\u00032\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00032\u0010\b\u0002\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u0019\u0018\u00010\r2\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u00052\u0010\b\u0002\u0010\u001b\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\r2\n\b\u0002\u0010\u001c\u001a\u0004\u0018\u00010\u00142\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u001e2\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010 \u001a\u0004\u0018\u00010\u001eHÆ\u0001¢\u0006\u0002\u0010ZJ\u0013\u0010[\u001a\u00020\u00032\b\u0010\\\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010]\u001a\u00020\u0005HÖ\u0001J\t\u0010^\u001a\u00020\u0014HÖ\u0001R\u001a\u0010\u0017\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010$\u001a\u0004\b\"\u0010#R\u001a\u0010\u001a\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010'\u001a\u0004\b%\u0010&R\u001e\u0010\u001b\u001a\n\u0012\u0004\u0012\u00020\u0005\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b(\u0010)R\u001c\u0010\f\u001a\b\u0012\u0004\u0012\u00020\u000e0\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b*\u0010)R\u001a\u0010\u001f\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010'\u001a\u0004\b+\u0010&R\u0018\u0010 \u001a\u0004\u0018\u00010\u001e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b,\u0010-R\u0016\u0010\b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010/R\u0016\u0010\n\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b0\u0010/R\u0016\u0010\u000b\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b1\u0010/R\u0016\u0010\t\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b2\u0010/R\u0016\u0010\u0006\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u0010/R\u0016\u0010\u000f\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b4\u00105R\u0016\u0010\u0016\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b6\u0010/R\u0018\u0010\u001c\u001a\u0004\u0018\u00010\u00148\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u00108R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b9\u00105R\u001e\u0010\u0018\u001a\n\u0012\u0004\u0012\u00020\u0019\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b:\u0010)R\u0016\u0010\u0010\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b;\u00105R\u0016\u0010\u0007\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010/R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b<\u0010/R\u0016\u0010\u0011\u001a\u00020\u00128\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b=\u0010>R\u0018\u0010\u001d\u001a\u0004\u0018\u00010\u001e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b?\u0010-R\u0016\u0010\u0013\u001a\u00020\u00148\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b@\u00108R\u0016\u0010\u0015\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bA\u00105¨\u0006_"}, d2 = {"Lcom/vk/sdk/api/polls/dto/PollsPoll;", "", "multiple", "", "endDate", "", "closed", "isBoard", "canEdit", "canVote", "canReport", "canShare", "answers", "", "Lcom/vk/sdk/api/polls/dto/PollsAnswer;", "created", "id", "ownerId", "Lcom/vk/dto/common/id/UserId;", "question", "", "votes", "disableUnvote", "anonymous", NativeProtocol.AUDIENCE_FRIENDS, "Lcom/vk/sdk/api/polls/dto/PollsFriend;", "answerId", "answerIds", "embedHash", "photo", "Lcom/vk/sdk/api/polls/dto/PollsBackground;", "authorId", "background", "(ZIZZZZZZLjava/util/List;IILcom/vk/dto/common/id/UserId;Ljava/lang/String;IZLjava/lang/Boolean;Ljava/util/List;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/String;Lcom/vk/sdk/api/polls/dto/PollsBackground;Ljava/lang/Integer;Lcom/vk/sdk/api/polls/dto/PollsBackground;)V", "getAnonymous", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getAnswerId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getAnswerIds", "()Ljava/util/List;", "getAnswers", "getAuthorId", "getBackground", "()Lcom/vk/sdk/api/polls/dto/PollsBackground;", "getCanEdit", "()Z", "getCanReport", "getCanShare", "getCanVote", "getClosed", "getCreated", "()I", "getDisableUnvote", "getEmbedHash", "()Ljava/lang/String;", "getEndDate", "getFriends", "getId", "getMultiple", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getPhoto", "getQuestion", "getVotes", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(ZIZZZZZZLjava/util/List;IILcom/vk/dto/common/id/UserId;Ljava/lang/String;IZLjava/lang/Boolean;Ljava/util/List;Ljava/lang/Integer;Ljava/util/List;Ljava/lang/String;Lcom/vk/sdk/api/polls/dto/PollsBackground;Ljava/lang/Integer;Lcom/vk/sdk/api/polls/dto/PollsBackground;)Lcom/vk/sdk/api/polls/dto/PollsPoll;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PollsPoll {

    @SerializedName("anonymous")
    private final Boolean anonymous;

    @SerializedName("answer_id")
    private final Integer answerId;

    @SerializedName("answer_ids")
    private final List<Integer> answerIds;

    @SerializedName("answers")
    private final List<PollsAnswer> answers;

    @SerializedName("author_id")
    private final Integer authorId;

    @SerializedName("background")
    private final PollsBackground background;

    @SerializedName("can_edit")
    private final boolean canEdit;

    @SerializedName("can_report")
    private final boolean canReport;

    @SerializedName("can_share")
    private final boolean canShare;

    @SerializedName("can_vote")
    private final boolean canVote;

    @SerializedName("closed")
    private final boolean closed;

    @SerializedName("created")
    private final int created;

    @SerializedName("disable_unvote")
    private final boolean disableUnvote;

    @SerializedName("embed_hash")
    private final String embedHash;

    @SerializedName(FirebaseAnalytics.Param.END_DATE)
    private final int endDate;

    @SerializedName(NativeProtocol.AUDIENCE_FRIENDS)
    private final List<PollsFriend> friends;

    @SerializedName("id")
    private final int id;

    @SerializedName("is_board")
    private final boolean isBoard;

    @SerializedName("multiple")
    private final boolean multiple;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("photo")
    private final PollsBackground photo;

    @SerializedName("question")
    private final String question;

    @SerializedName("votes")
    private final int votes;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final boolean getMultiple() {
        return this.multiple;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final int getCreated() {
        return this.created;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final String getQuestion() {
        return this.question;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final int getVotes() {
        return this.votes;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final boolean getDisableUnvote() {
        return this.disableUnvote;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final Boolean getAnonymous() {
        return this.anonymous;
    }

    public final List<PollsFriend> component17() {
        return this.friends;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final Integer getAnswerId() {
        return this.answerId;
    }

    public final List<Integer> component19() {
        return this.answerIds;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getEndDate() {
        return this.endDate;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final String getEmbedHash() {
        return this.embedHash;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final PollsBackground getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final Integer getAuthorId() {
        return this.authorId;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final PollsBackground getBackground() {
        return this.background;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final boolean getClosed() {
        return this.closed;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final boolean getIsBoard() {
        return this.isBoard;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final boolean getCanEdit() {
        return this.canEdit;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final boolean getCanVote() {
        return this.canVote;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final boolean getCanReport() {
        return this.canReport;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final boolean getCanShare() {
        return this.canShare;
    }

    public final List<PollsAnswer> component9() {
        return this.answers;
    }

    public final PollsPoll copy(boolean multiple, int endDate, boolean closed, boolean isBoard, boolean canEdit, boolean canVote, boolean canReport, boolean canShare, List<PollsAnswer> answers, int created, int id, UserId ownerId, String question, int votes, boolean disableUnvote, Boolean anonymous, List<PollsFriend> friends, Integer answerId, List<Integer> answerIds, String embedHash, PollsBackground photo, Integer authorId, PollsBackground background) {
        Intrinsics.checkNotNullParameter(answers, "answers");
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(question, "question");
        return new PollsPoll(multiple, endDate, closed, isBoard, canEdit, canVote, canReport, canShare, answers, created, id, ownerId, question, votes, disableUnvote, anonymous, friends, answerId, answerIds, embedHash, photo, authorId, background);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PollsPoll)) {
            return false;
        }
        PollsPoll pollsPoll = (PollsPoll) other;
        return this.multiple == pollsPoll.multiple && this.endDate == pollsPoll.endDate && this.closed == pollsPoll.closed && this.isBoard == pollsPoll.isBoard && this.canEdit == pollsPoll.canEdit && this.canVote == pollsPoll.canVote && this.canReport == pollsPoll.canReport && this.canShare == pollsPoll.canShare && Intrinsics.areEqual(this.answers, pollsPoll.answers) && this.created == pollsPoll.created && this.id == pollsPoll.id && Intrinsics.areEqual(this.ownerId, pollsPoll.ownerId) && Intrinsics.areEqual(this.question, pollsPoll.question) && this.votes == pollsPoll.votes && this.disableUnvote == pollsPoll.disableUnvote && Intrinsics.areEqual(this.anonymous, pollsPoll.anonymous) && Intrinsics.areEqual(this.friends, pollsPoll.friends) && Intrinsics.areEqual(this.answerId, pollsPoll.answerId) && Intrinsics.areEqual(this.answerIds, pollsPoll.answerIds) && Intrinsics.areEqual(this.embedHash, pollsPoll.embedHash) && Intrinsics.areEqual(this.photo, pollsPoll.photo) && Intrinsics.areEqual(this.authorId, pollsPoll.authorId) && Intrinsics.areEqual(this.background, pollsPoll.background);
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r0v1, types: [int] */
    /* JADX WARN: Type inference failed for: r0v46 */
    /* JADX WARN: Type inference failed for: r0v47 */
    /* JADX WARN: Type inference failed for: r1v0 */
    /* JADX WARN: Type inference failed for: r1v1, types: [int] */
    /* JADX WARN: Type inference failed for: r1v31 */
    /* JADX WARN: Type inference failed for: r2v10, types: [int] */
    /* JADX WARN: Type inference failed for: r2v12, types: [int] */
    /* JADX WARN: Type inference failed for: r2v2, types: [int] */
    /* JADX WARN: Type inference failed for: r2v26 */
    /* JADX WARN: Type inference failed for: r2v27 */
    /* JADX WARN: Type inference failed for: r2v28 */
    /* JADX WARN: Type inference failed for: r2v29 */
    /* JADX WARN: Type inference failed for: r2v30 */
    /* JADX WARN: Type inference failed for: r2v31 */
    /* JADX WARN: Type inference failed for: r2v32 */
    /* JADX WARN: Type inference failed for: r2v33 */
    /* JADX WARN: Type inference failed for: r2v34 */
    /* JADX WARN: Type inference failed for: r2v35 */
    /* JADX WARN: Type inference failed for: r2v36 */
    /* JADX WARN: Type inference failed for: r2v37 */
    /* JADX WARN: Type inference failed for: r2v4, types: [int] */
    /* JADX WARN: Type inference failed for: r2v6, types: [int] */
    /* JADX WARN: Type inference failed for: r2v8, types: [int] */
    public int hashCode() {
        boolean z = this.multiple;
        ?? r0 = z;
        if (z) {
            r0 = 1;
        }
        int i = ((r0 * 31) + this.endDate) * 31;
        boolean z2 = this.closed;
        ?? r2 = z2;
        if (z2) {
            r2 = 1;
        }
        int i2 = (i + r2) * 31;
        boolean z3 = this.isBoard;
        ?? r22 = z3;
        if (z3) {
            r22 = 1;
        }
        int i3 = (i2 + r22) * 31;
        boolean z4 = this.canEdit;
        ?? r23 = z4;
        if (z4) {
            r23 = 1;
        }
        int i4 = (i3 + r23) * 31;
        boolean z5 = this.canVote;
        ?? r24 = z5;
        if (z5) {
            r24 = 1;
        }
        int i5 = (i4 + r24) * 31;
        boolean z6 = this.canReport;
        ?? r25 = z6;
        if (z6) {
            r25 = 1;
        }
        int i6 = (i5 + r25) * 31;
        boolean z7 = this.canShare;
        ?? r26 = z7;
        if (z7) {
            r26 = 1;
        }
        int iHashCode = (((((((((((((i6 + r26) * 31) + this.answers.hashCode()) * 31) + this.created) * 31) + this.id) * 31) + this.ownerId.hashCode()) * 31) + this.question.hashCode()) * 31) + this.votes) * 31;
        boolean z8 = this.disableUnvote;
        int i7 = (iHashCode + (z8 ? 1 : z8)) * 31;
        Boolean bool = this.anonymous;
        int iHashCode2 = (i7 + (bool == null ? 0 : bool.hashCode())) * 31;
        List<PollsFriend> list = this.friends;
        int iHashCode3 = (iHashCode2 + (list == null ? 0 : list.hashCode())) * 31;
        Integer num = this.answerId;
        int iHashCode4 = (iHashCode3 + (num == null ? 0 : num.hashCode())) * 31;
        List<Integer> list2 = this.answerIds;
        int iHashCode5 = (iHashCode4 + (list2 == null ? 0 : list2.hashCode())) * 31;
        String str = this.embedHash;
        int iHashCode6 = (iHashCode5 + (str == null ? 0 : str.hashCode())) * 31;
        PollsBackground pollsBackground = this.photo;
        int iHashCode7 = (iHashCode6 + (pollsBackground == null ? 0 : pollsBackground.hashCode())) * 31;
        Integer num2 = this.authorId;
        int iHashCode8 = (iHashCode7 + (num2 == null ? 0 : num2.hashCode())) * 31;
        PollsBackground pollsBackground2 = this.background;
        return iHashCode8 + (pollsBackground2 != null ? pollsBackground2.hashCode() : 0);
    }

    public String toString() {
        return "PollsPoll(multiple=" + this.multiple + ", endDate=" + this.endDate + ", closed=" + this.closed + ", isBoard=" + this.isBoard + ", canEdit=" + this.canEdit + ", canVote=" + this.canVote + ", canReport=" + this.canReport + ", canShare=" + this.canShare + ", answers=" + this.answers + ", created=" + this.created + ", id=" + this.id + ", ownerId=" + this.ownerId + ", question=" + this.question + ", votes=" + this.votes + ", disableUnvote=" + this.disableUnvote + ", anonymous=" + this.anonymous + ", friends=" + this.friends + ", answerId=" + this.answerId + ", answerIds=" + this.answerIds + ", embedHash=" + this.embedHash + ", photo=" + this.photo + ", authorId=" + this.authorId + ", background=" + this.background + ')';
    }

    public PollsPoll(boolean z, int i, boolean z2, boolean z3, boolean z4, boolean z5, boolean z6, boolean z7, List<PollsAnswer> answers, int i2, int i3, UserId ownerId, String question, int i4, boolean z8, Boolean bool, List<PollsFriend> list, Integer num, List<Integer> list2, String str, PollsBackground pollsBackground, Integer num2, PollsBackground pollsBackground2) {
        Intrinsics.checkNotNullParameter(answers, "answers");
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        Intrinsics.checkNotNullParameter(question, "question");
        this.multiple = z;
        this.endDate = i;
        this.closed = z2;
        this.isBoard = z3;
        this.canEdit = z4;
        this.canVote = z5;
        this.canReport = z6;
        this.canShare = z7;
        this.answers = answers;
        this.created = i2;
        this.id = i3;
        this.ownerId = ownerId;
        this.question = question;
        this.votes = i4;
        this.disableUnvote = z8;
        this.anonymous = bool;
        this.friends = list;
        this.answerId = num;
        this.answerIds = list2;
        this.embedHash = str;
        this.photo = pollsBackground;
        this.authorId = num2;
        this.background = pollsBackground2;
    }

    public /* synthetic */ PollsPoll(boolean z, int i, boolean z2, boolean z3, boolean z4, boolean z5, boolean z6, boolean z7, List list, int i2, int i3, UserId userId, String str, int i4, boolean z8, Boolean bool, List list2, Integer num, List list3, String str2, PollsBackground pollsBackground, Integer num2, PollsBackground pollsBackground2, int i5, DefaultConstructorMarker defaultConstructorMarker) {
        this(z, i, z2, z3, z4, z5, z6, z7, list, i2, i3, userId, str, i4, z8, (i5 & 32768) != 0 ? null : bool, (i5 & 65536) != 0 ? null : list2, (i5 & 131072) != 0 ? null : num, (i5 & 262144) != 0 ? null : list3, (i5 & 524288) != 0 ? null : str2, (i5 & 1048576) != 0 ? null : pollsBackground, (i5 & 2097152) != 0 ? null : num2, (i5 & 4194304) != 0 ? null : pollsBackground2);
    }

    public final boolean getMultiple() {
        return this.multiple;
    }

    public final int getEndDate() {
        return this.endDate;
    }

    public final boolean getClosed() {
        return this.closed;
    }

    public final boolean isBoard() {
        return this.isBoard;
    }

    public final boolean getCanEdit() {
        return this.canEdit;
    }

    public final boolean getCanVote() {
        return this.canVote;
    }

    public final boolean getCanReport() {
        return this.canReport;
    }

    public final boolean getCanShare() {
        return this.canShare;
    }

    public final List<PollsAnswer> getAnswers() {
        return this.answers;
    }

    public final int getCreated() {
        return this.created;
    }

    public final int getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final String getQuestion() {
        return this.question;
    }

    public final int getVotes() {
        return this.votes;
    }

    public final boolean getDisableUnvote() {
        return this.disableUnvote;
    }

    public final Boolean getAnonymous() {
        return this.anonymous;
    }

    public final List<PollsFriend> getFriends() {
        return this.friends;
    }

    public final Integer getAnswerId() {
        return this.answerId;
    }

    public final List<Integer> getAnswerIds() {
        return this.answerIds;
    }

    public final String getEmbedHash() {
        return this.embedHash;
    }

    public final PollsBackground getPhoto() {
        return this.photo;
    }

    public final Integer getAuthorId() {
        return this.authorId;
    }

    public final PollsBackground getBackground() {
        return this.background;
    }
}
