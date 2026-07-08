package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsParagraphs.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\"\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0006\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\b\u0086\b\u0018\u00002\u00020\u0001B\u0011\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003¢\u0006\u0002\u0010\u0004J\u000b\u0010\u0007\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u0015\u0010\b\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003HÆ\u0001J\u0013\u0010\t\u001a\u00020\n2\b\u0010\u000b\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\f\u001a\u00020\rHÖ\u0001J\t\u0010\u000e\u001a\u00020\u0003HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006¨\u0006\u000f"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsParagraphs;", "", "paragraph", "", "(Ljava/lang/String;)V", "getParagraph", "()Ljava/lang/String;", "component1", "copy", "equals", "", "other", "hashCode", "", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsParagraphs {

    @SerializedName("paragraph")
    private final String paragraph;

    /* JADX WARN: Multi-variable type inference failed */
    public AdsParagraphs() {
        this(null, 1, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ AdsParagraphs copy$default(AdsParagraphs adsParagraphs, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            str = adsParagraphs.paragraph;
        }
        return adsParagraphs.copy(str);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final String getParagraph() {
        return this.paragraph;
    }

    public final AdsParagraphs copy(String paragraph) {
        return new AdsParagraphs(paragraph);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        return (other instanceof AdsParagraphs) && Intrinsics.areEqual(this.paragraph, ((AdsParagraphs) other).paragraph);
    }

    public int hashCode() {
        String str = this.paragraph;
        if (str == null) {
            return 0;
        }
        return str.hashCode();
    }

    public String toString() {
        return "AdsParagraphs(paragraph=" + this.paragraph + ')';
    }

    public AdsParagraphs(String str) {
        this.paragraph = str;
    }

    public /* synthetic */ AdsParagraphs(String str, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : str);
    }

    public final String getParagraph() {
        return this.paragraph;
    }
}
