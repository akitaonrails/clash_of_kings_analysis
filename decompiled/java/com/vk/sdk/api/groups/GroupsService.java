package com.vk.sdk.api.groups;

import com.facebook.GraphRequest;
import com.facebook.appevents.integrity.IntegrityManager;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.addresses.dto.AddressesFields;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.base.dto.BaseUserGroupFields;
import com.vk.sdk.api.groups.dto.GroupsAddAddressWorkInfoStatus;
import com.vk.sdk.api.groups.dto.GroupsAddCallbackServerResponse;
import com.vk.sdk.api.groups.dto.GroupsAddress;
import com.vk.sdk.api.groups.dto.GroupsCallbackSettings;
import com.vk.sdk.api.groups.dto.GroupsCreateSubtype;
import com.vk.sdk.api.groups.dto.GroupsCreateType;
import com.vk.sdk.api.groups.dto.GroupsEditAddressWorkInfoStatus;
import com.vk.sdk.api.groups.dto.GroupsEditAgeLimits;
import com.vk.sdk.api.groups.dto.GroupsFields;
import com.vk.sdk.api.groups.dto.GroupsFilter;
import com.vk.sdk.api.groups.dto.GroupsGetAddressesResponse;
import com.vk.sdk.api.groups.dto.GroupsGetBannedResponse;
import com.vk.sdk.api.groups.dto.GroupsGetCallbackConfirmationCodeResponse;
import com.vk.sdk.api.groups.dto.GroupsGetCallbackServersResponse;
import com.vk.sdk.api.groups.dto.GroupsGetCatalogInfoExtendedResponse;
import com.vk.sdk.api.groups.dto.GroupsGetCatalogInfoResponse;
import com.vk.sdk.api.groups.dto.GroupsGetCatalogResponse;
import com.vk.sdk.api.groups.dto.GroupsGetInvitedUsersNameCase;
import com.vk.sdk.api.groups.dto.GroupsGetInvitedUsersResponse;
import com.vk.sdk.api.groups.dto.GroupsGetInvitesExtendedResponse;
import com.vk.sdk.api.groups.dto.GroupsGetInvitesResponse;
import com.vk.sdk.api.groups.dto.GroupsGetMembersFieldsResponse;
import com.vk.sdk.api.groups.dto.GroupsGetMembersFilter;
import com.vk.sdk.api.groups.dto.GroupsGetMembersSort;
import com.vk.sdk.api.groups.dto.GroupsGetObjectExtendedResponse;
import com.vk.sdk.api.groups.dto.GroupsGetRequestsFieldsResponse;
import com.vk.sdk.api.groups.dto.GroupsGetResponse;
import com.vk.sdk.api.groups.dto.GroupsGetSettingsResponse;
import com.vk.sdk.api.groups.dto.GroupsGetTokenPermissionsResponse;
import com.vk.sdk.api.groups.dto.GroupsGroup;
import com.vk.sdk.api.groups.dto.GroupsGroupFull;
import com.vk.sdk.api.groups.dto.GroupsGroupTag;
import com.vk.sdk.api.groups.dto.GroupsLinksItem;
import com.vk.sdk.api.groups.dto.GroupsLongPollServer;
import com.vk.sdk.api.groups.dto.GroupsLongPollSettings;
import com.vk.sdk.api.groups.dto.GroupsSearchResponse;
import com.vk.sdk.api.groups.dto.GroupsSearchSort;
import com.vk.sdk.api.groups.dto.GroupsSearchType;
import com.vk.sdk.api.groups.dto.GroupsTagAddTagColor;
import com.vk.sdk.api.groups.dto.GroupsTagBindAct;
import com.vk.sdk.api.groups.dto.GroupsToggleMarketState;
import com.vk.sdk.api.users.dto.UsersFields;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.Unit;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.Intrinsics;
import org.apache.http.cookie.ClientCookie;
import sfs2x.client.requests.mmo.SetUserPositionRequest;

