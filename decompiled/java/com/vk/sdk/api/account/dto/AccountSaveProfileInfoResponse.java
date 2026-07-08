package com.vk.sdk.api.account.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: AccountSaveProfileInfoResponse.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000,\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\b\u0086\b\u0018\u00002\u00020\u0001B\u001d\u0012\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\u0006J\u000b\u0010\u000b\u001a\u0004\u0018\u00010\u0003HÆ\u0003J\u000b\u0010\f\u001a\u0004\u0018\u00010\u0005HÆ\u0003J!\u0010\r\u001a\u00020\u00002\n\b\u0002\u0010\u0002\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005HÆ\u0001J\u0013\u0010\u000e\u001a\u00020\u000f2\b\u0010\u0010\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u0011\u001a\u00020\u0012HÖ\u0001J\t\u0010\u0013\u001a\u00020\u0014HÖ\u0001R\u0018\u0010\u0002\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0007\u0010\bR\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\t\u0010\n¨\u0006\u0015"}, d2 = {"Lcom/vk/sdk/api/account/dto/AccountSaveProfileInfoResponse;", "", "changed", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "nameRequest", "Lcom/vk/sdk/api/account/dto/AccountNameRequest;", "(Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/account/dto/AccountNameRequest;)V", "getChanged", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getNameRequest", "()Lcom/vk/sdk/api/account/dto/AccountNameRequest;", "component1", "component2", "copy", "equals", "", "other", "hashCode", "", "toString", "", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class AccountSaveProfileInfoResponse {

    @SerializedName("changed")
    private final BaseBoolInt changed;

    @SerializedName("name_request")
    private final AccountNameRequest nameRequest;

    /* JADX WARN: Multi-variable type inference failed */
    public AccountSaveProfileInfoResponse() {
        this(null, 0 == true ? 1 : 0, 3, 0 == true ? 1 : 0);
    }

    public static /* synthetic */ AccountSaveProfileInfoResponse copy$default(AccountSaveProfileInfoResponse accountSaveProfileInfoResponse, BaseBoolInt baseBoolInt, AccountNameRequest accountNameRequest, int i, Object obj) {
        if ((i & 1) != 0) {
            baseBoolInt = accountSaveProfileInfoResponse.changed;
        }
        if ((i & 2) != 0) {
            accountNameRequest = accountSaveProfileInfoResponse.nameRequest;
        }
        return accountSaveProfileInfoResponse.copy(baseBoolInt, accountNameRequest);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final BaseBoolInt getChanged() {
        return this.changed;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final AccountNameRequest getNameRequest() {
        return this.nameRequest;
    }

    public final AccountSaveProfileInfoResponse copy(BaseBoolInt changed, AccountNameRequest nameRequest) {
        return new AccountSaveProfileInfoResponse(changed, nameRequest);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof AccountSaveProfileInfoResponse)) {
            return false;
        }
        AccountSaveProfileInfoResponse accountSaveProfileInfoResponse = (AccountSaveProfileInfoResponse) other;
        return this.changed == accountSaveProfileInfoResponse.changed && Intrinsics.areEqual(this.nameRequest, accountSaveProfileInfoResponse.nameRequest);
    }

    public int hashCode() {
        BaseBoolInt baseBoolInt = this.changed;
        int iHashCode = (baseBoolInt == null ? 0 : baseBoolInt.hashCode()) * 31;
        AccountNameRequest accountNameRequest = this.nameRequest;
        return iHashCode + (accountNameRequest != null ? accountNameRequest.hashCode() : 0);
    }

    public String toString() {
        return "AccountSaveProfileInfoResponse(changed=" + this.changed + ", nameRequest=" + this.nameRequest + ')';
    }

    public AccountSaveProfileInfoResponse(BaseBoolInt baseBoolInt, AccountNameRequest accountNameRequest) {
        this.changed = baseBoolInt;
        this.nameRequest = accountNameRequest;
    }

    public /* synthetic */ AccountSaveProfileInfoResponse(BaseBoolInt baseBoolInt, AccountNameRequest accountNameRequest, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this((i & 1) != 0 ? null : baseBoolInt, (i & 2) != 0 ? null : accountNameRequest);
    }

    public final BaseBoolInt getChanged() {
        return this.changed;
    }

    public final AccountNameRequest getNameRequest() {
        return this.nameRequest;
    }
}
