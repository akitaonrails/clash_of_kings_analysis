package com.vk.sdk.api.photos.dto;

import com.amazonaws.auth.policy.internal.JsonDocumentFields;
import com.facebook.internal.AnalyticsEvents;
import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: PhotosTagsSuggestionItemButton.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000.\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\f\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0004\b\u0086\b\u0018\u00002\u00020\u0001:\u0002\u0019\u001aB)\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\bJ\u000b\u0010\u000f\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\u0010\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u000b\u0010\u0011\u001a\u0004\u0018\u00010\u0007HÆ\u0003J-\u0010\u0012\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007HÆ\u0001J\u0013\u0010\u0013\u001a\u00020\u00142\b\u0010\u0015\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0016\u001a\u00020\u0017HÖ\u0001J\t\u0010\u0018\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\nR\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000b\u0010\fR\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\r\u0010\u000e¨\u0006\u001b"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton;", "", "title", "", "action", "Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Action;", AnalyticsEvents.PARAMETER_LIKE_VIEW_STYLE, "Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Style;", "(Ljava/lang/String;Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Action;Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Style;)V", "getAction", "()Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Action;", "getStyle", "()Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Style;", "getTitle", "()Ljava/lang/String;", "component1", "component2", "component3", "copy", "equals", "", "other", "hashCode", "", "toString", JsonDocumentFields.ACTION, "Style", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class PhotosTagsSuggestionItemButton {

    @SerializedName("action")
    private final Action action;

    @SerializedName(AnalyticsEvents.PARAMETER_LIKE_VIEW_STYLE)
    private final Style style;

    @SerializedName("title")
    private final String title;

    public PhotosTagsSuggestionItemButton() {
        this(null, null, null, 7, null);
    }

    public static /* synthetic */ PhotosTagsSuggestionItemButton copy$default(PhotosTagsSuggestionItemButton photosTagsSuggestionItemButton, String str, Action action, Style style, int i, Object obj) {
        if ((i & 1) != 0) {
            str = photosTagsSuggestionItemButton.title;
        }
        if ((i & 2) != 0) {
            action = photosTagsSuggestionItemButton.action;
        }
        if ((i & 4) != 0) {
            style = photosTagsSuggestionItemButton.style;
        }
        return photosTagsSuggestionItemButton.copy(str, action, style);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getTitle() {
        return this.title;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final Action getAction() {
        return this.action;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Style getStyle() {
        return this.style;
    }

    public final PhotosTagsSuggestionItemButton copy(String title, Action action, Style style) {
        return new PhotosTagsSuggestionItemButton(title, action, style);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof PhotosTagsSuggestionItemButton)) {
            return false;
        }
        PhotosTagsSuggestionItemButton photosTagsSuggestionItemButton = (PhotosTagsSuggestionItemButton) other;
        return Intrinsics.areEqual(this.title, photosTagsSuggestionItemButton.title) && this.action == photosTagsSuggestionItemButton.action && this.style == photosTagsSuggestionItemButton.style;
    }

    public int hashCode() {
        String str = this.title;
        int iHashCode = (str == null ? 0 : str.hashCode()) * 31;
        Action action = this.action;
        int iHashCode2 = (iHashCode + (action == null ? 0 : action.hashCode())) * 31;
        Style style = this.style;
        return iHashCode2 + (style != null ? style.hashCode() : 0);
    }

    public String toString() {
        return "PhotosTagsSuggestionItemButton(title=" + this.title + ", action=" + this.action + ", style=" + this.style + ')';
    }

    public PhotosTagsSuggestionItemButton(String str, Action action, Style style) {
        this.title = str;
        this.action = action;
        this.style = style;
    }

    public /* synthetic */ PhotosTagsSuggestionItemButton(String str, Action action, Style style, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str, (i & 2) != 0 ? null : action, (i & 4) != 0 ? null : style);
    }

    public final String getTitle() {
        return this.title;
    }

    public final Action getAction() {
        return this.action;
    }

    public final Style getStyle() {
        return this.style;
    }

    /* JADX INFO: compiled from: PhotosTagsSuggestionItemButton.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0007\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\t¨\u0006\n"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Action;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "CONFIRM", "DECLINE", "SHOW_TAGS", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Action {
        CONFIRM("confirm"),
        DECLINE("decline"),
        SHOW_TAGS("show_tags");

        private final String value;

        Action(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }

    /* JADX INFO: compiled from: PhotosTagsSuggestionItemButton.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0006\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\b¨\u0006\t"}, d2 = {"Lcom/vk/sdk/api/photos/dto/PhotosTagsSuggestionItemButton$Style;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "PRIMARY", "SECONDARY", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Style {
        PRIMARY("primary"),
        SECONDARY("secondary");

        private final String value;

        Style(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
