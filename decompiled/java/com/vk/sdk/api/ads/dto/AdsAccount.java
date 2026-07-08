package com.vk.sdk.api.ads.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import kotlin.Metadata;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AdsAccount.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u00000\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\u000b\n\u0002\b\u0019\b\u0086\b\u0018\u00002\u00020\u0001B5\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\u0006\u0010\u0006\u001a\u00020\u0007\u0012\u0006\u0010\b\u001a\u00020\t\u0012\u0006\u0010\n\u001a\u00020\u000b\u0012\u0006\u0010\f\u001a\u00020\r¢\u0006\u0002\u0010\u000eJ\t\u0010\u001b\u001a\u00020\u0003HÆ\u0003J\t\u0010\u001c\u001a\u00020\u0005HÆ\u0003J\t\u0010\u001d\u001a\u00020\u0007HÆ\u0003J\t\u0010\u001e\u001a\u00020\tHÆ\u0003J\t\u0010\u001f\u001a\u00020\u000bHÆ\u0003J\t\u0010 \u001a\u00020\rHÆ\u0003JE\u0010!\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\b\b\u0002\u0010\u0006\u001a\u00020\u00072\b\b\u0002\u0010\b\u001a\u00020\t2\b\b\u0002\u0010\n\u001a\u00020\u000b2\b\b\u0002\u0010\f\u001a\u00020\rHÆ\u0001J\u0013\u0010\"\u001a\u00020\r2\b\u0010#\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010$\u001a\u00020\u0005HÖ\u0001J\t\u0010%\u001a\u00020\u000bHÖ\u0001R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u0010R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0011\u0010\u0012R\u0016\u0010\n\u001a\u00020\u000b8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0013\u0010\u0014R\u0016\u0010\u0006\u001a\u00020\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0015\u0010\u0016R\u0016\u0010\b\u001a\u00020\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0017\u0010\u0018R\u0016\u0010\f\u001a\u00020\r8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0019\u0010\u001a¨\u0006&"}, d2 = {"Lcom/vk/sdk/api/ads/dto/AdsAccount;", "", "accessRole", "Lcom/vk/sdk/api/ads/dto/AdsAccessRole;", "accountId", "", "accountStatus", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "accountType", "Lcom/vk/sdk/api/ads/dto/AdsAccountType;", "accountName", "", "canViewBudget", "", "(Lcom/vk/sdk/api/ads/dto/AdsAccessRole;ILcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/ads/dto/AdsAccountType;Ljava/lang/String;Z)V", "getAccessRole", "()Lcom/vk/sdk/api/ads/dto/AdsAccessRole;", "getAccountId", "()I", "getAccountName", "()Ljava/lang/String;", "getAccountStatus", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getAccountType", "()Lcom/vk/sdk/api/ads/dto/AdsAccountType;", "getCanViewBudget", "()Z", "component1", "component2", "component3", "component4", "component5", "component6", "copy", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AdsAccount {

    @SerializedName("access_role")
    private final AdsAccessRole accessRole;

    @SerializedName("account_id")
    private final int accountId;

    @SerializedName("account_name")
    private final String accountName;

    @SerializedName("account_status")
    private final BaseBoolInt accountStatus;

    @SerializedName("account_type")
    private final AdsAccountType accountType;

    @SerializedName("can_view_budget")
    private final boolean canViewBudget;

    public static /* synthetic */ AdsAccount copy$default(AdsAccount adsAccount, AdsAccessRole adsAccessRole, int i, BaseBoolInt baseBoolInt, AdsAccountType adsAccountType, String str, boolean z, int i2, Object obj) {
        if ((i2 & 1) != 0) {
            adsAccessRole = adsAccount.accessRole;
        }
        if ((i2 & 2) != 0) {
            i = adsAccount.accountId;
        }
        int i3 = i;
        if ((i2 & 4) != 0) {
            baseBoolInt = adsAccount.accountStatus;
        }
        BaseBoolInt baseBoolInt2 = baseBoolInt;
        if ((i2 & 8) != 0) {
            adsAccountType = adsAccount.accountType;
        }
        AdsAccountType adsAccountType2 = adsAccountType;
        if ((i2 & 16) != 0) {
            str = adsAccount.accountName;
        }
        String str2 = str;
        if ((i2 & 32) != 0) {
            z = adsAccount.canViewBudget;
        }
        return adsAccount.copy(adsAccessRole, i3, baseBoolInt2, adsAccountType2, str2, z);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final AdsAccessRole getAccessRole() {
        return this.accessRole;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final int getAccountId() {
        return this.accountId;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final BaseBoolInt getAccountStatus() {
        return this.accountStatus;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final AdsAccountType getAccountType() {
        return this.accountType;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final String getAccountName() {
        return this.accountName;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final boolean getCanViewBudget() {
        return this.canViewBudget;
    }

    public final AdsAccount copy(AdsAccessRole accessRole, int accountId, BaseBoolInt accountStatus, AdsAccountType accountType, String accountName, boolean canViewBudget) {
        Intrinsics.checkNotNullParameter(accessRole, "accessRole");
        Intrinsics.checkNotNullParameter(accountStatus, "accountStatus");
        Intrinsics.checkNotNullParameter(accountType, "accountType");
        Intrinsics.checkNotNullParameter(accountName, "accountName");
        return new AdsAccount(accessRole, accountId, accountStatus, accountType, accountName, canViewBudget);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AdsAccount)) {
            return false;
        }
        AdsAccount adsAccount = (AdsAccount) other;
        return this.accessRole == adsAccount.accessRole && this.accountId == adsAccount.accountId && this.accountStatus == adsAccount.accountStatus && this.accountType == adsAccount.accountType && Intrinsics.areEqual(this.accountName, adsAccount.accountName) && this.canViewBudget == adsAccount.canViewBudget;
    }

    /* JADX WARN: Multi-variable type inference failed */
    /* JADX WARN: Type inference failed for: r1v10 */
    /* JADX WARN: Type inference failed for: r1v8, types: [int] */
    /* JADX WARN: Type inference failed for: r1v9 */
    public int hashCode() {
        int iHashCode = ((((((((this.accessRole.hashCode() * 31) + this.accountId) * 31) + this.accountStatus.hashCode()) * 31) + this.accountType.hashCode()) * 31) + this.accountName.hashCode()) * 31;
        boolean z = this.canViewBudget;
        ?? r1 = z;
        if (z) {
            r1 = 1;
        }
        return iHashCode + r1;
    }

    public String toString() {
        return "AdsAccount(accessRole=" + this.accessRole + ", accountId=" + this.accountId + ", accountStatus=" + this.accountStatus + ", accountType=" + this.accountType + ", accountName=" + this.accountName + ", canViewBudget=" + this.canViewBudget + ')';
    }

    public AdsAccount(AdsAccessRole accessRole, int i, BaseBoolInt accountStatus, AdsAccountType accountType, String accountName, boolean z) {
        Intrinsics.checkNotNullParameter(accessRole, "accessRole");
        Intrinsics.checkNotNullParameter(accountStatus, "accountStatus");
        Intrinsics.checkNotNullParameter(accountType, "accountType");
        Intrinsics.checkNotNullParameter(accountName, "accountName");
        this.accessRole = accessRole;
        this.accountId = i;
        this.accountStatus = accountStatus;
        this.accountType = accountType;
        this.accountName = accountName;
        this.canViewBudget = z;
    }

    public final AdsAccessRole getAccessRole() {
        return this.accessRole;
    }

    public final int getAccountId() {
        return this.accountId;
    }

    public final BaseBoolInt getAccountStatus() {
        return this.accountStatus;
    }

    public final AdsAccountType getAccountType() {
        return this.accountType;
    }

    public final String getAccountName() {
        return this.accountName;
    }

    public final boolean getCanViewBudget() {
        return this.canViewBudget;
    }
}
