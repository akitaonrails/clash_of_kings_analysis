package com.vk.sdk.api.video;

import com.elex.timeline.manager.TimeLineDot;
import com.facebook.GraphRequest;
import com.facebook.share.internal.ShareConstants;
import com.google.firebase.analytics.FirebaseAnalytics;
import com.google.gson.JsonElement;
import com.google.gson.reflect.TypeToken;
import com.vk.api.sdk.requests.VKRequest;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.ApiResponseParser;
import com.vk.sdk.api.GsonHolder;
import com.vk.sdk.api.NewApiRequest;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.base.dto.BaseOkResponse;
import com.vk.sdk.api.video.dto.VideoAddAlbumPrivacy;
import com.vk.sdk.api.video.dto.VideoAddAlbumResponse;
import com.vk.sdk.api.video.dto.VideoEditAlbumPrivacy;
import com.vk.sdk.api.video.dto.VideoGetAlbumsByVideoExtendedResponse;
import com.vk.sdk.api.video.dto.VideoGetAlbumsExtendedResponse;
import com.vk.sdk.api.video.dto.VideoGetAlbumsResponse;
import com.vk.sdk.api.video.dto.VideoGetCommentsExtendedResponse;
import com.vk.sdk.api.video.dto.VideoGetCommentsExtendedSort;
import com.vk.sdk.api.video.dto.VideoGetCommentsResponse;
import com.vk.sdk.api.video.dto.VideoGetCommentsSort;
import com.vk.sdk.api.video.dto.VideoGetResponse;
import com.vk.sdk.api.video.dto.VideoReportCommentReason;
import com.vk.sdk.api.video.dto.VideoReportReason;
import com.vk.sdk.api.video.dto.VideoSaveResult;
import com.vk.sdk.api.video.dto.VideoSearchExtendedFilters;
import com.vk.sdk.api.video.dto.VideoSearchExtendedResponse;
import com.vk.sdk.api.video.dto.VideoSearchExtendedSort;
import com.vk.sdk.api.video.dto.VideoSearchFilters;
import com.vk.sdk.api.video.dto.VideoSearchResponse;
import com.vk.sdk.api.video.dto.VideoSearchSort;
import com.vk.sdk.api.video.dto.VideoVideoAlbumFull;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.Intrinsics;
import org.apache.http.cookie.ClientCookie;
import sfs2x.client.requests.mmo.SetUserPositionRequest;

