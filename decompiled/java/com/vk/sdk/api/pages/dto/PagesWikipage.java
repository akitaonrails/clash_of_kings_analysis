package com.vk.sdk.api.pages.dto;

import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PagesWikipage.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b#\n\u0002\u0010\u000b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001Be\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\u0005\u0012\u0006\u0010\t\u001a\u00020\n\u0012\u0006\u0010\u000b\u001a\u00020\n\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\u0010J\t\u0010!\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\"\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\t\u0010#\u001a\u00020\u0005HÆ\u0003J\t\u0010$\u001a\u00020\u0007HÆ\u0003J\t\u0010%\u001a\u00020\u0005HÆ\u0003J\t\u0010&\u001a\u00020\nHÆ\u0003J\t\u0010'\u001a\u00020\nHÆ\u0003J\u0010\u0010(\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0012J\u0010\u0010)\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0012J\u0010\u0010*\u001a\u0004\u0018\u00010\u0005HÆ\u0003¢\u0006\u0002\u0010\u0012Jz\u0010+\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\u00052\b\b\u0002\u0010\t\u001a\u00020\n2\b\b\u0002\u0010\u000b\u001a\u00020\n2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u0007HÆ\u0001¢\u0006\u0002\u0010,J\u0013\u0010-\u001a\u00020.2\b\u0010/\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u00100\u001a\u00020\u0005HÖ\u0001J\t\u00101\u001a\u00020\u0007HÖ\u0001R\u001a\u0010\f\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u0011\u0010\u0012R\u001a\u0010\r\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u0014\u0010\u0012R\u001a\u0010\u000e\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u0013\u001a\u0004\b\u0015\u0010\u0012R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0016\u0010\u0017R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0018\u0010\u0019R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001a\u0010\u001bR\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001c\u0010\u0017R\u0016\u0010\b\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001d\u0010\u001bR\u0016\u0010\t\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u001e\u0010\u001fR\u0016\u0010\u000b\u001a\u00020\n8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b \u0010\u001f¨\u00062"}, d2 = {"Lcom/vk/sdk/api/pages/dto/PagesWikipage;", "", "groupId", "Lcom/vk/dto/common/id/UserId;", "id", "", "title", "", "views", "whoCanEdit", "Lcom/vk/sdk/api/pages/dto/PagesPrivacySettings;", "whoCanView", "creatorId", "creatorName", "editorId", "editorName", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/String;ILcom/vk/sdk/api/pages/dto/PagesPrivacySettings;Lcom/vk/sdk/api/pages/dto/PagesPrivacySettings;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;)V", "getCreatorId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getCreatorName", "getEditorId", "getEditorName", "()Ljava/lang/String;", "getGroupId", "()Lcom/vk/dto/common/id/UserId;", "getId", "()I", "getTitle", "getViews", "getWhoCanEdit", "()Lcom/vk/sdk/api/pages/dto/PagesPrivacySettings;", "getWhoCanView", "component1", "component10", "component2", "component3", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/String;ILcom/vk/sdk/api/pages/dto/PagesPrivacySettings;Lcom/vk/sdk/api/pages/dto/PagesPrivacySettings;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/sdk/api/pages/dto/PagesWikipage;", "equals", "", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PagesWikipage {

    @SerializedName("creator_id")
    private final Integer creatorId;

    @SerializedName("creator_name")
    private final Integer creatorName;

    @SerializedName("editor_id")
    private final Integer editorId;

    @SerializedName("editor_name")
    private final String editorName;

    @SerializedName(FirebaseAnalytics.Param.GROUP_ID)
    private final UserId groupId;

    @SerializedName("id")
    private final int id;

    @SerializedName("title")
    private final String title;

    @SerializedName("views")
    private final int views;

    @SerializedName("who_can_edit")
    private final PagesPrivacySettings whoCanEdit;

    @SerializedName("who_can_view")
    private final PagesPrivacySettings whoCanView;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final UserId getGroupId() {
        return this.groupId;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final String getEditorName() {
        return this.editorName;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final int getViews() {
        return this.views;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final PagesPrivacySettings getWhoCanEdit() {
        return this.whoCanEdit;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final PagesPrivacySettings getWhoCanView() {
        return this.whoCanView;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Integer getCreatorId() {
        return this.creatorId;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final Integer getCreatorName() {
        return this.creatorName;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final Integer getEditorId() {
        return this.editorId;
    }

    public final PagesWikipage copy(UserId groupId, int id, String title, int views, PagesPrivacySettings whoCanEdit, PagesPrivacySettings whoCanView, Integer creatorId, Integer creatorName, Integer editorId, String editorName) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(whoCanEdit, "whoCanEdit");
        Intrinsics.checkNotNullParameter(whoCanView, "whoCanView");
        return new PagesWikipage(groupId, id, title, views, whoCanEdit, whoCanView, creatorId, creatorName, editorId, editorName);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PagesWikipage)) {
            return false;
        }
        PagesWikipage pagesWikipage = (PagesWikipage) other;
        return Intrinsics.areEqual(this.groupId, pagesWikipage.groupId) && this.id == pagesWikipage.id && Intrinsics.areEqual(this.title, pagesWikipage.title) && this.views == pagesWikipage.views && this.whoCanEdit == pagesWikipage.whoCanEdit && this.whoCanView == pagesWikipage.whoCanView && Intrinsics.areEqual(this.creatorId, pagesWikipage.creatorId) && Intrinsics.areEqual(this.creatorName, pagesWikipage.creatorName) && Intrinsics.areEqual(this.editorId, pagesWikipage.editorId) && Intrinsics.areEqual(this.editorName, pagesWikipage.editorName);
    }

    public int hashCode() {
        int iHashCode = ((((((((((this.groupId.hashCode() * 31) + this.id) * 31) + this.title.hashCode()) * 31) + this.views) * 31) + this.whoCanEdit.hashCode()) * 31) + this.whoCanView.hashCode()) * 31;
        Integer num = this.creatorId;
        int iHashCode2 = (iHashCode + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.creatorName;
        int iHashCode3 = (iHashCode2 + (num2 == null ? 0 : num2.hashCode())) * 31;
        Integer num3 = this.editorId;
        int iHashCode4 = (iHashCode3 + (num3 == null ? 0 : num3.hashCode())) * 31;
        String str = this.editorName;
        return iHashCode4 + (str != null ? str.hashCode() : 0);
    }

    public String toString() {
        return "PagesWikipage(groupId=" + this.groupId + ", id=" + this.id + ", title=" + this.title + ", views=" + this.views + ", whoCanEdit=" + this.whoCanEdit + ", whoCanView=" + this.whoCanView + ", creatorId=" + this.creatorId + ", creatorName=" + this.creatorName + ", editorId=" + this.editorId + ", editorName=" + this.editorName + ')';
    }

    public PagesWikipage(UserId groupId, int i, String title, int i2, PagesPrivacySettings whoCanEdit, PagesPrivacySettings whoCanView, Integer num, Integer num2, Integer num3, String str) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(whoCanEdit, "whoCanEdit");
        Intrinsics.checkNotNullParameter(whoCanView, "whoCanView");
        this.groupId = groupId;
        this.id = i;
        this.title = title;
        this.views = i2;
        this.whoCanEdit = whoCanEdit;
        this.whoCanView = whoCanView;
        this.creatorId = num;
        this.creatorName = num2;
        this.editorId = num3;
        this.editorName = str;
    }

    public /* synthetic */ PagesWikipage(UserId userId, int i, String str, int i2, PagesPrivacySettings pagesPrivacySettings, PagesPrivacySettings pagesPrivacySettings2, Integer num, Integer num2, Integer num3, String str2, int i3, DefaultConstructorMarker defaultConstructorMarker) {
        this(userId, i, str, i2, pagesPrivacySettings, pagesPrivacySettings2, (i3 & 64) != 0 ? null : num, (i3 & 128) != 0 ? null : num2, (i3 & 256) != 0 ? null : num3, (i3 & 512) != 0 ? null : str2);
    }

    public final UserId getGroupId() {
        return this.groupId;
    }

    public final int getId() {
        return this.id;
    }

    public final String getTitle() {
        return this.title;
    }

    public final int getViews() {
        return this.views;
    }

    public final PagesPrivacySettings getWhoCanEdit() {
        return this.whoCanEdit;
    }

    public final PagesPrivacySettings getWhoCanView() {
        return this.whoCanView;
    }

    public final Integer getCreatorId() {
        return this.creatorId;
    }

    public final Integer getCreatorName() {
        return this.creatorName;
    }

    public final Integer getEditorId() {
        return this.editorId;
    }

    public final String getEditorName() {
        return this.editorName;
    }
}
