package com.vk.sdk.api.users.dto;

import com.google.gson.annotations.SerializedName;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: UsersRelative.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000&\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010\b\n\u0002\b\u0011\n\u0002\u0010\u000b\n\u0002\b\u0005\b\u0086\b\u0018\u00002\u00020\u0001:\u0001\u001dB1\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005¢\u0006\u0002\u0010\tJ\t\u0010\u0012\u001a\u00020\u0003HÆ\u0003J\u000b\u0010\u0013\u001a\u0004\u0018\u00010\u0005HÆ\u0003J\u0010\u0010\u0014\u001a\u0004\u0018\u00010\u0007HÆ\u0003¢\u0006\u0002\u0010\rJ\u000b\u0010\u0015\u001a\u0004\u0018\u00010\u0005HÆ\u0003J<\u0010\u0016\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\n\b\u0002\u0010\u0004\u001a\u0004\u0018\u00010\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\u0005HÆ\u0001¢\u0006\u0002\u0010\u0017J\u0013\u0010\u0018\u001a\u00020\u00192\b\u0010\u001a\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u001b\u001a\u00020\u0007HÖ\u0001J\t\u0010\u001c\u001a\u00020\u0005HÖ\u0001R\u0018\u0010\u0004\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\n\u0010\u000bR\u001a\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010\u000e\u001a\u0004\b\f\u0010\rR\u0018\u0010\b\u001a\u0004\u0018\u00010\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u000f\u0010\u000bR\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b\u0010\u0010\u0011¨\u0006\u001e"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersRelative;", "", "type", "Lcom/vk/sdk/api/users/dto/UsersRelative$Type;", "birthDate", "", "id", "", "name", "(Lcom/vk/sdk/api/users/dto/UsersRelative$Type;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;)V", "getBirthDate", "()Ljava/lang/String;", "getId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getName", "getType", "()Lcom/vk/sdk/api/users/dto/UsersRelative$Type;", "component1", "component2", "component3", "component4", "copy", "(Lcom/vk/sdk/api/users/dto/UsersRelative$Type;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/sdk/api/users/dto/UsersRelative;", "equals", "", "other", "hashCode", "toString", "Type", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class UsersRelative {

    @SerializedName("birth_date")
    private final String birthDate;

    @SerializedName("id")
    private final Integer id;

    @SerializedName("name")
    private final String name;

    @SerializedName("type")
    private final Type type;

    public static /* synthetic */ UsersRelative copy$default(UsersRelative usersRelative, Type type, String str, Integer num, String str2, int i, Object obj) {
        if ((i & 1) != 0) {
            type = usersRelative.type;
        }
        if ((i & 2) != 0) {
            str = usersRelative.birthDate;
        }
        if ((i & 4) != 0) {
            num = usersRelative.id;
        }
        if ((i & 8) != 0) {
            str2 = usersRelative.name;
        }
        return usersRelative.copy(type, str, num, str2);
    }

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final Type getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final String getBirthDate() {
        return this.birthDate;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final Integer getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final String getName() {
        return this.name;
    }

    public final UsersRelative copy(Type type, String birthDate, Integer id, String name) {
        Intrinsics.checkNotNullParameter(type, "type");
        return new UsersRelative(type, birthDate, id, name);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof UsersRelative)) {
            return false;
        }
        UsersRelative usersRelative = (UsersRelative) other;
        return this.type == usersRelative.type && Intrinsics.areEqual(this.birthDate, usersRelative.birthDate) && Intrinsics.areEqual(this.id, usersRelative.id) && Intrinsics.areEqual(this.name, usersRelative.name);
    }

    public int hashCode() {
        int iHashCode = this.type.hashCode() * 31;
        String str = this.birthDate;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        Integer num = this.id;
        int iHashCode3 = (iHashCode2 + (num == null ? 0 : num.hashCode())) * 31;
        String str2 = this.name;
        return iHashCode3 + (str2 != null ? str2.hashCode() : 0);
    }

    public String toString() {
        return "UsersRelative(type=" + this.type + ", birthDate=" + this.birthDate + ", id=" + this.id + ", name=" + this.name + ')';
    }

    public UsersRelative(Type type, String str, Integer num, String str2) {
        Intrinsics.checkNotNullParameter(type, "type");
        this.type = type;
        this.birthDate = str;
        this.id = num;
        this.name = str2;
    }

    public /* synthetic */ UsersRelative(Type type, String str, Integer num, String str2, int i, DefaultConstructorMarker defaultConstructorMarker) {
        this(type, (i & 2) != 0 ? null : str, (i & 4) != 0 ? null : num, (i & 8) != 0 ? null : str2);
    }

    public final Type getType() {
        return this.type;
    }

    public final String getBirthDate() {
        return this.birthDate;
    }

    public final Integer getId() {
        return this.id;
    }

    public final String getName() {
        return this.name;
    }

    /* JADX INFO: compiled from: UsersRelative.kt */
    @Metadata(d1 = {"\u0000\u0012\n\u0002\u0018\u0002\n\u0002\u0010\u0010\n\u0000\n\u0002\u0010\u000e\n\u0002\b\t\b\u0086\u0001\u0018\u00002\b\u0012\u0004\u0012\u00020\u00000\u0001B\u000f\b\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003¢\u0006\u0002\u0010\u0004R\u0011\u0010\u0002\u001a\u00020\u0003¢\u0006\b\n\u0000\u001a\u0004\b\u0005\u0010\u0006j\u0002\b\u0007j\u0002\b\bj\u0002\b\tj\u0002\b\nj\u0002\b\u000b¨\u0006\f"}, d2 = {"Lcom/vk/sdk/api/users/dto/UsersRelative$Type;", "", "value", "", "(Ljava/lang/String;ILjava/lang/String;)V", "getValue", "()Ljava/lang/String;", "PARENT", "CHILD", "GRANDPARENT", "GRANDCHILD", "SIBLING", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    public enum Type {
        PARENT("parent"),
        CHILD("child"),
        GRANDPARENT("grandparent"),
        GRANDCHILD("grandchild"),
        SIBLING("sibling");

        private final String value;

        Type(String str) {
            this.value = str;
        }

        public final String getValue() {
            return this.value;
        }
    }
}