/* JADX INFO: compiled from: GroupsService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000\u0086\u0003\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0002\b\u0002\n\u0002\u0010\b\n\u0002\b\u0002\n\u0002\u0010\u0007\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\"\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010 \n\u0002\b\r\n\u0002\u0018\u0002\n\u0002\b\f\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\t\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\bE\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0004\n\u0002\u0018\u0002\n\u0002\b\u0003\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J\u0091\u0001\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\n\u001a\u00020\t2\u0006\u0010\u000b\u001a\u00020\f2\u0006\u0010\r\u001a\u00020\f2\u0006\u0010\u000e\u001a\u00020\u000f2\u0006\u0010\u0010\u001a\u00020\u000f2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\u00152\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010\u0019J0\u0010\u001a\u001a\b\u0012\u0004\u0012\u00020\u001b0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\u001c\u001a\u00020\t2\u0006\u0010\b\u001a\u00020\t2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\tJ(\u0010\u001e\u001a\b\u0012\u0004\u0012\u00020\u001f0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010 \u001a\u00020\t2\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\tJ\u001c\u0010\"\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010$\u001a\u00020\u0007JU\u0010%\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010'\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010+JU\u0010,\u001a\b\u0012\u0004\u0012\u00020-0\u00042\u0006\u0010\b\u001a\u00020\t2\n\b\u0002\u0010.\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010/\u001a\u0004\u0018\u0001002\n\b\u0002\u00101\u001a\u0004\u0018\u00010\f2\n\b\u0002\u00102\u001a\u0004\u0018\u00010\f2\n\b\u0002\u00103\u001a\u0004\u0018\u000104¢\u0006\u0002\u00105J\u001c\u00106\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u00107\u001a\u00020\fJ\u001c\u00108\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u00109\u001a\u00020\fJ\u001c\u0010:\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010;\u001a\u00020\fJ\u0014\u0010<\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u0007J»\u0004\u0010=\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010.\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010>\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010?\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010@\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010A\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010B\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010C\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010D\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010E\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010F\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00101\u001a\u0004\u0018\u00010\f2\n\b\u0002\u00102\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010G\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010H\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010I\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010J\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010K\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010L\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010M\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010N\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010O\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010P\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010Q\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010R\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010S\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010T\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010U\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010V\u001a\u0004\u0018\u00010W2\n\b\u0002\u0010X\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010Y\u001a\u0004\u0018\u00010\u00182\u0010\b\u0002\u0010Z\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010[2\u0010\b\u0002\u0010\\\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010[2\n\b\u0002\u0010]\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010^\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010_\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010`\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010a\u001a\u0004\u0018\u00010\u00182\u0010\b\u0002\u0010b\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010[2\n\b\u0002\u0010c\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010d\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010e\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010f\u001a\u0004\u0018\u00010\f¢\u0006\u0002\u0010gJ±\u0001\u0010h\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u00107\u001a\u00020\f2\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010i2\n\b\u0002\u0010\u0016\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0018¢\u0006\u0002\u0010jJ8\u0010k\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u00109\u001a\u00020\f2\u0006\u0010\u001c\u001a\u00020\t2\u0006\u0010\b\u001a\u00020\t2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\tJ(\u0010l\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010;\u001a\u00020\f2\n\b\u0002\u0010!\u001a\u0004\u0018\u00010\tJ]\u0010m\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010$\u001a\u00020\u00072\n\b\u0002\u0010n\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010o\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010p\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010q\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010r\u001a\u0004\u0018\u00010\t¢\u0006\u0002\u0010sJ\u0014\u0010t\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u0007JY\u0010u\u001a\b\u0012\u0004\u0012\u00020v0\u00042\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010w\u001a\n\u0012\u0004\u0012\u00020x\u0018\u00010[2\u0010\b\u0002\u0010y\u001a\n\u0012\u0004\u0012\u00020z\u0018\u00010[2\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f¢\u0006\u0002\u0010}Jp\u0010~\u001a\b\u0012\u0004\u0012\u00020\u007f0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0011\b\u0002\u0010\u0080\u0001\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010[2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u000f2\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f2\u0011\b\u0002\u0010y\u001a\u000b\u0012\u0005\u0012\u00030\u0081\u0001\u0018\u00010[¢\u0006\u0003\u0010\u0082\u0001JS\u0010\u0083\u0001\u001a\t\u0012\u0005\u0012\u00030\u0084\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f2\u0011\b\u0002\u0010y\u001a\u000b\u0012\u0005\u0012\u00030\u0085\u0001\u0018\u00010[2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u0007¢\u0006\u0003\u0010\u0086\u0001JE\u0010\u0087\u0001\u001a\u000f\u0012\u000b\u0012\t\u0012\u0005\u0012\u00030\u0088\u00010[0\u00042\u0011\b\u0002\u0010\u0089\u0001\u001a\n\u0012\u0004\u0012\u00020\t\u0018\u00010[2\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010y\u001a\n\u0012\u0004\u0012\u00020z\u0018\u00010[J\u0016\u0010\u008a\u0001\u001a\t\u0012\u0005\u0012\u00030\u008b\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u0007J)\u0010\u008c\u0001\u001a\t\u0012\u0005\u0012\u00030\u008d\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0011\b\u0002\u0010\u008e\u0001\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010[J(\u0010\u008f\u0001\u001a\t\u0012\u0005\u0012\u00030\u0090\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u00109\u001a\u0004\u0018\u00010\f¢\u0006\u0003\u0010\u0091\u0001J.\u0010\u0092\u0001\u001a\t\u0012\u0005\u0012\u00030\u0093\u00010\u00042\u000b\b\u0002\u0010\u0094\u0001\u001a\u0004\u0018\u00010\f2\u000b\b\u0002\u0010\u0095\u0001\u001a\u0004\u0018\u00010\f¢\u0006\u0003\u0010\u0096\u0001J!\u0010\u0097\u0001\u001a\t\u0012\u0005\u0012\u00030\u0098\u00010\u00042\u000b\b\u0002\u0010\u0099\u0001\u001a\u0004\u0018\u00010\u0018¢\u0006\u0003\u0010\u009a\u0001J!\u0010\u009b\u0001\u001a\t\u0012\u0005\u0012\u00030\u009c\u00010\u00042\u000b\b\u0002\u0010\u0099\u0001\u001a\u0004\u0018\u00010\u0018¢\u0006\u0003\u0010\u009a\u0001J[\u0010\u009d\u0001\u001a\t\u0012\u0005\u0012\u00030\u009e\u00010\u00042\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010w\u001a\n\u0012\u0004\u0012\u00020x\u0018\u00010[2\u0010\b\u0002\u0010y\u001a\n\u0012\u0004\u0012\u00020z\u0018\u00010[2\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f¢\u0006\u0002\u0010}JU\u0010\u009f\u0001\u001a\t\u0012\u0005\u0012\u00030 \u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f2\u0011\b\u0002\u0010y\u001a\u000b\u0012\u0005\u0012\u00030¡\u0001\u0018\u00010[2\f\b\u0002\u0010¢\u0001\u001a\u0005\u0018\u00010£\u0001¢\u0006\u0003\u0010¤\u0001J,\u0010¥\u0001\u001a\t\u0012\u0005\u0012\u00030¦\u00010\u00042\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f¢\u0006\u0003\u0010\u0096\u0001J,\u0010§\u0001\u001a\t\u0012\u0005\u0012\u00030¨\u00010\u00042\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f¢\u0006\u0003\u0010\u0096\u0001J\u0016\u0010©\u0001\u001a\t\u0012\u0005\u0012\u00030ª\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u0007J\u0016\u0010«\u0001\u001a\t\u0012\u0005\u0012\u00030¬\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u0007Jf\u0010\u00ad\u0001\u001a\t\u0012\u0005\u0012\u00030®\u00010\u00042\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\t2\f\b\u0002\u0010¯\u0001\u001a\u0005\u0018\u00010°\u00012\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f2\u0011\b\u0002\u0010y\u001a\u000b\u0012\u0005\u0012\u00030¡\u0001\u0018\u00010[2\u000b\b\u0002\u0010w\u001a\u0005\u0018\u00010±\u0001¢\u0006\u0003\u0010²\u0001J\u0016\u0010³\u0001\u001a\t\u0012\u0005\u0012\u00030´\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u0007JG\u0010µ\u0001\u001a\t\u0012\u0005\u0012\u00030¶\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f2\u0011\b\u0002\u0010y\u001a\u000b\u0012\u0005\u0012\u00030¡\u0001\u0018\u00010[¢\u0006\u0003\u0010·\u0001J\u0016\u0010¸\u0001\u001a\t\u0012\u0005\u0012\u00030¹\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u0007J\u001c\u0010º\u0001\u001a\u000f\u0012\u000b\u0012\t\u0012\u0005\u0012\u00030»\u00010[0\u00042\u0006\u0010\u0006\u001a\u00020\u0007J\u000e\u0010¼\u0001\u001a\t\u0012\u0005\u0012\u00030½\u00010\u0004J\u001d\u0010¾\u0001\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010$\u001a\u00020\u0007J5\u0010¿\u0001\u001a\t\u0012\u0005\u0012\u00030À\u00010\u00042\u0006\u0010\u0006\u001a\u00020\t2\n\b\u0002\u0010$\u001a\u0004\u0018\u00010\u00072\u0011\b\u0002\u0010Á\u0001\u001a\n\u0012\u0004\u0012\u00020\f\u0018\u00010[J&\u0010Â\u0001\u001a\b\u0012\u0004\u0012\u00020#0\u00042\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\u000b\b\u0002\u0010Ã\u0001\u001a\u0004\u0018\u00010\tJ\u0015\u0010Ä\u0001\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u0007J\u001d\u0010Å\u0001\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010$\u001a\u00020\u0007J0\u0010Æ\u0001\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010;\u001a\u00020\f2\u000b\b\u0002\u0010Ç\u0001\u001a\u0004\u0018\u00010\f¢\u0006\u0003\u0010È\u0001J\u0081\u0001\u0010É\u0001\u001a\t\u0012\u0005\u0012\u00030Ê\u00010\u00042\u0007\u0010Ë\u0001\u001a\u00020\t2\u000b\b\u0002\u0010/\u001a\u0005\u0018\u00010Ì\u00012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010\r\u001a\u0004\u0018\u00010\f2\u000b\b\u0002\u0010Í\u0001\u001a\u0004\u0018\u00010\u00182\n\b\u0002\u0010X\u001a\u0004\u0018\u00010\u00182\f\b\u0002\u0010¯\u0001\u001a\u0005\u0018\u00010Î\u00012\n\b\u0002\u0010{\u001a\u0004\u0018\u00010\f2\n\b\u0002\u0010|\u001a\u0004\u0018\u00010\f¢\u0006\u0003\u0010Ï\u0001JØ\u0005\u0010Ð\u0001\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u00109\u001a\u0004\u0018\u00010\f2\u000b\b\u0002\u0010Ñ\u0001\u001a\u0004\u0018\u00010\t2\u000b\b\u0002\u0010Ò\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ó\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ô\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Õ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ö\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010×\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ø\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ù\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ú\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Û\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ü\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ý\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Þ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ß\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010à\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010á\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010â\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ã\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ä\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010å\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010æ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ç\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010è\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010é\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ê\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ë\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ì\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010í\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010î\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ï\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ð\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ñ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ò\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ó\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ô\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010õ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ö\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010÷\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ø\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ù\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ú\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010û\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ü\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ý\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010þ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ÿ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0080\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0081\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0082\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0083\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0084\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0085\u0002\u001a\u0004\u0018\u00010\u0018¢\u0006\u0003\u0010\u0086\u0002J²\u0005\u0010\u0087\u0002\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u000b\b\u0002\u0010\u0088\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ñ\u0001\u001a\u0004\u0018\u00010\t2\u000b\b\u0002\u0010Ò\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ó\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ô\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ö\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Õ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010×\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ø\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ù\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ú\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Û\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ü\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Ý\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010Þ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ß\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010à\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010á\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010â\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ã\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ä\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010å\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010æ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ç\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010è\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010é\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ê\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ë\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ì\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010í\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010î\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ï\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ð\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ó\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ô\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010õ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ö\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010÷\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ø\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ù\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ú\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ü\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ý\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010þ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010ÿ\u0001\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0080\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0081\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0082\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0083\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0084\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u0085\u0002\u001a\u0004\u0018\u00010\u0018¢\u0006\u0003\u0010\u0089\u0002JN\u0010\u008a\u0002\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010S\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u008b\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u008c\u0002\u001a\u0004\u0018\u00010\u00182\u000b\b\u0002\u0010\u008d\u0002\u001a\u0004\u0018\u00010\u0018¢\u0006\u0003\u0010\u008e\u0002J+\u0010\u008f\u0002\u001a\t\u0012\u0005\u0012\u00030À\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010$\u001a\u00020\u00072\u000b\b\u0002\u0010\u0090\u0002\u001a\u0004\u0018\u00010\tJ-\u0010\u0091\u0002\u001a\t\u0012\u0005\u0012\u00030À\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0007\u0010\u0092\u0002\u001a\u00020\t2\f\b\u0002\u0010\u0093\u0002\u001a\u0005\u0018\u00010\u0094\u0002J1\u0010\u0095\u0002\u001a\t\u0012\u0005\u0012\u00030À\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0007\u0010\u0096\u0002\u001a\u00020\f2\u0006\u0010$\u001a\u00020\u00072\b\u0010\u0097\u0002\u001a\u00030\u0098\u0002J\u001f\u0010\u0099\u0002\u001a\t\u0012\u0005\u0012\u00030À\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0007\u0010\u0096\u0002\u001a\u00020\fJ(\u0010\u009a\u0002\u001a\t\u0012\u0005\u0012\u00030À\u00010\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0007\u0010\u0096\u0002\u001a\u00020\f2\u0007\u0010\u0092\u0002\u001a\u00020\tJ,\u0010\u009b\u0002\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\b\u0010\u009c\u0002\u001a\u00030\u009d\u00022\u000b\b\u0002\u0010\u009e\u0002\u001a\u0004\u0018\u00010\tJ!\u0010\u009f\u0002\u001a\b\u0012\u0004\u0012\u00020#0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u0007¨\u0006 \u0002"}, d2 = {"Lcom/vk/sdk/api/groups/GroupsService;", "", "()V", "groupsAddAddress", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/groups/dto/GroupsAddress;", "groupId", "Lcom/vk/dto/common/id/UserId;", "title", "", IntegrityManager.INTEGRITY_TYPE_ADDRESS, "countryId", "", "cityId", "latitude", "", "longitude", "additionalAddress", "metroId", "phone", "workInfoStatus", "Lcom/vk/sdk/api/groups/dto/GroupsAddAddressWorkInfoStatus;", "timetable", "isMainAddress", "", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/String;IIFFLjava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsAddAddressWorkInfoStatus;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsAddCallbackServer", "Lcom/vk/sdk/api/groups/dto/GroupsAddCallbackServerResponse;", "url", "secretKey", "groupsAddLink", "Lcom/vk/sdk/api/groups/dto/GroupsLinksItem;", "link", "text", "groupsApproveRequest", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "userId", "groupsBan", "ownerId", "endDate", "reason", ClientCookie.COMMENT_ATTR, "commentVisible", "(Lcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsCreate", "Lcom/vk/sdk/api/groups/dto/GroupsGroup;", "description", "type", "Lcom/vk/sdk/api/groups/dto/GroupsCreateType;", "publicCategory", "publicSubcategory", "subtype", "Lcom/vk/sdk/api/groups/dto/GroupsCreateSubtype;", "(Ljava/lang/String;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsCreateType;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/groups/dto/GroupsCreateSubtype;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsDeleteAddress", "addressId", "groupsDeleteCallbackServer", "serverId", "groupsDeleteLink", "linkId", "groupsDisableOnline", "groupsEdit", "screenName", "access", "website", "subject", "email", "rss", "eventStartDate", "eventFinishDate", "eventGroupId", "publicDate", "wall", "topics", "photos", "video", "audio", "links", "events", "places", "contacts", "docs", "wiki", "messages", "articles", "addresses", "ageLimits", "Lcom/vk/sdk/api/groups/dto/GroupsEditAgeLimits;", "market", "marketComments", "marketCountry", "", "marketCity", "marketCurrency", "marketContact", "marketWiki", "obsceneFilter", "obsceneStopwords", "obsceneWords", "mainSection", "secondarySection", "country", "city", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/groups/dto/GroupsEditAgeLimits;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/util/List;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsEditAddress", "Lcom/vk/sdk/api/groups/dto/GroupsEditAddressWorkInfoStatus;", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsEditAddressWorkInfoStatus;Ljava/lang/String;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsEditCallbackServer", "groupsEditLink", "groupsEditManager", "role", "isContact", "contactPosition", "contactPhone", "contactEmail", "(Lcom/vk/dto/common/id/UserId;Lcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsEnableOnline", "groupsGet", "Lcom/vk/sdk/api/groups/dto/GroupsGetResponse;", "filter", "Lcom/vk/sdk/api/groups/dto/GroupsFilter;", GraphRequest.FIELDS_PARAM, "Lcom/vk/sdk/api/groups/dto/GroupsFields;", "offset", "count", "(Lcom/vk/dto/common/id/UserId;Ljava/util/List;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetAddresses", "Lcom/vk/sdk/api/groups/dto/GroupsGetAddressesResponse;", "addressIds", "Lcom/vk/sdk/api/addresses/dto/AddressesFields;", "(Lcom/vk/dto/common/id/UserId;Ljava/util/List;Ljava/lang/Float;Ljava/lang/Float;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetBanned", "Lcom/vk/sdk/api/groups/dto/GroupsGetBannedResponse;", "Lcom/vk/sdk/api/base/dto/BaseUserGroupFields;", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/dto/common/id/UserId;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetById", "Lcom/vk/sdk/api/groups/dto/GroupsGroupFull;", "groupIds", "groupsGetCallbackConfirmationCode", "Lcom/vk/sdk/api/groups/dto/GroupsGetCallbackConfirmationCodeResponse;", "groupsGetCallbackServers", "Lcom/vk/sdk/api/groups/dto/GroupsGetCallbackServersResponse;", "serverIds", "groupsGetCallbackSettings", "Lcom/vk/sdk/api/groups/dto/GroupsCallbackSettings;", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetCatalog", "Lcom/vk/sdk/api/groups/dto/GroupsGetCatalogResponse;", "categoryId", "subcategoryId", "(Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetCatalogInfo", "Lcom/vk/sdk/api/groups/dto/GroupsGetCatalogInfoResponse;", "subcategories", "(Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetCatalogInfoExtended", "Lcom/vk/sdk/api/groups/dto/GroupsGetCatalogInfoExtendedResponse;", "groupsGetExtended", "Lcom/vk/sdk/api/groups/dto/GroupsGetObjectExtendedResponse;", "groupsGetInvitedUsers", "Lcom/vk/sdk/api/groups/dto/GroupsGetInvitedUsersResponse;", "Lcom/vk/sdk/api/users/dto/UsersFields;", "nameCase", "Lcom/vk/sdk/api/groups/dto/GroupsGetInvitedUsersNameCase;", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGetInvitedUsersNameCase;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetInvites", "Lcom/vk/sdk/api/groups/dto/GroupsGetInvitesResponse;", "groupsGetInvitesExtended", "Lcom/vk/sdk/api/groups/dto/GroupsGetInvitesExtendedResponse;", "groupsGetLongPollServer", "Lcom/vk/sdk/api/groups/dto/GroupsLongPollServer;", "groupsGetLongPollSettings", "Lcom/vk/sdk/api/groups/dto/GroupsLongPollSettings;", "groupsGetMembers", "Lcom/vk/sdk/api/groups/dto/GroupsGetMembersFieldsResponse;", "sort", "Lcom/vk/sdk/api/groups/dto/GroupsGetMembersSort;", "Lcom/vk/sdk/api/groups/dto/GroupsGetMembersFilter;", "(Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsGetMembersSort;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;Lcom/vk/sdk/api/groups/dto/GroupsGetMembersFilter;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetOnlineStatus", "", "groupsGetRequests", "Lcom/vk/sdk/api/groups/dto/GroupsGetRequestsFieldsResponse;", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsGetSettings", "Lcom/vk/sdk/api/groups/dto/GroupsGetSettingsResponse;", "groupsGetTagList", "Lcom/vk/sdk/api/groups/dto/GroupsGroupTag;", "groupsGetTokenPermissions", "Lcom/vk/sdk/api/groups/dto/GroupsGetTokenPermissionsResponse;", "groupsInvite", "groupsIsMember", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "userIds", "groupsJoin", "notSure", "groupsLeave", "groupsRemoveUser", "groupsReorderLink", "after", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsSearch", "Lcom/vk/sdk/api/groups/dto/GroupsSearchResponse;", SetUserPositionRequest.KEY_PLUS_ITEM_LIST, "Lcom/vk/sdk/api/groups/dto/GroupsSearchType;", "future", "Lcom/vk/sdk/api/groups/dto/GroupsSearchSort;", "(Ljava/lang/String;Lcom/vk/sdk/api/groups/dto/GroupsSearchType;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/groups/dto/GroupsSearchSort;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsSetCallbackSettings", "apiVersion", "messageNew", "messageReply", "messageAllow", "messageEdit", "messageDeny", "messageTypingState", "photoNew", "audioNew", "videoNew", "wallReplyNew", "wallReplyEdit", "wallReplyDelete", "wallReplyRestore", "wallPostNew", "wallRepost", "boardPostNew", "boardPostEdit", "boardPostRestore", "boardPostDelete", "photoCommentNew", "photoCommentEdit", "photoCommentDelete", "photoCommentRestore", "videoCommentNew", "videoCommentEdit", "videoCommentDelete", "videoCommentRestore", "marketCommentNew", "marketCommentEdit", "marketCommentDelete", "marketCommentRestore", "marketOrderNew", "marketOrderEdit", "pollVoteNew", "groupJoin", "groupLeave", "groupChangeSettings", "groupChangePhoto", "groupOfficersEdit", "userBlock", "userUnblock", "leadFormsNew", "likeAdd", "likeRemove", "messageEvent", "donutSubscriptionCreate", "donutSubscriptionProlonged", "donutSubscriptionCancelled", "donutSubscriptionPriceChanged", "donutSubscriptionExpired", "donutMoneyWithdraw", "donutMoneyWithdrawError", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsSetLongPollSettings", "enabled", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsSetSettings", "botsCapabilities", "botsStartButton", "botsAddToChat", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "groupsSetUserNote", "note", "groupsTagAdd", "tagName", "tagColor", "Lcom/vk/sdk/api/groups/dto/GroupsTagAddTagColor;", "groupsTagBind", "tagId", "act", "Lcom/vk/sdk/api/groups/dto/GroupsTagBindAct;", "groupsTagDelete", "groupsTagUpdate", "groupsToggleMarket", "state", "Lcom/vk/sdk/api/groups/dto/GroupsToggleMarketState;", "ref", "groupsUnban", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class GroupsService {
    public final VKRequest<GroupsAddress> groupsAddAddress(UserId groupId, String title, String address, int countryId, int cityId, float latitude, float longitude, String additionalAddress, Integer metroId, String phone, GroupsAddAddressWorkInfoStatus workInfoStatus, String timetable, Boolean isMainAddress) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(title, "title");
        Intrinsics.checkNotNullParameter(address, "address");
        NewApiRequest newApiRequest = new NewApiRequest("groups.addAddress", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda32
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsAddAddress$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("title", title);
        newApiRequest.addParam(IntegrityManager.INTEGRITY_TYPE_ADDRESS, address);
        newApiRequest.addParam("country_id", countryId);
        newApiRequest.addParam("city_id", cityId);
        newApiRequest.addParam("latitude", latitude);
        newApiRequest.addParam("longitude", longitude);
        if (additionalAddress != null) {
            newApiRequest.addParam("additional_address", additionalAddress);
        }
        if (metroId != null) {
            newApiRequest.addParam("metro_id", metroId.intValue());
        }
        if (phone != null) {
            newApiRequest.addParam("phone", phone);
        }
        if (workInfoStatus != null) {
            newApiRequest.addParam("work_info_status", workInfoStatus.getValue());
        }
        if (timetable != null) {
            newApiRequest.addParam("timetable", timetable);
        }
        if (isMainAddress != null) {
            newApiRequest.addParam("is_main_address", isMainAddress.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsAddress groupsAddAddress$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsAddress) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsAddress.class);
    }

    public static /* synthetic */ VKRequest groupsAddCallbackServer$default(GroupsService groupsService, UserId userId, String str, String str2, String str3, int i, Object obj) {
        if ((i & 8) != 0) {
            str3 = null;
        }
        return groupsService.groupsAddCallbackServer(userId, str, str2, str3);
    }

    public final VKRequest<GroupsAddCallbackServerResponse> groupsAddCallbackServer(UserId groupId, String url, String title, String secretKey) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(title, "title");
        NewApiRequest newApiRequest = new NewApiRequest("groups.addCallbackServer", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda42
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsAddCallbackServer$lambda$8(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("url", url);
        newApiRequest.addParam("title", title);
        if (secretKey != null) {
            newApiRequest.addParam("secret_key", secretKey);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsAddCallbackServerResponse groupsAddCallbackServer$lambda$8(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsAddCallbackServerResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsAddCallbackServerResponse.class);
    }

    public static /* synthetic */ VKRequest groupsAddLink$default(GroupsService groupsService, UserId userId, String str, String str2, int i, Object obj) {
        if ((i & 4) != 0) {
            str2 = null;
        }
        return groupsService.groupsAddLink(userId, str, str2);
    }

    public final VKRequest<GroupsLinksItem> groupsAddLink(UserId groupId, String link, String text) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(link, "link");
        NewApiRequest newApiRequest = new NewApiRequest("groups.addLink", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda19
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsAddLink$lambda$11(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("link", link);
        if (text != null) {
            newApiRequest.addParam("text", text);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsLinksItem groupsAddLink$lambda$11(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsLinksItem) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsLinksItem.class);
    }

    public final VKRequest<BaseOkResponse> groupsApproveRequest(UserId groupId, UserId userId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.approveRequest", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda37
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsApproveRequest$lambda$14(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("user_id", userId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsApproveRequest$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsBan(UserId groupId, UserId ownerId, Integer endDate, Integer reason, String comment, Boolean commentVisible) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.ban", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda51
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsBan$lambda$16(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (endDate != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.END_DATE, endDate.intValue());
        }
        if (reason != null) {
            newApiRequest.addParam("reason", reason.intValue());
        }
        if (comment != null) {
            newApiRequest.addParam(ClientCookie.COMMENT_ATTR, comment);
        }
        if (commentVisible != null) {
            newApiRequest.addParam("comment_visible", commentVisible.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsBan$lambda$16(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<GroupsGroup> groupsCreate(String title, String description, GroupsCreateType type, Integer publicCategory, Integer publicSubcategory, GroupsCreateSubtype subtype) {
        Intrinsics.checkNotNullParameter(title, "title");
        NewApiRequest newApiRequest = new NewApiRequest("groups.create", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda9
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsCreate$lambda$23(jsonElement);
            }
        });
        newApiRequest.addParam("title", title);
        if (description != null) {
            newApiRequest.addParam("description", description);
        }
        if (type != null) {
            newApiRequest.addParam("type", type.getValue());
        }
        if (publicCategory != null) {
            newApiRequest.addParam("public_category", publicCategory.intValue());
        }
        if (publicSubcategory != null) {
            newApiRequest.addParam("public_subcategory", publicSubcategory.intValue());
        }
        if (subtype != null) {
            newApiRequest.addParam("subtype", subtype.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGroup groupsCreate$lambda$23(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGroup) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGroup.class);
    }

    public final VKRequest<BaseOkResponse> groupsDeleteAddress(UserId groupId, int addressId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.deleteAddress", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda20
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsDeleteAddress$lambda$30(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("address_id", addressId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsDeleteAddress$lambda$30(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsDeleteCallbackServer(UserId groupId, int serverId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.deleteCallbackServer", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda28
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsDeleteCallbackServer$lambda$32(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("server_id", serverId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsDeleteCallbackServer$lambda$32(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsDeleteLink(UserId groupId, int linkId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.deleteLink", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsDeleteLink$lambda$34(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("link_id", linkId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsDeleteLink$lambda$34(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsDisableOnline(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.disableOnline", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda22
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsDisableOnline$lambda$36(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsDisableOnline$lambda$36(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsEdit(UserId groupId, String title, String description, String screenName, Integer access, String website, String subject, String email, String phone, String rss, Integer eventStartDate, Integer eventFinishDate, UserId eventGroupId, Integer publicCategory, Integer publicSubcategory, String publicDate, Integer wall, Integer topics, Integer photos, Integer video, Integer audio, Boolean links, Boolean events, Boolean places, Boolean contacts, Integer docs, Integer wiki, Boolean messages, Boolean articles, Boolean addresses, GroupsEditAgeLimits ageLimits, Boolean market, Boolean marketComments, List<Integer> marketCountry, List<Integer> marketCity, Integer marketCurrency, Integer marketContact, Integer marketWiki, Boolean obsceneFilter, Boolean obsceneStopwords, List<String> obsceneWords, Integer mainSection, Integer secondarySection, Integer country, Integer city) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.edit", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda38
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsEdit$lambda$38(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (title != null) {
            newApiRequest.addParam("title", title);
        }
        if (description != null) {
            newApiRequest.addParam("description", description);
        }
        if (screenName != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.SCREEN_NAME, screenName);
        }
        if (access != null) {
            newApiRequest.addParam("access", access.intValue());
        }
        if (website != null) {
            newApiRequest.addParam("website", website);
        }
        if (subject != null) {
            newApiRequest.addParam("subject", subject);
        }
        if (email != null) {
            newApiRequest.addParam("email", email);
        }
        if (phone != null) {
            newApiRequest.addParam("phone", phone);
        }
        if (rss != null) {
            newApiRequest.addParam("rss", rss);
        }
        if (eventStartDate != null) {
            newApiRequest.addParam("event_start_date", eventStartDate.intValue());
        }
        if (eventFinishDate != null) {
            newApiRequest.addParam("event_finish_date", eventFinishDate.intValue());
        }
        if (eventGroupId != null) {
            newApiRequest.addParam("event_group_id", eventGroupId);
        }
        if (publicCategory != null) {
            newApiRequest.addParam("public_category", publicCategory.intValue());
        }
        if (publicSubcategory != null) {
            newApiRequest.addParam("public_subcategory", publicSubcategory.intValue());
        }
        if (publicDate != null) {
            newApiRequest.addParam("public_date", publicDate);
        }
        if (wall != null) {
            newApiRequest.addParam("wall", wall.intValue());
        }
        if (topics != null) {
            newApiRequest.addParam("topics", topics.intValue());
        }
        if (photos != null) {
            newApiRequest.addParam("photos", photos.intValue());
        }
        if (video != null) {
            newApiRequest.addParam("video", video.intValue());
        }
        if (audio != null) {
            newApiRequest.addParam("audio", audio.intValue());
        }
        if (links != null) {
            newApiRequest.addParam("links", links.booleanValue());
        }
        if (events != null) {
            newApiRequest.addParam("events", events.booleanValue());
        }
        if (places != null) {
            newApiRequest.addParam("places", places.booleanValue());
        }
        if (contacts != null) {
            newApiRequest.addParam("contacts", contacts.booleanValue());
        }
        if (docs != null) {
            newApiRequest.addParam("docs", docs.intValue());
        }
        if (wiki != null) {
            newApiRequest.addParam("wiki", wiki.intValue());
        }
        if (messages != null) {
            newApiRequest.addParam("messages", messages.booleanValue());
        }
        if (articles != null) {
            newApiRequest.addParam("articles", articles.booleanValue());
        }
        if (addresses != null) {
            newApiRequest.addParam("addresses", addresses.booleanValue());
        }
        if (ageLimits != null) {
            newApiRequest.addParam("age_limits", ageLimits.getValue());
        }
        if (market != null) {
            newApiRequest.addParam("market", market.booleanValue());
        }
        if (marketComments != null) {
            newApiRequest.addParam("market_comments", marketComments.booleanValue());
        }
        if (marketCountry != null) {
            newApiRequest.addParam("market_country", marketCountry);
        }
        if (marketCity != null) {
            newApiRequest.addParam("market_city", marketCity);
        }
        if (marketCurrency != null) {
            newApiRequest.addParam("market_currency", marketCurrency.intValue());
        }
        if (marketContact != null) {
            newApiRequest.addParam("market_contact", marketContact.intValue());
        }
        if (marketWiki != null) {
            newApiRequest.addParam("market_wiki", marketWiki.intValue());
        }
        if (obsceneFilter != null) {
            newApiRequest.addParam("obscene_filter", obsceneFilter.booleanValue());
        }
        if (obsceneStopwords != null) {
            newApiRequest.addParam("obscene_stopwords", obsceneStopwords.booleanValue());
        }
        if (obsceneWords != null) {
            newApiRequest.addParam("obscene_words", obsceneWords);
        }
        if (mainSection != null) {
            newApiRequest.addParam("main_section", mainSection.intValue());
        }
        if (secondarySection != null) {
            newApiRequest.addParam("secondary_section", secondarySection.intValue());
        }
        if (country != null) {
            newApiRequest.addParam("country", country.intValue());
        }
        if (city != null) {
            newApiRequest.addParam("city", city.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsEdit$lambda$38(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<GroupsAddress> groupsEditAddress(UserId groupId, int addressId, String title, String address, String additionalAddress, Integer countryId, Integer cityId, Integer metroId, Float latitude, Float longitude, String phone, GroupsEditAddressWorkInfoStatus workInfoStatus, String timetable, Boolean isMainAddress) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.editAddress", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda18
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsEditAddress$lambda$84(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("address_id", addressId);
        if (title != null) {
            newApiRequest.addParam("title", title);
        }
        if (address != null) {
            newApiRequest.addParam(IntegrityManager.INTEGRITY_TYPE_ADDRESS, address);
        }
        if (additionalAddress != null) {
            newApiRequest.addParam("additional_address", additionalAddress);
        }
        if (countryId != null) {
            newApiRequest.addParam("country_id", countryId.intValue());
        }
        if (cityId != null) {
            newApiRequest.addParam("city_id", cityId.intValue());
        }
        if (metroId != null) {
            newApiRequest.addParam("metro_id", metroId.intValue());
        }
        if (latitude != null) {
            newApiRequest.addParam("latitude", latitude.floatValue());
        }
        if (longitude != null) {
            newApiRequest.addParam("longitude", longitude.floatValue());
        }
        if (phone != null) {
            newApiRequest.addParam("phone", phone);
        }
        if (workInfoStatus != null) {
            newApiRequest.addParam("work_info_status", workInfoStatus.getValue());
        }
        if (timetable != null) {
            newApiRequest.addParam("timetable", timetable);
        }
        if (isMainAddress != null) {
            newApiRequest.addParam("is_main_address", isMainAddress.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsAddress groupsEditAddress$lambda$84(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsAddress) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsAddress.class);
    }

    public static /* synthetic */ VKRequest groupsEditCallbackServer$default(GroupsService groupsService, UserId userId, int i, String str, String str2, String str3, int i2, Object obj) {
        if ((i2 & 16) != 0) {
            str3 = null;
        }
        return groupsService.groupsEditCallbackServer(userId, i, str, str2, str3);
    }

    public final VKRequest<BaseOkResponse> groupsEditCallbackServer(UserId groupId, int serverId, String url, String title, String secretKey) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(url, "url");
        Intrinsics.checkNotNullParameter(title, "title");
        NewApiRequest newApiRequest = new NewApiRequest("groups.editCallbackServer", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda12
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsEditCallbackServer$lambda$98(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("server_id", serverId);
        newApiRequest.addParam("url", url);
        newApiRequest.addParam("title", title);
        if (secretKey != null) {
            newApiRequest.addParam("secret_key", secretKey);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsEditCallbackServer$lambda$98(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest groupsEditLink$default(GroupsService groupsService, UserId userId, int i, String str, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            str = null;
        }
        return groupsService.groupsEditLink(userId, i, str);
    }

    public final VKRequest<BaseOkResponse> groupsEditLink(UserId groupId, int linkId, String text) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.editLink", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda26
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsEditLink$lambda$101(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("link_id", linkId);
        if (text != null) {
            newApiRequest.addParam("text", text);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsEditLink$lambda$101(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsEditManager(UserId groupId, UserId userId, String role, Boolean isContact, String contactPosition, String contactPhone, String contactEmail) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.editManager", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda36
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsEditManager$lambda$104(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("user_id", userId);
        if (role != null) {
            newApiRequest.addParam("role", role);
        }
        if (isContact != null) {
            newApiRequest.addParam("is_contact", isContact.booleanValue());
        }
        if (contactPosition != null) {
            newApiRequest.addParam("contact_position", contactPosition);
        }
        if (contactPhone != null) {
            newApiRequest.addParam("contact_phone", contactPhone);
        }
        if (contactEmail != null) {
            newApiRequest.addParam("contact_email", contactEmail);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsEditManager$lambda$104(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsEnableOnline(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.enableOnline", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda33
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsEnableOnline$lambda$111(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsEnableOnline$lambda$111(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest groupsGet$default(GroupsService groupsService, UserId userId, List list, List list2, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            list = null;
        }
        if ((i & 4) != 0) {
            list2 = null;
        }
        if ((i & 8) != 0) {
            num = null;
        }
        if ((i & 16) != 0) {
            num2 = null;
        }
        return groupsService.groupsGet(userId, list, list2, num, num2);
    }

    public final VKRequest<GroupsGetResponse> groupsGet(UserId userId, List<? extends GroupsFilter> filter, List<? extends GroupsFields> fields, Integer offset, Integer count) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("groups.get", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda54
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGet$lambda$113(jsonElement);
            }
        });
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        ArrayList arrayList2 = null;
        if (filter != null) {
            List<? extends GroupsFilter> list = filter;
            ArrayList arrayList3 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList3.add(((GroupsFilter) it.next()).getValue());
            }
            arrayList = arrayList3;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam("filter", (Iterable<?>) arrayList);
        }
        if (fields != null) {
            List<? extends GroupsFields> list2 = fields;
            ArrayList arrayList4 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list2, 10));
            Iterator<T> it2 = list2.iterator();
            while (it2.hasNext()) {
                arrayList4.add(((GroupsFields) it2.next()).getValue());
            }
            arrayList2 = arrayList4;
        }
        if (arrayList2 != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList2);
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetResponse groupsGet$lambda$113(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest groupsGetExtended$default(GroupsService groupsService, UserId userId, List list, List list2, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            list = null;
        }
        if ((i & 4) != 0) {
            list2 = null;
        }
        if ((i & 8) != 0) {
            num = null;
        }
        if ((i & 16) != 0) {
            num2 = null;
        }
        return groupsService.groupsGetExtended(userId, list, list2, num, num2);
    }

    public final VKRequest<GroupsGetObjectExtendedResponse> groupsGetExtended(UserId userId, List<? extends GroupsFilter> filter, List<? extends GroupsFields> fields, Integer offset, Integer count) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("groups.get", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda14
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetExtended$lambda$122(jsonElement);
            }
        });
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        newApiRequest.addParam("extended", true);
        ArrayList arrayList2 = null;
        if (filter != null) {
            List<? extends GroupsFilter> list = filter;
            ArrayList arrayList3 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList3.add(((GroupsFilter) it.next()).getValue());
            }
            arrayList = arrayList3;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam("filter", (Iterable<?>) arrayList);
        }
        if (fields != null) {
            List<? extends GroupsFields> list2 = fields;
            ArrayList arrayList4 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list2, 10));
            Iterator<T> it2 = list2.iterator();
            while (it2.hasNext()) {
                arrayList4.add(((GroupsFields) it2.next()).getValue());
            }
            arrayList2 = arrayList4;
        }
        if (arrayList2 != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList2);
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetObjectExtendedResponse groupsGetExtended$lambda$122(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetObjectExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetObjectExtendedResponse.class);
    }

    public final VKRequest<GroupsGetAddressesResponse> groupsGetAddresses(UserId groupId, List<Integer> addressIds, Float latitude, Float longitude, Integer offset, Integer count, List<? extends AddressesFields> fields) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getAddresses", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda41
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetAddresses$lambda$131(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (addressIds != null) {
            newApiRequest.addParam("address_ids", addressIds);
        }
        if (latitude != null) {
            newApiRequest.addParam("latitude", latitude.floatValue());
        }
        if (longitude != null) {
            newApiRequest.addParam("longitude", longitude.floatValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (fields != null) {
            List<? extends AddressesFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((AddressesFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetAddressesResponse groupsGetAddresses$lambda$131(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetAddressesResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetAddressesResponse.class);
    }

    public final VKRequest<GroupsGetBannedResponse> groupsGetBanned(UserId groupId, Integer offset, Integer count, List<? extends BaseUserGroupFields> fields, UserId ownerId) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getBanned", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda13
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetBanned$lambda$140(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (fields != null) {
            List<? extends BaseUserGroupFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((BaseUserGroupFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetBannedResponse groupsGetBanned$lambda$140(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetBannedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetBannedResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest groupsGetById$default(GroupsService groupsService, List list, String str, List list2, int i, Object obj) {
        if ((i & 1) != 0) {
            list = null;
        }
        if ((i & 2) != 0) {
            str = null;
        }
        if ((i & 4) != 0) {
            list2 = null;
        }
        return groupsService.groupsGetById(list, str, list2);
    }

    public final VKRequest<List<GroupsGroupFull>> groupsGetById(List<String> groupIds, String groupId, List<? extends GroupsFields> fields) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("groups.getById", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda47
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetById$lambda$147(jsonElement);
            }
        });
        if (groupIds != null) {
            newApiRequest.addParam("group_ids", groupIds);
        }
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (fields != null) {
            List<? extends GroupsFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((GroupsFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List groupsGetById$lambda$147(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends GroupsGroupFull>>() { // from class: com.vk.sdk.api.groups.GroupsService$groupsGetById$1$typeToken$1
        }.getType());
    }

    public final VKRequest<GroupsGetCallbackConfirmationCodeResponse> groupsGetCallbackConfirmationCode(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getCallbackConfirmationCode", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda25
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetCallbackConfirmationCode$lambda$153(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetCallbackConfirmationCodeResponse groupsGetCallbackConfirmationCode$lambda$153(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetCallbackConfirmationCodeResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetCallbackConfirmationCodeResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest groupsGetCallbackServers$default(GroupsService groupsService, UserId userId, List list, int i, Object obj) {
        if ((i & 2) != 0) {
            list = null;
        }
        return groupsService.groupsGetCallbackServers(userId, list);
    }

    public final VKRequest<GroupsGetCallbackServersResponse> groupsGetCallbackServers(UserId groupId, List<Integer> serverIds) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getCallbackServers", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda39
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetCallbackServers$lambda$155(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (serverIds != null) {
            newApiRequest.addParam("server_ids", serverIds);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetCallbackServersResponse groupsGetCallbackServers$lambda$155(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetCallbackServersResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetCallbackServersResponse.class);
    }

    public static /* synthetic */ VKRequest groupsGetCallbackSettings$default(GroupsService groupsService, UserId userId, Integer num, int i, Object obj) {
        if ((i & 2) != 0) {
            num = null;
        }
        return groupsService.groupsGetCallbackSettings(userId, num);
    }

    public final VKRequest<GroupsCallbackSettings> groupsGetCallbackSettings(UserId groupId, Integer serverId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getCallbackSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda27
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetCallbackSettings$lambda$158(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (serverId != null) {
            newApiRequest.addParam("server_id", serverId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsCallbackSettings groupsGetCallbackSettings$lambda$158(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsCallbackSettings) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsCallbackSettings.class);
    }

    public static /* synthetic */ VKRequest groupsGetCatalog$default(GroupsService groupsService, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        return groupsService.groupsGetCatalog(num, num2);
    }

    public final VKRequest<GroupsGetCatalogResponse> groupsGetCatalog(Integer categoryId, Integer subcategoryId) {
        NewApiRequest newApiRequest = new NewApiRequest("groups.getCatalog", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda29
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetCatalog$lambda$161(jsonElement);
            }
        });
        if (categoryId != null) {
            newApiRequest.addParam("category_id", categoryId.intValue());
        }
        if (subcategoryId != null) {
            newApiRequest.addParam("subcategory_id", subcategoryId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetCatalogResponse groupsGetCatalog$lambda$161(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetCatalogResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetCatalogResponse.class);
    }

    public static /* synthetic */ VKRequest groupsGetCatalogInfo$default(GroupsService groupsService, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            bool = null;
        }
        return groupsService.groupsGetCatalogInfo(bool);
    }

    public final VKRequest<GroupsGetCatalogInfoResponse> groupsGetCatalogInfo(Boolean subcategories) {
        NewApiRequest newApiRequest = new NewApiRequest("groups.getCatalogInfo", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda30
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetCatalogInfo$lambda$165(jsonElement);
            }
        });
        if (subcategories != null) {
            newApiRequest.addParam("subcategories", subcategories.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetCatalogInfoResponse groupsGetCatalogInfo$lambda$165(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetCatalogInfoResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetCatalogInfoResponse.class);
    }

    public static /* synthetic */ VKRequest groupsGetCatalogInfoExtended$default(GroupsService groupsService, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            bool = null;
        }
        return groupsService.groupsGetCatalogInfoExtended(bool);
    }

    public final VKRequest<GroupsGetCatalogInfoExtendedResponse> groupsGetCatalogInfoExtended(Boolean subcategories) {
        NewApiRequest newApiRequest = new NewApiRequest("groups.getCatalogInfo", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda15
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetCatalogInfoExtended$lambda$168(jsonElement);
            }
        });
        newApiRequest.addParam("extended", true);
        if (subcategories != null) {
            newApiRequest.addParam("subcategories", subcategories.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetCatalogInfoExtendedResponse groupsGetCatalogInfoExtended$lambda$168(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetCatalogInfoExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetCatalogInfoExtendedResponse.class);
    }

    public final VKRequest<GroupsGetInvitedUsersResponse> groupsGetInvitedUsers(UserId groupId, Integer offset, Integer count, List<? extends UsersFields> fields, GroupsGetInvitedUsersNameCase nameCase) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getInvitedUsers", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda16
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetInvitedUsers$lambda$171(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (fields != null) {
            List<? extends UsersFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((UsersFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        if (nameCase != null) {
            newApiRequest.addParam("name_case", nameCase.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetInvitedUsersResponse groupsGetInvitedUsers$lambda$171(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetInvitedUsersResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetInvitedUsersResponse.class);
    }

    public static /* synthetic */ VKRequest groupsGetInvites$default(GroupsService groupsService, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        return groupsService.groupsGetInvites(num, num2);
    }

    public final VKRequest<GroupsGetInvitesResponse> groupsGetInvites(Integer offset, Integer count) {
        NewApiRequest newApiRequest = new NewApiRequest("groups.getInvites", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetInvites$lambda$178(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetInvitesResponse groupsGetInvites$lambda$178(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetInvitesResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetInvitesResponse.class);
    }

    public static /* synthetic */ VKRequest groupsGetInvitesExtended$default(GroupsService groupsService, Integer num, Integer num2, int i, Object obj) {
        if ((i & 1) != 0) {
            num = null;
        }
        if ((i & 2) != 0) {
            num2 = null;
        }
        return groupsService.groupsGetInvitesExtended(num, num2);
    }

    public final VKRequest<GroupsGetInvitesExtendedResponse> groupsGetInvitesExtended(Integer offset, Integer count) {
        NewApiRequest newApiRequest = new NewApiRequest("groups.getInvites", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda45
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetInvitesExtended$lambda$182(jsonElement);
            }
        });
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        newApiRequest.addParam("extended", true);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetInvitesExtendedResponse groupsGetInvitesExtended$lambda$182(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetInvitesExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetInvitesExtendedResponse.class);
    }

    public final VKRequest<GroupsLongPollServer> groupsGetLongPollServer(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getLongPollServer", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda44
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetLongPollServer$lambda$186(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsLongPollServer groupsGetLongPollServer$lambda$186(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsLongPollServer) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsLongPollServer.class);
    }

    public final VKRequest<GroupsLongPollSettings> groupsGetLongPollSettings(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getLongPollSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda53
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetLongPollSettings$lambda$188(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsLongPollSettings groupsGetLongPollSettings$lambda$188(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsLongPollSettings) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsLongPollSettings.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest groupsGetMembers$default(GroupsService groupsService, String str, GroupsGetMembersSort groupsGetMembersSort, Integer num, Integer num2, List list, GroupsGetMembersFilter groupsGetMembersFilter, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            groupsGetMembersSort = null;
        }
        if ((i & 4) != 0) {
            num = null;
        }
        if ((i & 8) != 0) {
            num2 = null;
        }
        if ((i & 16) != 0) {
            list = null;
        }
        if ((i & 32) != 0) {
            groupsGetMembersFilter = null;
        }
        return groupsService.groupsGetMembers(str, groupsGetMembersSort, num, num2, list, groupsGetMembersFilter);
    }

    public final VKRequest<GroupsGetMembersFieldsResponse> groupsGetMembers(String groupId, GroupsGetMembersSort sort, Integer offset, Integer count, List<? extends UsersFields> fields, GroupsGetMembersFilter filter) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("groups.getMembers", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda23
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetMembers$lambda$190(jsonElement);
            }
        });
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (sort != null) {
            newApiRequest.addParam("sort", sort.getValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (fields != null) {
            List<? extends UsersFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((UsersFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        if (filter != null) {
            newApiRequest.addParam("filter", filter.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetMembersFieldsResponse groupsGetMembers$lambda$190(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetMembersFieldsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetMembersFieldsResponse.class);
    }

    public final VKRequest<Unit> groupsGetOnlineStatus(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getOnlineStatus", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetOnlineStatus$lambda$199(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Unit groupsGetOnlineStatus$lambda$199(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return Unit.INSTANCE;
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest groupsGetRequests$default(GroupsService groupsService, UserId userId, Integer num, Integer num2, List list, int i, Object obj) {
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            num2 = null;
        }
        if ((i & 8) != 0) {
            list = null;
        }
        return groupsService.groupsGetRequests(userId, num, num2, list);
    }

    public final VKRequest<GroupsGetRequestsFieldsResponse> groupsGetRequests(UserId groupId, Integer offset, Integer count, List<? extends UsersFields> fields) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getRequests", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetRequests$lambda$201(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (fields != null) {
            List<? extends UsersFields> list = fields;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((UsersFields) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, (Iterable<?>) arrayList);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetRequestsFieldsResponse groupsGetRequests$lambda$201(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetRequestsFieldsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetRequestsFieldsResponse.class);
    }

    public final VKRequest<GroupsGetSettingsResponse> groupsGetSettings(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda43
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetSettings$lambda$207(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetSettingsResponse groupsGetSettings$lambda$207(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsGetSettingsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsGetSettingsResponse.class);
    }

    public final VKRequest<List<GroupsGroupTag>> groupsGetTagList(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.getTagList", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetTagList$lambda$209(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List groupsGetTagList$lambda$209(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends GroupsGroupTag>>() { // from class: com.vk.sdk.api.groups.GroupsService$groupsGetTagList$1$typeToken$1
        }.getType());
    }

    public final VKRequest<GroupsGetTokenPermissionsResponse> groupsGetTokenPermissions() {
        return new NewApiRequest("groups.getTokenPermissions", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda34
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsGetTokenPermissions$lambda$211(jsonElement);
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsGetTokenPermissionsResponse groupsGetTokenPermissions$lambda$211(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        Object objFromJson = GsonHolder.INSTANCE.getGson().fromJson(it, (Class<Object>) GroupsGetTokenPermissionsResponse.class);
        Intrinsics.checkNotNullExpressionValue(objFromJson, "GsonHolder.gson.fromJson…ionsResponse::class.java)");
        return (GroupsGetTokenPermissionsResponse) objFromJson;
    }

    public final VKRequest<BaseOkResponse> groupsInvite(UserId groupId, UserId userId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.invite", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda48
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsInvite$lambda$212(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("user_id", userId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsInvite$lambda$212(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest groupsIsMember$default(GroupsService groupsService, String str, UserId userId, List list, int i, Object obj) {
        if ((i & 2) != 0) {
            userId = null;
        }
        if ((i & 4) != 0) {
            list = null;
        }
        return groupsService.groupsIsMember(str, userId, list);
    }

    public final VKRequest<BaseBoolInt> groupsIsMember(String groupId, UserId userId, List<Integer> userIds) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.isMember", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda24
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsIsMember$lambda$214(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (userId != null) {
            newApiRequest.addParam("user_id", userId);
        }
        if (userIds != null) {
            newApiRequest.addParam("user_ids", userIds);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt groupsIsMember$lambda$214(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public static /* synthetic */ VKRequest groupsJoin$default(GroupsService groupsService, UserId userId, String str, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            str = null;
        }
        return groupsService.groupsJoin(userId, str);
    }

    public final VKRequest<BaseOkResponse> groupsJoin(UserId groupId, String notSure) {
        NewApiRequest newApiRequest = new NewApiRequest("groups.join", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda11
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsJoin$lambda$218(jsonElement);
            }
        });
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (notSure != null) {
            newApiRequest.addParam("not_sure", notSure);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsJoin$lambda$218(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsLeave(UserId groupId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.leave", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda52
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsLeave$lambda$222(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsLeave$lambda$222(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsRemoveUser(UserId groupId, UserId userId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.removeUser", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda50
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsRemoveUser$lambda$224(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("user_id", userId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsRemoveUser$lambda$224(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest groupsReorderLink$default(GroupsService groupsService, UserId userId, int i, Integer num, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            num = null;
        }
        return groupsService.groupsReorderLink(userId, i, num);
    }

    public final VKRequest<BaseOkResponse> groupsReorderLink(UserId groupId, int linkId, Integer after) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.reorderLink", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda40
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsReorderLink$lambda$226(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("link_id", linkId);
        if (after != null) {
            newApiRequest.addParam("after", after.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsReorderLink$lambda$226(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<GroupsSearchResponse> groupsSearch(String q, GroupsSearchType type, Integer countryId, Integer cityId, Boolean future, Boolean market, GroupsSearchSort sort, Integer offset, Integer count) {
        Intrinsics.checkNotNullParameter(q, "q");
        NewApiRequest newApiRequest = new NewApiRequest("groups.search", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda35
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsSearch$lambda$229(jsonElement);
            }
        });
        newApiRequest.addParam(SetUserPositionRequest.KEY_PLUS_ITEM_LIST, q);
        if (type != null) {
            newApiRequest.addParam("type", type.getValue());
        }
        if (countryId != null) {
            newApiRequest.addParam("country_id", countryId.intValue());
        }
        if (cityId != null) {
            newApiRequest.addParam("city_id", cityId.intValue());
        }
        if (future != null) {
            newApiRequest.addParam("future", future.booleanValue());
        }
        if (market != null) {
            newApiRequest.addParam("market", market.booleanValue());
        }
        if (sort != null) {
            newApiRequest.addParam("sort", sort.getValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final GroupsSearchResponse groupsSearch$lambda$229(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (GroupsSearchResponse) GsonHolder.INSTANCE.getGson().fromJson(it, GroupsSearchResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsSetCallbackSettings(UserId groupId, Integer serverId, String apiVersion, Boolean messageNew, Boolean messageReply, Boolean messageAllow, Boolean messageEdit, Boolean messageDeny, Boolean messageTypingState, Boolean photoNew, Boolean audioNew, Boolean videoNew, Boolean wallReplyNew, Boolean wallReplyEdit, Boolean wallReplyDelete, Boolean wallReplyRestore, Boolean wallPostNew, Boolean wallRepost, Boolean boardPostNew, Boolean boardPostEdit, Boolean boardPostRestore, Boolean boardPostDelete, Boolean photoCommentNew, Boolean photoCommentEdit, Boolean photoCommentDelete, Boolean photoCommentRestore, Boolean videoCommentNew, Boolean videoCommentEdit, Boolean videoCommentDelete, Boolean videoCommentRestore, Boolean marketCommentNew, Boolean marketCommentEdit, Boolean marketCommentDelete, Boolean marketCommentRestore, Boolean marketOrderNew, Boolean marketOrderEdit, Boolean pollVoteNew, Boolean groupJoin, Boolean groupLeave, Boolean groupChangeSettings, Boolean groupChangePhoto, Boolean groupOfficersEdit, Boolean userBlock, Boolean userUnblock, Boolean leadFormsNew, Boolean likeAdd, Boolean likeRemove, Boolean messageEvent, Boolean donutSubscriptionCreate, Boolean donutSubscriptionProlonged, Boolean donutSubscriptionCancelled, Boolean donutSubscriptionPriceChanged, Boolean donutSubscriptionExpired, Boolean donutMoneyWithdraw, Boolean donutMoneyWithdrawError) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.setCallbackSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda10
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsSetCallbackSettings$lambda$239(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (serverId != null) {
            newApiRequest.addParam("server_id", serverId.intValue());
        }
        if (apiVersion != null) {
            newApiRequest.addParam("api_version", apiVersion);
        }
        if (messageNew != null) {
            newApiRequest.addParam("message_new", messageNew.booleanValue());
        }
        if (messageReply != null) {
            newApiRequest.addParam("message_reply", messageReply.booleanValue());
        }
        if (messageAllow != null) {
            newApiRequest.addParam("message_allow", messageAllow.booleanValue());
        }
        if (messageEdit != null) {
            newApiRequest.addParam("message_edit", messageEdit.booleanValue());
        }
        if (messageDeny != null) {
            newApiRequest.addParam("message_deny", messageDeny.booleanValue());
        }
        if (messageTypingState != null) {
            newApiRequest.addParam("message_typing_state", messageTypingState.booleanValue());
        }
        if (photoNew != null) {
            newApiRequest.addParam("photo_new", photoNew.booleanValue());
        }
        if (audioNew != null) {
            newApiRequest.addParam("audio_new", audioNew.booleanValue());
        }
        if (videoNew != null) {
            newApiRequest.addParam("video_new", videoNew.booleanValue());
        }
        if (wallReplyNew != null) {
            newApiRequest.addParam("wall_reply_new", wallReplyNew.booleanValue());
        }
        if (wallReplyEdit != null) {
            newApiRequest.addParam("wall_reply_edit", wallReplyEdit.booleanValue());
        }
        if (wallReplyDelete != null) {
            newApiRequest.addParam("wall_reply_delete", wallReplyDelete.booleanValue());
        }
        if (wallReplyRestore != null) {
            newApiRequest.addParam("wall_reply_restore", wallReplyRestore.booleanValue());
        }
        if (wallPostNew != null) {
            newApiRequest.addParam("wall_post_new", wallPostNew.booleanValue());
        }
        if (wallRepost != null) {
            newApiRequest.addParam("wall_repost", wallRepost.booleanValue());
        }
        if (boardPostNew != null) {
            newApiRequest.addParam("board_post_new", boardPostNew.booleanValue());
        }
        if (boardPostEdit != null) {
            newApiRequest.addParam("board_post_edit", boardPostEdit.booleanValue());
        }
        if (boardPostRestore != null) {
            newApiRequest.addParam("board_post_restore", boardPostRestore.booleanValue());
        }
        if (boardPostDelete != null) {
            newApiRequest.addParam("board_post_delete", boardPostDelete.booleanValue());
        }
        if (photoCommentNew != null) {
            newApiRequest.addParam("photo_comment_new", photoCommentNew.booleanValue());
        }
        if (photoCommentEdit != null) {
            newApiRequest.addParam("photo_comment_edit", photoCommentEdit.booleanValue());
        }
        if (photoCommentDelete != null) {
            newApiRequest.addParam("photo_comment_delete", photoCommentDelete.booleanValue());
        }
        if (photoCommentRestore != null) {
            newApiRequest.addParam("photo_comment_restore", photoCommentRestore.booleanValue());
        }
        if (videoCommentNew != null) {
            newApiRequest.addParam("video_comment_new", videoCommentNew.booleanValue());
        }
        if (videoCommentEdit != null) {
            newApiRequest.addParam("video_comment_edit", videoCommentEdit.booleanValue());
        }
        if (videoCommentDelete != null) {
            newApiRequest.addParam("video_comment_delete", videoCommentDelete.booleanValue());
        }
        if (videoCommentRestore != null) {
            newApiRequest.addParam("video_comment_restore", videoCommentRestore.booleanValue());
        }
        if (marketCommentNew != null) {
            newApiRequest.addParam("market_comment_new", marketCommentNew.booleanValue());
        }
        if (marketCommentEdit != null) {
            newApiRequest.addParam("market_comment_edit", marketCommentEdit.booleanValue());
        }
        if (marketCommentDelete != null) {
            newApiRequest.addParam("market_comment_delete", marketCommentDelete.booleanValue());
        }
        if (marketCommentRestore != null) {
            newApiRequest.addParam("market_comment_restore", marketCommentRestore.booleanValue());
        }
        if (marketOrderNew != null) {
            newApiRequest.addParam("market_order_new", marketOrderNew.booleanValue());
        }
        if (marketOrderEdit != null) {
            newApiRequest.addParam("market_order_edit", marketOrderEdit.booleanValue());
        }
        if (pollVoteNew != null) {
            newApiRequest.addParam("poll_vote_new", pollVoteNew.booleanValue());
        }
        if (groupJoin != null) {
            newApiRequest.addParam("group_join", groupJoin.booleanValue());
        }
        if (groupLeave != null) {
            newApiRequest.addParam("group_leave", groupLeave.booleanValue());
        }
        if (groupChangeSettings != null) {
            newApiRequest.addParam("group_change_settings", groupChangeSettings.booleanValue());
        }
        if (groupChangePhoto != null) {
            newApiRequest.addParam("group_change_photo", groupChangePhoto.booleanValue());
        }
        if (groupOfficersEdit != null) {
            newApiRequest.addParam("group_officers_edit", groupOfficersEdit.booleanValue());
        }
        if (userBlock != null) {
            newApiRequest.addParam("user_block", userBlock.booleanValue());
        }
        if (userUnblock != null) {
            newApiRequest.addParam("user_unblock", userUnblock.booleanValue());
        }
        if (leadFormsNew != null) {
            newApiRequest.addParam("lead_forms_new", leadFormsNew.booleanValue());
        }
        if (likeAdd != null) {
            newApiRequest.addParam("like_add", likeAdd.booleanValue());
        }
        if (likeRemove != null) {
            newApiRequest.addParam("like_remove", likeRemove.booleanValue());
        }
        if (messageEvent != null) {
            newApiRequest.addParam("message_event", messageEvent.booleanValue());
        }
        if (donutSubscriptionCreate != null) {
            newApiRequest.addParam("donut_subscription_create", donutSubscriptionCreate.booleanValue());
        }
        if (donutSubscriptionProlonged != null) {
            newApiRequest.addParam("donut_subscription_prolonged", donutSubscriptionProlonged.booleanValue());
        }
        if (donutSubscriptionCancelled != null) {
            newApiRequest.addParam("donut_subscription_cancelled", donutSubscriptionCancelled.booleanValue());
        }
        if (donutSubscriptionPriceChanged != null) {
            newApiRequest.addParam("donut_subscription_price_changed", donutSubscriptionPriceChanged.booleanValue());
        }
        if (donutSubscriptionExpired != null) {
            newApiRequest.addParam("donut_subscription_expired", donutSubscriptionExpired.booleanValue());
        }
        if (donutMoneyWithdraw != null) {
            newApiRequest.addParam("donut_money_withdraw", donutMoneyWithdraw.booleanValue());
        }
        if (donutMoneyWithdrawError != null) {
            newApiRequest.addParam("donut_money_withdraw_error", donutMoneyWithdrawError.booleanValue());
            Unit unit = Unit.INSTANCE;
            Unit unit2 = Unit.INSTANCE;
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsSetCallbackSettings$lambda$239(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsSetLongPollSettings(UserId groupId, Boolean enabled, String apiVersion, Boolean messageNew, Boolean messageReply, Boolean messageAllow, Boolean messageDeny, Boolean messageEdit, Boolean messageTypingState, Boolean photoNew, Boolean audioNew, Boolean videoNew, Boolean wallReplyNew, Boolean wallReplyEdit, Boolean wallReplyDelete, Boolean wallReplyRestore, Boolean wallPostNew, Boolean wallRepost, Boolean boardPostNew, Boolean boardPostEdit, Boolean boardPostRestore, Boolean boardPostDelete, Boolean photoCommentNew, Boolean photoCommentEdit, Boolean photoCommentDelete, Boolean photoCommentRestore, Boolean videoCommentNew, Boolean videoCommentEdit, Boolean videoCommentDelete, Boolean videoCommentRestore, Boolean marketCommentNew, Boolean marketCommentEdit, Boolean marketCommentDelete, Boolean marketCommentRestore, Boolean pollVoteNew, Boolean groupJoin, Boolean groupLeave, Boolean groupChangeSettings, Boolean groupChangePhoto, Boolean groupOfficersEdit, Boolean userBlock, Boolean userUnblock, Boolean likeAdd, Boolean likeRemove, Boolean messageEvent, Boolean donutSubscriptionCreate, Boolean donutSubscriptionProlonged, Boolean donutSubscriptionCancelled, Boolean donutSubscriptionPriceChanged, Boolean donutSubscriptionExpired, Boolean donutMoneyWithdraw, Boolean donutMoneyWithdrawError) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.setLongPollSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsSetLongPollSettings$lambda$295(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (enabled != null) {
            newApiRequest.addParam("enabled", enabled.booleanValue());
        }
        if (apiVersion != null) {
            newApiRequest.addParam("api_version", apiVersion);
        }
        if (messageNew != null) {
            newApiRequest.addParam("message_new", messageNew.booleanValue());
        }
        if (messageReply != null) {
            newApiRequest.addParam("message_reply", messageReply.booleanValue());
        }
        if (messageAllow != null) {
            newApiRequest.addParam("message_allow", messageAllow.booleanValue());
        }
        if (messageDeny != null) {
            newApiRequest.addParam("message_deny", messageDeny.booleanValue());
        }
        if (messageEdit != null) {
            newApiRequest.addParam("message_edit", messageEdit.booleanValue());
        }
        if (messageTypingState != null) {
            newApiRequest.addParam("message_typing_state", messageTypingState.booleanValue());
        }
        if (photoNew != null) {
            newApiRequest.addParam("photo_new", photoNew.booleanValue());
        }
        if (audioNew != null) {
            newApiRequest.addParam("audio_new", audioNew.booleanValue());
        }
        if (videoNew != null) {
            newApiRequest.addParam("video_new", videoNew.booleanValue());
        }
        if (wallReplyNew != null) {
            newApiRequest.addParam("wall_reply_new", wallReplyNew.booleanValue());
        }
        if (wallReplyEdit != null) {
            newApiRequest.addParam("wall_reply_edit", wallReplyEdit.booleanValue());
        }
        if (wallReplyDelete != null) {
            newApiRequest.addParam("wall_reply_delete", wallReplyDelete.booleanValue());
        }
        if (wallReplyRestore != null) {
            newApiRequest.addParam("wall_reply_restore", wallReplyRestore.booleanValue());
        }
        if (wallPostNew != null) {
            newApiRequest.addParam("wall_post_new", wallPostNew.booleanValue());
        }
        if (wallRepost != null) {
            newApiRequest.addParam("wall_repost", wallRepost.booleanValue());
        }
        if (boardPostNew != null) {
            newApiRequest.addParam("board_post_new", boardPostNew.booleanValue());
        }
        if (boardPostEdit != null) {
            newApiRequest.addParam("board_post_edit", boardPostEdit.booleanValue());
        }
        if (boardPostRestore != null) {
            newApiRequest.addParam("board_post_restore", boardPostRestore.booleanValue());
        }
        if (boardPostDelete != null) {
            newApiRequest.addParam("board_post_delete", boardPostDelete.booleanValue());
        }
        if (photoCommentNew != null) {
            newApiRequest.addParam("photo_comment_new", photoCommentNew.booleanValue());
        }
        if (photoCommentEdit != null) {
            newApiRequest.addParam("photo_comment_edit", photoCommentEdit.booleanValue());
        }
        if (photoCommentDelete != null) {
            newApiRequest.addParam("photo_comment_delete", photoCommentDelete.booleanValue());
        }
        if (photoCommentRestore != null) {
            newApiRequest.addParam("photo_comment_restore", photoCommentRestore.booleanValue());
        }
        if (videoCommentNew != null) {
            newApiRequest.addParam("video_comment_new", videoCommentNew.booleanValue());
        }
        if (videoCommentEdit != null) {
            newApiRequest.addParam("video_comment_edit", videoCommentEdit.booleanValue());
        }
        if (videoCommentDelete != null) {
            newApiRequest.addParam("video_comment_delete", videoCommentDelete.booleanValue());
        }
        if (videoCommentRestore != null) {
            newApiRequest.addParam("video_comment_restore", videoCommentRestore.booleanValue());
        }
        if (marketCommentNew != null) {
            newApiRequest.addParam("market_comment_new", marketCommentNew.booleanValue());
        }
        if (marketCommentEdit != null) {
            newApiRequest.addParam("market_comment_edit", marketCommentEdit.booleanValue());
        }
        if (marketCommentDelete != null) {
            newApiRequest.addParam("market_comment_delete", marketCommentDelete.booleanValue());
        }
        if (marketCommentRestore != null) {
            newApiRequest.addParam("market_comment_restore", marketCommentRestore.booleanValue());
        }
        if (pollVoteNew != null) {
            newApiRequest.addParam("poll_vote_new", pollVoteNew.booleanValue());
        }
        if (groupJoin != null) {
            newApiRequest.addParam("group_join", groupJoin.booleanValue());
        }
        if (groupLeave != null) {
            newApiRequest.addParam("group_leave", groupLeave.booleanValue());
        }
        if (groupChangeSettings != null) {
            newApiRequest.addParam("group_change_settings", groupChangeSettings.booleanValue());
        }
        if (groupChangePhoto != null) {
            newApiRequest.addParam("group_change_photo", groupChangePhoto.booleanValue());
        }
        if (groupOfficersEdit != null) {
            newApiRequest.addParam("group_officers_edit", groupOfficersEdit.booleanValue());
        }
        if (userBlock != null) {
            newApiRequest.addParam("user_block", userBlock.booleanValue());
        }
        if (userUnblock != null) {
            newApiRequest.addParam("user_unblock", userUnblock.booleanValue());
        }
        if (likeAdd != null) {
            newApiRequest.addParam("like_add", likeAdd.booleanValue());
        }
        if (likeRemove != null) {
            newApiRequest.addParam("like_remove", likeRemove.booleanValue());
        }
        if (messageEvent != null) {
            newApiRequest.addParam("message_event", messageEvent.booleanValue());
        }
        if (donutSubscriptionCreate != null) {
            newApiRequest.addParam("donut_subscription_create", donutSubscriptionCreate.booleanValue());
        }
        if (donutSubscriptionProlonged != null) {
            newApiRequest.addParam("donut_subscription_prolonged", donutSubscriptionProlonged.booleanValue());
        }
        if (donutSubscriptionCancelled != null) {
            newApiRequest.addParam("donut_subscription_cancelled", donutSubscriptionCancelled.booleanValue());
        }
        if (donutSubscriptionPriceChanged != null) {
            newApiRequest.addParam("donut_subscription_price_changed", donutSubscriptionPriceChanged.booleanValue());
        }
        if (donutSubscriptionExpired != null) {
            newApiRequest.addParam("donut_subscription_expired", donutSubscriptionExpired.booleanValue());
        }
        if (donutMoneyWithdraw != null) {
            newApiRequest.addParam("donut_money_withdraw", donutMoneyWithdraw.booleanValue());
        }
        if (donutMoneyWithdrawError != null) {
            newApiRequest.addParam("donut_money_withdraw_error", donutMoneyWithdrawError.booleanValue());
            Unit unit = Unit.INSTANCE;
            Unit unit2 = Unit.INSTANCE;
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsSetLongPollSettings$lambda$295(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> groupsSetSettings(UserId groupId, Boolean messages, Boolean botsCapabilities, Boolean botsStartButton, Boolean botsAddToChat) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.setSettings", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda31
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsSetSettings$lambda$348(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (messages != null) {
            newApiRequest.addParam("messages", messages.booleanValue());
        }
        if (botsCapabilities != null) {
            newApiRequest.addParam("bots_capabilities", botsCapabilities.booleanValue());
        }
        if (botsStartButton != null) {
            newApiRequest.addParam("bots_start_button", botsStartButton.booleanValue());
        }
        if (botsAddToChat != null) {
            newApiRequest.addParam("bots_add_to_chat", botsAddToChat.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsSetSettings$lambda$348(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest groupsSetUserNote$default(GroupsService groupsService, UserId userId, UserId userId2, String str, int i, Object obj) {
        if ((i & 4) != 0) {
            str = null;
        }
        return groupsService.groupsSetUserNote(userId, userId2, str);
    }

    public final VKRequest<BaseBoolInt> groupsSetUserNote(UserId groupId, UserId userId, String note) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.setUserNote", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsSetUserNote$lambda$354(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("user_id", userId);
        if (note != null) {
            newApiRequest.addParam("note", note);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt groupsSetUserNote$lambda$354(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public static /* synthetic */ VKRequest groupsTagAdd$default(GroupsService groupsService, UserId userId, String str, GroupsTagAddTagColor groupsTagAddTagColor, int i, Object obj) {
        if ((i & 4) != 0) {
            groupsTagAddTagColor = null;
        }
        return groupsService.groupsTagAdd(userId, str, groupsTagAddTagColor);
    }

    public final VKRequest<BaseBoolInt> groupsTagAdd(UserId groupId, String tagName, GroupsTagAddTagColor tagColor) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(tagName, "tagName");
        NewApiRequest newApiRequest = new NewApiRequest("groups.tagAdd", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsTagAdd$lambda$357(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("tag_name", tagName);
        if (tagColor != null) {
            newApiRequest.addParam("tag_color", tagColor.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt groupsTagAdd$lambda$357(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public final VKRequest<BaseBoolInt> groupsTagBind(UserId groupId, int tagId, UserId userId, GroupsTagBindAct act) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(userId, "userId");
        Intrinsics.checkNotNullParameter(act, "act");
        NewApiRequest newApiRequest = new NewApiRequest("groups.tagBind", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda49
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsTagBind$lambda$360(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("tag_id", tagId);
        newApiRequest.addParam("user_id", userId);
        newApiRequest.addParam("act", act.getValue());
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt groupsTagBind$lambda$360(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public final VKRequest<BaseBoolInt> groupsTagDelete(UserId groupId, int tagId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.tagDelete", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda17
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsTagDelete$lambda$362(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("tag_id", tagId);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt groupsTagDelete$lambda$362(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public final VKRequest<BaseBoolInt> groupsTagUpdate(UserId groupId, int tagId, String tagName) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(tagName, "tagName");
        NewApiRequest newApiRequest = new NewApiRequest("groups.tagUpdate", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda46
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsTagUpdate$lambda$364(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("tag_id", tagId);
        newApiRequest.addParam("tag_name", tagName);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt groupsTagUpdate$lambda$364(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    public static /* synthetic */ VKRequest groupsToggleMarket$default(GroupsService groupsService, UserId userId, GroupsToggleMarketState groupsToggleMarketState, String str, int i, Object obj) {
        if ((i & 4) != 0) {
            str = null;
        }
        return groupsService.groupsToggleMarket(userId, groupsToggleMarketState, str);
    }

    public final VKRequest<BaseOkResponse> groupsToggleMarket(UserId groupId, GroupsToggleMarketState state, String ref) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        Intrinsics.checkNotNullParameter(state, "state");
        NewApiRequest newApiRequest = new NewApiRequest("groups.toggleMarket", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsToggleMarket$lambda$366(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        newApiRequest.addParam("state", state.getValue());
        if (ref != null) {
            newApiRequest.addParam("ref", ref);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsToggleMarket$lambda$366(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest groupsUnban$default(GroupsService groupsService, UserId userId, UserId userId2, int i, Object obj) {
        if ((i & 2) != 0) {
            userId2 = null;
        }
        return groupsService.groupsUnban(userId, userId2);
    }

    public final VKRequest<BaseOkResponse> groupsUnban(UserId groupId, UserId ownerId) {
        Intrinsics.checkNotNullParameter(groupId, "groupId");
        NewApiRequest newApiRequest = new NewApiRequest("groups.unban", new ApiResponseParser() { // from class: com.vk.sdk.api.groups.GroupsService$$ExternalSyntheticLambda21
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return GroupsService.groupsUnban$lambda$369(jsonElement);
            }
        });
        newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse groupsUnban$lambda$369(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }
}