/* JADX INFO: compiled from: VideoService.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000Ð\u0001\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\b\n\u0002\u0010\u000b\n\u0002\b\u0011\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\b\u0006\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u000e\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0007\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0002\u0018\u00002\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0002J-\u0010\u0003\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\u0006\u0010\b\u001a\u00020\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\u000bJ6\u0010\f\u001a\b\u0012\u0004\u0012\u00020\r0\u00042\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\u00102\u0010\b\u0002\u0010\u0011\u001a\n\u0012\u0004\u0012\u00020\u0013\u0018\u00010\u0012JK\u0010\u0014\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0007\u0018\u00010\u0012¢\u0006\u0002\u0010\u0017Js\u0010\u0018\u001a\b\u0012\u0004\u0012\u00020\u00070\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u00102\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u00122\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u001e\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\u0010¢\u0006\u0002\u0010 J1\u0010!\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010\u000bJ \u0010\"\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0015\u001a\u00020\u00072\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\tJ \u0010#\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010$\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tJy\u0010%\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010'\u001a\u0004\u0018\u00010\u00102\u0010\b\u0002\u0010(\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u00122\u0010\b\u0002\u0010)\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u00122\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010+\u001a\u0004\u0018\u00010\u001c¢\u0006\u0002\u0010,J:\u0010-\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0015\u001a\u00020\u00072\u0006\u0010\u000f\u001a\u00020\u00102\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u0010\u0011\u001a\n\u0012\u0004\u0012\u00020.\u0018\u00010\u0012J>\u0010/\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010$\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u00102\u0010\b\u0002\u0010\u001a\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u0012Je\u00100\u001a\b\u0012\u0004\u0012\u0002010\u00042\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\u0010\b\u0002\u00102\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u00122\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u00105\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u0012¢\u0006\u0002\u00106J \u00107\u001a\b\u0012\u0004\u0012\u0002080\u00042\u0006\u0010\u0015\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tJA\u00109\u001a\b\u0012\u0004\u0012\u00020:0\u00042\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010;\u001a\u0004\u0018\u00010\u001c¢\u0006\u0002\u0010<J3\u0010=\u001a\u000e\u0012\n\u0012\b\u0012\u0004\u0012\u00020\u00070\u00120\u00042\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010>J-\u0010?\u001a\b\u0012\u0004\u0012\u00020@0\u00042\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010>JA\u0010A\u001a\b\u0012\u0004\u0012\u00020B0\u00042\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010;\u001a\u0004\u0018\u00010\u001c¢\u0006\u0002\u0010<Js\u0010C\u001a\b\u0012\u0004\u0012\u00020D0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010E\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010F\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010G\u001a\u0004\u0018\u00010H2\u0010\b\u0002\u00105\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u0012¢\u0006\u0002\u0010IJs\u0010J\u001a\b\u0012\u0004\u0012\u00020K0\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010E\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010F\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010G\u001a\u0004\u0018\u00010L2\u0010\b\u0002\u00105\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u0012¢\u0006\u0002\u0010MJK\u0010N\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010\u0016\u001a\n\u0012\u0004\u0012\u00020\u0007\u0018\u00010\u0012¢\u0006\u0002\u0010\u0017J=\u0010O\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0015\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010P\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010Q\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010RJi\u0010S\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010T\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010U\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010V\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010W\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010XJ@\u0010Y\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\b\u001a\u00020\t2\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010Z\u001a\u0004\u0018\u00010[2\n\b\u0002\u0010\\\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010]\u001a\u0004\u0018\u00010\u0010J(\u0010^\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\b\u001a\u00020\t2\u0006\u0010$\u001a\u00020\u00072\n\b\u0002\u0010Z\u001a\u0004\u0018\u00010_J \u0010`\u001a\b\u0012\u0004\u0012\u00020\u00050\u00042\u0006\u0010\u0006\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tJ \u0010a\u001a\b\u0012\u0004\u0012\u00020b0\u00042\u0006\u0010$\u001a\u00020\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\tJ\u00ad\u0001\u0010c\u001a\b\u0012\u0004\u0012\u00020d0\u00042\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010e\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010f\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010g\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010h\u001a\u0004\u0018\u00010\u00102\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00072\u0010\b\u0002\u0010(\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u00122\u0010\b\u0002\u0010)\u001a\n\u0012\u0004\u0012\u00020\u0010\u0018\u00010\u00122\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010+\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010i\u001a\u0004\u0018\u00010\u001c¢\u0006\u0002\u0010jJ\u008b\u0001\u0010k\u001a\b\u0012\u0004\u0012\u00020l0\u00042\u0006\u0010m\u001a\u00020\u00102\n\b\u0002\u0010G\u001a\u0004\u0018\u00010n2\n\b\u0002\u0010o\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010p\u001a\u0004\u0018\u00010\u001c2\u0010\b\u0002\u0010q\u001a\n\u0012\u0004\u0012\u00020r\u0018\u00010\u00122\n\b\u0002\u0010s\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010t\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010u\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010vJ\u008b\u0001\u0010w\u001a\b\u0012\u0004\u0012\u00020x0\u00042\u0006\u0010m\u001a\u00020\u00102\n\b\u0002\u0010G\u001a\u0004\u0018\u00010y2\n\b\u0002\u0010o\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010p\u001a\u0004\u0018\u00010\u001c2\u0010\b\u0002\u0010q\u001a\n\u0012\u0004\u0012\u00020z\u0018\u00010\u00122\n\b\u0002\u0010s\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u00104\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010t\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010u\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u00103\u001a\u0004\u0018\u00010\u0007¢\u0006\u0002\u0010{¨\u0006|"}, d2 = {"Lcom/vk/sdk/api/video/VideoService;", "", "()V", "videoAdd", "Lcom/vk/api/sdk/requests/VKRequest;", "Lcom/vk/sdk/api/base/dto/BaseOkResponse;", "videoId", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "targetId", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "videoAddAlbum", "Lcom/vk/sdk/api/video/dto/VideoAddAlbumResponse;", "groupId", "title", "", ShareConstants.WEB_DIALOG_PARAM_PRIVACY, "", "Lcom/vk/sdk/api/video/dto/VideoAddAlbumPrivacy;", "videoAddToAlbum", "albumId", "albumIds", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "videoCreateComment", "message", "attachments", "fromGroup", "", "replyToComment", "stickerId", "guid", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/String;)Lcom/vk/api/sdk/requests/VKRequest;", "videoDelete", "videoDeleteAlbum", "videoDeleteComment", TimeLineDot.COMMENT_ID, "videoEdit", "name", "desc", "privacyView", "privacyComment", "noComments", "repeat", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/String;Ljava/lang/String;Ljava/util/List;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "videoEditAlbum", "Lcom/vk/sdk/api/video/dto/VideoEditAlbumPrivacy;", "videoEditComment", "videoGet", "Lcom/vk/sdk/api/video/dto/VideoGetResponse;", "videos", "count", "offset", GraphRequest.FIELDS_PARAM, "(Lcom/vk/dto/common/id/UserId;Ljava/util/List;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "videoGetAlbumById", "Lcom/vk/sdk/api/video/dto/VideoVideoAlbumFull;", "videoGetAlbums", "Lcom/vk/sdk/api/video/dto/VideoGetAlbumsResponse;", "needSystem", "(Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "videoGetAlbumsByVideo", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "videoGetAlbumsByVideoExtended", "Lcom/vk/sdk/api/video/dto/VideoGetAlbumsByVideoExtendedResponse;", "videoGetAlbumsExtended", "Lcom/vk/sdk/api/video/dto/VideoGetAlbumsExtendedResponse;", "videoGetComments", "Lcom/vk/sdk/api/video/dto/VideoGetCommentsResponse;", "needLikes", "startCommentId", "sort", "Lcom/vk/sdk/api/video/dto/VideoGetCommentsSort;", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/video/dto/VideoGetCommentsSort;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "videoGetCommentsExtended", "Lcom/vk/sdk/api/video/dto/VideoGetCommentsExtendedResponse;", "Lcom/vk/sdk/api/video/dto/VideoGetCommentsExtendedSort;", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/video/dto/VideoGetCommentsExtendedSort;Ljava/util/List;)Lcom/vk/api/sdk/requests/VKRequest;", "videoRemoveFromAlbum", "videoReorderAlbums", "before", "after", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "videoReorderVideos", "beforeOwnerId", "beforeVideoId", "afterOwnerId", "afterVideoId", "(Lcom/vk/dto/common/id/UserId;ILjava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "videoReport", "reason", "Lcom/vk/sdk/api/video/dto/VideoReportReason;", ClientCookie.COMMENT_ATTR, "searchQuery", "videoReportComment", "Lcom/vk/sdk/api/video/dto/VideoReportCommentReason;", "videoRestore", "videoRestoreComment", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "videoSave", "Lcom/vk/sdk/api/video/dto/VideoSaveResult;", "description", "isPrivate", "wallpost", "link", "compression", "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/String;Lcom/vk/dto/common/id/UserId;Ljava/lang/Integer;Ljava/util/List;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Boolean;Ljava/lang/Boolean;)Lcom/vk/api/sdk/requests/VKRequest;", "videoSearch", "Lcom/vk/sdk/api/video/dto/VideoSearchResponse;", SetUserPositionRequest.KEY_PLUS_ITEM_LIST, "Lcom/vk/sdk/api/video/dto/VideoSearchSort;", "hd", "adult", "filters", "Lcom/vk/sdk/api/video/dto/VideoSearchFilters;", "searchOwn", "longer", "shorter", "(Ljava/lang/String;Lcom/vk/sdk/api/video/dto/VideoSearchSort;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "videoSearchExtended", "Lcom/vk/sdk/api/video/dto/VideoSearchExtendedResponse;", "Lcom/vk/sdk/api/video/dto/VideoSearchExtendedSort;", "Lcom/vk/sdk/api/video/dto/VideoSearchExtendedFilters;", "(Ljava/lang/String;Lcom/vk/sdk/api/video/dto/VideoSearchExtendedSort;Ljava/lang/Integer;Ljava/lang/Boolean;Ljava/util/List;Ljava/lang/Boolean;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;Ljava/lang/Integer;)Lcom/vk/api/sdk/requests/VKRequest;", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VideoService {
    public static /* synthetic */ VKRequest videoAdd$default(VideoService videoService, int i, UserId userId, Integer num, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            num = null;
        }
        return videoService.videoAdd(i, userId, num);
    }

    public final VKRequest<BaseOkResponse> videoAdd(int videoId, UserId ownerId, Integer targetId) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.add", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda0
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoAdd$lambda$0(jsonElement);
            }
        });
        newApiRequest.addParam("video_id", videoId);
        newApiRequest.addParam("owner_id", ownerId);
        if (targetId != null) {
            newApiRequest.addParam("target_id", targetId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoAdd$lambda$0(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest videoAddAlbum$default(VideoService videoService, UserId userId, String str, List list, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            str = null;
        }
        if ((i & 4) != 0) {
            list = null;
        }
        return videoService.videoAddAlbum(userId, str, list);
    }

    public final VKRequest<VideoAddAlbumResponse> videoAddAlbum(UserId groupId, String title, List<? extends VideoAddAlbumPrivacy> privacy) {
        ArrayList arrayList;
        NewApiRequest newApiRequest = new NewApiRequest("video.addAlbum", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda5
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoAddAlbum$lambda$3(jsonElement);
            }
        });
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (title != null) {
            newApiRequest.addParam("title", title);
        }
        if (privacy != null) {
            List<? extends VideoAddAlbumPrivacy> list = privacy;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((VideoAddAlbumPrivacy) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(ShareConstants.WEB_DIALOG_PARAM_PRIVACY, (Iterable<?>) arrayList);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoAddAlbumResponse videoAddAlbum$lambda$3(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoAddAlbumResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoAddAlbumResponse.class);
    }

    public final VKRequest<BaseOkResponse> videoAddToAlbum(UserId ownerId, int videoId, Integer targetId, Integer albumId, List<Integer> albumIds) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.addToAlbum", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda10
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoAddToAlbum$lambda$9(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("video_id", videoId);
        if (targetId != null) {
            newApiRequest.addParam("target_id", targetId.intValue());
        }
        if (albumId != null) {
            newApiRequest.addParam("album_id", albumId.intValue());
        }
        if (albumIds != null) {
            newApiRequest.addParam("album_ids", albumIds);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoAddToAlbum$lambda$9(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<Integer> videoCreateComment(int videoId, UserId ownerId, String message, List<String> attachments, Boolean fromGroup, Integer replyToComment, Integer stickerId, String guid) {
        NewApiRequest newApiRequest = new NewApiRequest("video.createComment", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda2
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoCreateComment$lambda$14(jsonElement);
            }
        });
        newApiRequest.addParam("video_id", videoId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (message != null) {
            newApiRequest.addParam("message", message);
        }
        if (attachments != null) {
            newApiRequest.addParam("attachments", attachments);
        }
        if (fromGroup != null) {
            newApiRequest.addParam("from_group", fromGroup.booleanValue());
        }
        if (replyToComment != null) {
            newApiRequest.addParam("reply_to_comment", replyToComment.intValue());
        }
        if (stickerId != null) {
            newApiRequest.addParam("sticker_id", stickerId.intValue());
        }
        if (guid != null) {
            newApiRequest.addParam("guid", guid);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final Integer videoCreateComment$lambda$14(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (Integer) GsonHolder.INSTANCE.getGson().fromJson(it, Integer.TYPE);
    }

    public static /* synthetic */ VKRequest videoDelete$default(VideoService videoService, int i, UserId userId, Integer num, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        if ((i2 & 4) != 0) {
            num = null;
        }
        return videoService.videoDelete(i, userId, num);
    }

    public final VKRequest<BaseOkResponse> videoDelete(int videoId, UserId ownerId, Integer targetId) {
        NewApiRequest newApiRequest = new NewApiRequest("video.delete", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda22
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoDelete$lambda$23(jsonElement);
            }
        });
        newApiRequest.addParam("video_id", videoId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (targetId != null) {
            newApiRequest.addParam("target_id", targetId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoDelete$lambda$23(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest videoDeleteAlbum$default(VideoService videoService, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        return videoService.videoDeleteAlbum(i, userId);
    }

    public final VKRequest<BaseOkResponse> videoDeleteAlbum(int albumId, UserId groupId) {
        NewApiRequest newApiRequest = new NewApiRequest("video.deleteAlbum", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda3
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoDeleteAlbum$lambda$27(jsonElement);
            }
        });
        newApiRequest.addParam("album_id", albumId);
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoDeleteAlbum$lambda$27(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest videoDeleteComment$default(VideoService videoService, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        return videoService.videoDeleteComment(i, userId);
    }

    public final VKRequest<BaseOkResponse> videoDeleteComment(int commentId, UserId ownerId) {
        NewApiRequest newApiRequest = new NewApiRequest("video.deleteComment", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda18
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoDeleteComment$lambda$30(jsonElement);
            }
        });
        newApiRequest.addParam("comment_id", commentId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoDeleteComment$lambda$30(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> videoEdit(int videoId, UserId ownerId, String name, String desc, List<String> privacyView, List<String> privacyComment, Boolean noComments, Boolean repeat) {
        NewApiRequest newApiRequest = new NewApiRequest("video.edit", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda24
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoEdit$lambda$33(jsonElement);
            }
        });
        newApiRequest.addParam("video_id", videoId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (name != null) {
            newApiRequest.addParam("name", name);
        }
        if (desc != null) {
            newApiRequest.addParam("desc", desc);
        }
        if (privacyView != null) {
            newApiRequest.addParam("privacy_view", privacyView);
        }
        if (privacyComment != null) {
            newApiRequest.addParam("privacy_comment", privacyComment);
        }
        if (noComments != null) {
            newApiRequest.addParam("no_comments", noComments.booleanValue());
        }
        if (repeat != null) {
            newApiRequest.addParam("repeat", repeat.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoEdit$lambda$33(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest videoEditAlbum$default(VideoService videoService, int i, String str, UserId userId, List list, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            userId = null;
        }
        if ((i2 & 8) != 0) {
            list = null;
        }
        return videoService.videoEditAlbum(i, str, userId, list);
    }

    public final VKRequest<BaseOkResponse> videoEditAlbum(int albumId, String title, UserId groupId, List<? extends VideoEditAlbumPrivacy> privacy) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(title, "title");
        NewApiRequest newApiRequest = new NewApiRequest("video.editAlbum", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda27
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoEditAlbum$lambda$42(jsonElement);
            }
        });
        newApiRequest.addParam("album_id", albumId);
        newApiRequest.addParam("title", title);
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (privacy != null) {
            List<? extends VideoEditAlbumPrivacy> list = privacy;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((VideoEditAlbumPrivacy) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam(ShareConstants.WEB_DIALOG_PARAM_PRIVACY, (Iterable<?>) arrayList);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoEditAlbum$lambda$42(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest videoEditComment$default(VideoService videoService, int i, UserId userId, String str, List list, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        if ((i2 & 4) != 0) {
            str = null;
        }
        if ((i2 & 8) != 0) {
            list = null;
        }
        return videoService.videoEditComment(i, userId, str, list);
    }

    public final VKRequest<BaseOkResponse> videoEditComment(int commentId, UserId ownerId, String message, List<String> attachments) {
        NewApiRequest newApiRequest = new NewApiRequest("video.editComment", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda4
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoEditComment$lambda$47(jsonElement);
            }
        });
        newApiRequest.addParam("comment_id", commentId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (message != null) {
            newApiRequest.addParam("message", message);
        }
        if (attachments != null) {
            newApiRequest.addParam("attachments", attachments);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoEditComment$lambda$47(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest videoGet$default(VideoService videoService, UserId userId, List list, Integer num, Integer num2, Integer num3, List list2, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            list = null;
        }
        if ((i & 4) != 0) {
            num = null;
        }
        if ((i & 8) != 0) {
            num2 = null;
        }
        if ((i & 16) != 0) {
            num3 = null;
        }
        if ((i & 32) != 0) {
            list2 = null;
        }
        return videoService.videoGet(userId, list, num, num2, num3, list2);
    }

    public final VKRequest<VideoGetResponse> videoGet(UserId ownerId, List<String> videos, Integer albumId, Integer count, Integer offset, List<String> fields) {
        NewApiRequest newApiRequest = new NewApiRequest("video.get", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda26
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGet$lambda$52(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (videos != null) {
            newApiRequest.addParam("videos", videos);
        }
        if (albumId != null) {
            newApiRequest.addParam("album_id", albumId.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (fields != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, fields);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoGetResponse videoGet$lambda$52(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoGetResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoGetResponse.class);
    }

    public static /* synthetic */ VKRequest videoGetAlbumById$default(VideoService videoService, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        return videoService.videoGetAlbumById(i, userId);
    }

    public final VKRequest<VideoVideoAlbumFull> videoGetAlbumById(int albumId, UserId ownerId) {
        NewApiRequest newApiRequest = new NewApiRequest("video.getAlbumById", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda11
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGetAlbumById$lambda$60(jsonElement);
            }
        });
        newApiRequest.addParam("album_id", albumId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoVideoAlbumFull videoGetAlbumById$lambda$60(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoVideoAlbumFull) GsonHolder.INSTANCE.getGson().fromJson(it, VideoVideoAlbumFull.class);
    }

    public static /* synthetic */ VKRequest videoGetAlbums$default(VideoService videoService, UserId userId, Integer num, Integer num2, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            num2 = null;
        }
        if ((i & 8) != 0) {
            bool = null;
        }
        return videoService.videoGetAlbums(userId, num, num2, bool);
    }

    public final VKRequest<VideoGetAlbumsResponse> videoGetAlbums(UserId ownerId, Integer offset, Integer count, Boolean needSystem) {
        NewApiRequest newApiRequest = new NewApiRequest("video.getAlbums", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda9
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGetAlbums$lambda$63(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (needSystem != null) {
            newApiRequest.addParam("need_system", needSystem.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoGetAlbumsResponse videoGetAlbums$lambda$63(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoGetAlbumsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoGetAlbumsResponse.class);
    }

    public static /* synthetic */ VKRequest videoGetAlbumsExtended$default(VideoService videoService, UserId userId, Integer num, Integer num2, Boolean bool, int i, Object obj) {
        if ((i & 1) != 0) {
            userId = null;
        }
        if ((i & 2) != 0) {
            num = null;
        }
        if ((i & 4) != 0) {
            num2 = null;
        }
        if ((i & 8) != 0) {
            bool = null;
        }
        return videoService.videoGetAlbumsExtended(userId, num, num2, bool);
    }

    public final VKRequest<VideoGetAlbumsExtendedResponse> videoGetAlbumsExtended(UserId ownerId, Integer offset, Integer count, Boolean needSystem) {
        NewApiRequest newApiRequest = new NewApiRequest("video.getAlbums", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda14
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGetAlbumsExtended$lambda$69(jsonElement);
            }
        });
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        newApiRequest.addParam("extended", true);
        if (needSystem != null) {
            newApiRequest.addParam("need_system", needSystem.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoGetAlbumsExtendedResponse videoGetAlbumsExtended$lambda$69(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoGetAlbumsExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoGetAlbumsExtendedResponse.class);
    }

    public static /* synthetic */ VKRequest videoGetAlbumsByVideo$default(VideoService videoService, UserId userId, int i, Integer num, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            num = null;
        }
        return videoService.videoGetAlbumsByVideo(userId, i, num);
    }

    public final VKRequest<List<Integer>> videoGetAlbumsByVideo(UserId ownerId, int videoId, Integer targetId) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.getAlbumsByVideo", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda12
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGetAlbumsByVideo$lambda$75(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("video_id", videoId);
        if (targetId != null) {
            newApiRequest.addParam("target_id", targetId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final List videoGetAlbumsByVideo$lambda$75(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (List) GsonHolder.INSTANCE.getGson().fromJson(it, new TypeToken<List<? extends Integer>>() { // from class: com.vk.sdk.api.video.VideoService$videoGetAlbumsByVideo$1$typeToken$1
        }.getType());
    }

    public static /* synthetic */ VKRequest videoGetAlbumsByVideoExtended$default(VideoService videoService, UserId userId, int i, Integer num, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            num = null;
        }
        return videoService.videoGetAlbumsByVideoExtended(userId, i, num);
    }

    public final VKRequest<VideoGetAlbumsByVideoExtendedResponse> videoGetAlbumsByVideoExtended(UserId ownerId, int videoId, Integer targetId) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.getAlbumsByVideo", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda6
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGetAlbumsByVideoExtended$lambda$78(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("video_id", videoId);
        if (targetId != null) {
            newApiRequest.addParam("target_id", targetId.intValue());
        }
        newApiRequest.addParam("extended", true);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoGetAlbumsByVideoExtendedResponse videoGetAlbumsByVideoExtended$lambda$78(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoGetAlbumsByVideoExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoGetAlbumsByVideoExtendedResponse.class);
    }

    public final VKRequest<VideoGetCommentsResponse> videoGetComments(int videoId, UserId ownerId, Boolean needLikes, Integer startCommentId, Integer offset, Integer count, VideoGetCommentsSort sort, List<String> fields) {
        NewApiRequest newApiRequest = new NewApiRequest("video.getComments", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda15
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGetComments$lambda$81(jsonElement);
            }
        });
        newApiRequest.addParam("video_id", videoId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (needLikes != null) {
            newApiRequest.addParam("need_likes", needLikes.booleanValue());
        }
        if (startCommentId != null) {
            newApiRequest.addParam("start_comment_id", startCommentId.intValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (sort != null) {
            newApiRequest.addParam("sort", sort.getValue());
        }
        if (fields != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, fields);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoGetCommentsResponse videoGetComments$lambda$81(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoGetCommentsResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoGetCommentsResponse.class);
    }

    public final VKRequest<VideoGetCommentsExtendedResponse> videoGetCommentsExtended(int videoId, UserId ownerId, Boolean needLikes, Integer startCommentId, Integer offset, Integer count, VideoGetCommentsExtendedSort sort, List<String> fields) {
        NewApiRequest newApiRequest = new NewApiRequest("video.getComments", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda1
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoGetCommentsExtended$lambda$90(jsonElement);
            }
        });
        newApiRequest.addParam("video_id", videoId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (needLikes != null) {
            newApiRequest.addParam("need_likes", needLikes.booleanValue());
        }
        if (startCommentId != null) {
            newApiRequest.addParam("start_comment_id", startCommentId.intValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        if (sort != null) {
            newApiRequest.addParam("sort", sort.getValue());
        }
        newApiRequest.addParam("extended", true);
        if (fields != null) {
            newApiRequest.addParam(GraphRequest.FIELDS_PARAM, fields);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoGetCommentsExtendedResponse videoGetCommentsExtended$lambda$90(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoGetCommentsExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoGetCommentsExtendedResponse.class);
    }

    public final VKRequest<BaseOkResponse> videoRemoveFromAlbum(UserId ownerId, int videoId, Integer targetId, Integer albumId, List<Integer> albumIds) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.removeFromAlbum", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda17
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoRemoveFromAlbum$lambda$99(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("video_id", videoId);
        if (targetId != null) {
            newApiRequest.addParam("target_id", targetId.intValue());
        }
        if (albumId != null) {
            newApiRequest.addParam("album_id", albumId.intValue());
        }
        if (albumIds != null) {
            newApiRequest.addParam("album_ids", albumIds);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoRemoveFromAlbum$lambda$99(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest videoReorderAlbums$default(VideoService videoService, int i, UserId userId, Integer num, Integer num2, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        if ((i2 & 4) != 0) {
            num = null;
        }
        if ((i2 & 8) != 0) {
            num2 = null;
        }
        return videoService.videoReorderAlbums(i, userId, num, num2);
    }

    public final VKRequest<BaseOkResponse> videoReorderAlbums(int albumId, UserId ownerId, Integer before, Integer after) {
        NewApiRequest newApiRequest = new NewApiRequest("video.reorderAlbums", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda13
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoReorderAlbums$lambda$104(jsonElement);
            }
        });
        newApiRequest.addParam("album_id", albumId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        if (before != null) {
            newApiRequest.addParam("before", before.intValue());
        }
        if (after != null) {
            newApiRequest.addParam("after", after.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoReorderAlbums$lambda$104(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> videoReorderVideos(UserId ownerId, int videoId, Integer targetId, Integer albumId, Integer beforeOwnerId, Integer beforeVideoId, Integer afterOwnerId, Integer afterVideoId) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.reorderVideos", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda16
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoReorderVideos$lambda$109(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("video_id", videoId);
        if (targetId != null) {
            newApiRequest.addParam("target_id", targetId.intValue());
        }
        if (albumId != null) {
            newApiRequest.addParam("album_id", albumId.intValue());
        }
        if (beforeOwnerId != null) {
            newApiRequest.addParam("before_owner_id", beforeOwnerId.intValue());
        }
        if (beforeVideoId != null) {
            newApiRequest.addParam("before_video_id", beforeVideoId.intValue());
        }
        if (afterOwnerId != null) {
            newApiRequest.addParam("after_owner_id", afterOwnerId.intValue());
        }
        if (afterVideoId != null) {
            newApiRequest.addParam("after_video_id", afterVideoId.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoReorderVideos$lambda$109(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public final VKRequest<BaseOkResponse> videoReport(UserId ownerId, int videoId, VideoReportReason reason, String comment, String searchQuery) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.report", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda21
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoReport$lambda$117(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("video_id", videoId);
        if (reason != null) {
            newApiRequest.addParam("reason", reason.getValue());
        }
        if (comment != null) {
            newApiRequest.addParam(ClientCookie.COMMENT_ATTR, comment);
        }
        if (searchQuery != null) {
            newApiRequest.addParam("search_query", searchQuery);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoReport$lambda$117(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest videoReportComment$default(VideoService videoService, UserId userId, int i, VideoReportCommentReason videoReportCommentReason, int i2, Object obj) {
        if ((i2 & 4) != 0) {
            videoReportCommentReason = null;
        }
        return videoService.videoReportComment(userId, i, videoReportCommentReason);
    }

    public final VKRequest<BaseOkResponse> videoReportComment(UserId ownerId, int commentId, VideoReportCommentReason reason) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        NewApiRequest newApiRequest = new NewApiRequest("video.reportComment", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda20
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoReportComment$lambda$122(jsonElement);
            }
        });
        newApiRequest.addParam("owner_id", ownerId);
        newApiRequest.addParam("comment_id", commentId);
        if (reason != null) {
            newApiRequest.addParam("reason", reason.getValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoReportComment$lambda$122(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest videoRestore$default(VideoService videoService, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        return videoService.videoRestore(i, userId);
    }

    public final VKRequest<BaseOkResponse> videoRestore(int videoId, UserId ownerId) {
        NewApiRequest newApiRequest = new NewApiRequest("video.restore", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda23
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoRestore$lambda$125(jsonElement);
            }
        });
        newApiRequest.addParam("video_id", videoId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseOkResponse videoRestore$lambda$125(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseOkResponse) GsonHolder.INSTANCE.getGson().fromJson(it, BaseOkResponse.class);
    }

    public static /* synthetic */ VKRequest videoRestoreComment$default(VideoService videoService, int i, UserId userId, int i2, Object obj) {
        if ((i2 & 2) != 0) {
            userId = null;
        }
        return videoService.videoRestoreComment(i, userId);
    }

    public final VKRequest<BaseBoolInt> videoRestoreComment(int commentId, UserId ownerId) {
        NewApiRequest newApiRequest = new NewApiRequest("video.restoreComment", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda8
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoRestoreComment$lambda$128(jsonElement);
            }
        });
        newApiRequest.addParam("comment_id", commentId);
        if (ownerId != null) {
            newApiRequest.addParam("owner_id", ownerId);
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final BaseBoolInt videoRestoreComment$lambda$128(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (BaseBoolInt) GsonHolder.INSTANCE.getGson().fromJson(it, BaseBoolInt.class);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public static /* synthetic */ VKRequest videoSave$default(VideoService videoService, String str, String str2, Boolean bool, Boolean bool2, String str3, UserId userId, Integer num, List list, List list2, Boolean bool3, Boolean bool4, Boolean bool5, int i, Object obj) {
        if ((i & 1) != 0) {
            str = null;
        }
        if ((i & 2) != 0) {
            str2 = null;
        }
        if ((i & 4) != 0) {
            bool = null;
        }
        if ((i & 8) != 0) {
            bool2 = null;
        }
        if ((i & 16) != 0) {
            str3 = null;
        }
        if ((i & 32) != 0) {
            userId = null;
        }
        if ((i & 64) != 0) {
            num = null;
        }
        if ((i & 128) != 0) {
            list = null;
        }
        if ((i & 256) != 0) {
            list2 = null;
        }
        if ((i & 512) != 0) {
            bool3 = null;
        }
        if ((i & 1024) != 0) {
            bool4 = null;
        }
        if ((i & 2048) != 0) {
            bool5 = null;
        }
        return videoService.videoSave(str, str2, bool, bool2, str3, userId, num, list, list2, bool3, bool4, bool5);
    }

    public final VKRequest<VideoSaveResult> videoSave(String name, String description, Boolean isPrivate, Boolean wallpost, String link, UserId groupId, Integer albumId, List<String> privacyView, List<String> privacyComment, Boolean noComments, Boolean repeat, Boolean compression) {
        NewApiRequest newApiRequest = new NewApiRequest("video.save", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda19
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoSave$lambda$131(jsonElement);
            }
        });
        if (name != null) {
            newApiRequest.addParam("name", name);
        }
        if (description != null) {
            newApiRequest.addParam("description", description);
        }
        if (isPrivate != null) {
            newApiRequest.addParam("is_private", isPrivate.booleanValue());
        }
        if (wallpost != null) {
            newApiRequest.addParam("wallpost", wallpost.booleanValue());
        }
        if (link != null) {
            newApiRequest.addParam("link", link);
        }
        if (groupId != null) {
            newApiRequest.addParam(FirebaseAnalytics.Param.GROUP_ID, groupId);
        }
        if (albumId != null) {
            newApiRequest.addParam("album_id", albumId.intValue());
        }
        if (privacyView != null) {
            newApiRequest.addParam("privacy_view", privacyView);
        }
        if (privacyComment != null) {
            newApiRequest.addParam("privacy_comment", privacyComment);
        }
        if (noComments != null) {
            newApiRequest.addParam("no_comments", noComments.booleanValue());
        }
        if (repeat != null) {
            newApiRequest.addParam("repeat", repeat.booleanValue());
        }
        if (compression != null) {
            newApiRequest.addParam("compression", compression.booleanValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoSaveResult videoSave$lambda$131(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoSaveResult) GsonHolder.INSTANCE.getGson().fromJson(it, VideoSaveResult.class);
    }

    public final VKRequest<VideoSearchResponse> videoSearch(String q, VideoSearchSort sort, Integer hd, Boolean adult, List<? extends VideoSearchFilters> filters, Boolean searchOwn, Integer offset, Integer longer, Integer shorter, Integer count) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(q, "q");
        NewApiRequest newApiRequest = new NewApiRequest("video.search", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda25
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoSearch$lambda$145(jsonElement);
            }
        });
        newApiRequest.addParam(SetUserPositionRequest.KEY_PLUS_ITEM_LIST, q);
        if (sort != null) {
            newApiRequest.addParam("sort", sort.getValue());
        }
        if (hd != null) {
            newApiRequest.addParam("hd", hd.intValue());
        }
        if (adult != null) {
            newApiRequest.addParam("adult", adult.booleanValue());
        }
        if (filters != null) {
            List<? extends VideoSearchFilters> list = filters;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((VideoSearchFilters) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam("filters", (Iterable<?>) arrayList);
        }
        if (searchOwn != null) {
            newApiRequest.addParam("search_own", searchOwn.booleanValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (longer != null) {
            newApiRequest.addParam("longer", longer.intValue());
        }
        if (shorter != null) {
            newApiRequest.addParam("shorter", shorter.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoSearchResponse videoSearch$lambda$145(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoSearchResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoSearchResponse.class);
    }

    public final VKRequest<VideoSearchExtendedResponse> videoSearchExtended(String q, VideoSearchExtendedSort sort, Integer hd, Boolean adult, List<? extends VideoSearchExtendedFilters> filters, Boolean searchOwn, Integer offset, Integer longer, Integer shorter, Integer count) {
        ArrayList arrayList;
        Intrinsics.checkNotNullParameter(q, "q");
        NewApiRequest newApiRequest = new NewApiRequest("video.search", new ApiResponseParser() { // from class: com.vk.sdk.api.video.VideoService$$ExternalSyntheticLambda7
            @Override // com.vk.sdk.api.ApiResponseParser
            public final Object parseResponse(JsonElement jsonElement) {
                return VideoService.videoSearchExtended$lambda$157(jsonElement);
            }
        });
        newApiRequest.addParam(SetUserPositionRequest.KEY_PLUS_ITEM_LIST, q);
        if (sort != null) {
            newApiRequest.addParam("sort", sort.getValue());
        }
        if (hd != null) {
            newApiRequest.addParam("hd", hd.intValue());
        }
        if (adult != null) {
            newApiRequest.addParam("adult", adult.booleanValue());
        }
        if (filters != null) {
            List<? extends VideoSearchExtendedFilters> list = filters;
            ArrayList arrayList2 = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList2.add(((VideoSearchExtendedFilters) it.next()).getValue());
            }
            arrayList = arrayList2;
        } else {
            arrayList = null;
        }
        if (arrayList != null) {
            newApiRequest.addParam("filters", (Iterable<?>) arrayList);
        }
        if (searchOwn != null) {
            newApiRequest.addParam("search_own", searchOwn.booleanValue());
        }
        if (offset != null) {
            newApiRequest.addParam("offset", offset.intValue());
        }
        if (longer != null) {
            newApiRequest.addParam("longer", longer.intValue());
        }
        if (shorter != null) {
            newApiRequest.addParam("shorter", shorter.intValue());
        }
        if (count != null) {
            newApiRequest.addParam("count", count.intValue());
        }
        newApiRequest.addParam("extended", true);
        return newApiRequest;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static final VideoSearchExtendedResponse videoSearchExtended$lambda$157(JsonElement it) {
        Intrinsics.checkNotNullParameter(it, "it");
        return (VideoSearchExtendedResponse) GsonHolder.INSTANCE.getGson().fromJson(it, VideoSearchExtendedResponse.class);
    }
}
