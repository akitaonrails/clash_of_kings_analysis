package com.vk.sdk.api.stories.dto;

import com.google.gson.annotations.SerializedName;
import com.vk.dto.common.id.UserId;
import com.vk.sdk.api.base.dto.BaseBoolInt;
import com.vk.sdk.api.photos.dto.PhotosPhoto;
import com.vk.sdk.api.video.dto.VideoVideo;
import kotlin.Metadata;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;

/* JADX INFO: compiled from: StoriesStory.kt */
/* JADX INFO: loaded from: classes6.dex */
@Metadata(d1 = {"\u0000V\n\u0002\u0018\u0002\n\u0002\u0010\u0000\n\u0000\n\u0002\u0010\b\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u000b\n\u0002\b\b\n\u0002\u0018\u0002\n\u0002\b\u0005\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\\\b\u0086\b\u0018\u00002\u00020\u0001Bý\u0002\u0012\u0006\u0010\u0002\u001a\u00020\u0003\u0012\u0006\u0010\u0004\u001a\u00020\u0005\u0012\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\r\u0012\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u0016\u0012\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u0000\u0012\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u001c\u0012\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u001e\u0012\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!\u0012\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#\u0012\n\b\u0002\u0010$\u001a\u0004\u0018\u00010%\u0012\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010'\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\t\u0012\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u0007\u0012\n\b\u0002\u0010+\u001a\u0004\u0018\u00010\u0003\u0012\n\b\u0002\u0010,\u001a\u0004\u0018\u00010\r¢\u0006\u0002\u0010-J\t\u0010[\u001a\u00020\u0003HÆ\u0003J\u0010\u0010\\\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u0010\u0010]\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u000b\u0010^\u001a\u0004\u0018\u00010\tHÆ\u0003J\u0010\u0010_\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u00109J\u0010\u0010`\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u00109J\u000b\u0010a\u001a\u0004\u0018\u00010\u0016HÆ\u0003J\u000b\u0010b\u001a\u0004\u0018\u00010\u0000HÆ\u0003J\u000b\u0010c\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0010\u0010d\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u0010\u0010e\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\t\u0010f\u001a\u00020\u0005HÆ\u0003J\u000b\u0010g\u001a\u0004\u0018\u00010\u001cHÆ\u0003J\u000b\u0010h\u001a\u0004\u0018\u00010\u001eHÆ\u0003J\u000b\u0010i\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010j\u001a\u0004\u0018\u00010!HÆ\u0003J\u000b\u0010k\u001a\u0004\u0018\u00010#HÆ\u0003J\u000b\u0010l\u001a\u0004\u0018\u00010%HÆ\u0003J\u0010\u0010m\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u000b\u0010n\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010o\u001a\u0004\u0018\u00010\tHÆ\u0003J\u0010\u0010p\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u000b\u0010q\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u000b\u0010r\u001a\u0004\u0018\u00010\u0007HÆ\u0003J\u0010\u0010s\u001a\u0004\u0018\u00010\u0003HÆ\u0003¢\u0006\u0002\u00101J\u0010\u0010t\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u00109J\u000b\u0010u\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010v\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010w\u001a\u0004\u0018\u00010\tHÆ\u0003J\u0010\u0010x\u001a\u0004\u0018\u00010\rHÆ\u0003¢\u0006\u0002\u00109J\u000b\u0010y\u001a\u0004\u0018\u00010\tHÆ\u0003J\u000b\u0010z\u001a\u0004\u0018\u00010\tHÆ\u0003J\u008a\u0003\u0010{\u001a\u00020\u00002\b\b\u0002\u0010\u0002\u001a\u00020\u00032\b\b\u0002\u0010\u0004\u001a\u00020\u00052\n\b\u0002\u0010\u0006\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\n\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000b\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\f\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u000e\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u000f\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0010\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0011\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u0012\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010\u0013\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0014\u001a\u0004\u0018\u00010\r2\n\b\u0002\u0010\u0015\u001a\u0004\u0018\u00010\u00162\n\b\u0002\u0010\u0017\u001a\u0004\u0018\u00010\u00002\n\b\u0002\u0010\u0018\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010\u0019\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u001a\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010\u001b\u001a\u0004\u0018\u00010\u001c2\n\b\u0002\u0010\u001d\u001a\u0004\u0018\u00010\u001e2\n\b\u0002\u0010\u001f\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010 \u001a\u0004\u0018\u00010!2\n\b\u0002\u0010\"\u001a\u0004\u0018\u00010#2\n\b\u0002\u0010$\u001a\u0004\u0018\u00010%2\n\b\u0002\u0010&\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010'\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010(\u001a\u0004\u0018\u00010\t2\n\b\u0002\u0010)\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010*\u001a\u0004\u0018\u00010\u00072\n\b\u0002\u0010+\u001a\u0004\u0018\u00010\u00032\n\b\u0002\u0010,\u001a\u0004\u0018\u00010\rHÆ\u0001¢\u0006\u0002\u0010|J\u0013\u0010}\u001a\u00020\r2\b\u0010~\u001a\u0004\u0018\u00010\u0001HÖ\u0003J\t\u0010\u007f\u001a\u00020\u0003HÖ\u0001J\n\u0010\u0080\u0001\u001a\u00020\u0007HÖ\u0001R\u0018\u0010\u0006\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b.\u0010/R\u001a\u0010+\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\b0\u00101R\u0018\u0010'\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b3\u00104R\u0018\u0010(\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b5\u00104R\u0018\u0010\b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b6\u00104R\u0018\u0010\u000f\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b7\u00104R\u001a\u0010\f\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b8\u00109R\u0018\u0010\n\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b;\u00104R\u0018\u0010\u000b\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b<\u00104R\u0018\u0010\u000e\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b=\u00104R\u001a\u0010,\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b>\u00109R\u0018\u0010\"\u001a\u0004\u0018\u00010#8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\b?\u0010@R\u001a\u0010\u0010\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\bA\u00101R\u0018\u0010\u0012\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bB\u00104R\u001a\u0010\u0011\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\bC\u00101R\u0018\u0010*\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bD\u0010/R\u0016\u0010\u0002\u001a\u00020\u00038\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bE\u0010FR\u001a\u0010\u0013\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b\u0013\u00109R\u001a\u0010\u0014\u001a\u0004\u0018\u00010\r8\u0006X\u0087\u0004¢\u0006\n\n\u0002\u0010:\u001a\u0004\b\u0014\u00109R\u0018\u0010\u0015\u001a\u0004\u0018\u00010\u00168\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bG\u0010HR\u001a\u0010)\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\bI\u00101R\u0016\u0010\u0004\u001a\u00020\u00058\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bJ\u0010KR\u0018\u0010\u0017\u001a\u0004\u0018\u00010\u00008\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bL\u0010MR\u0018\u0010\u0018\u001a\u0004\u0018\u00010\u00078\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bN\u0010/R\u001a\u0010\u0019\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\bO\u00101R\u001a\u0010\u001a\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\bP\u00101R\u0018\u0010\u001b\u001a\u0004\u0018\u00010\u001c8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bQ\u0010RR\u0018\u0010\u001d\u001a\u0004\u0018\u00010\u001e8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bS\u0010TR\u0018\u0010\u001f\u001a\u0004\u0018\u00010\t8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bU\u00104R\u0018\u0010 \u001a\u0004\u0018\u00010!8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bV\u0010WR\u0018\u0010$\u001a\u0004\u0018\u00010%8\u0006X\u0087\u0004¢\u0006\b\n\u0000\u001a\u0004\bX\u0010YR\u001a\u0010&\u001a\u0004\u0018\u00010\u00038\u0006X\u0087\u0004¢\u0006\n\n\u0002\u00102\u001a\u0004\bZ\u00101¨\u0006\u0081\u0001"}, d2 = {"Lcom/vk/sdk/api/stories/dto/StoriesStory;", "", "id", "", "ownerId", "Lcom/vk/dto/common/id/UserId;", "accessKey", "", "canComment", "Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "canReply", "canSee", "canLike", "", "canShare", "canHide", "date", "expiresAt", "deleted", "isDeleted", "isExpired", "link", "Lcom/vk/sdk/api/stories/dto/StoriesStoryLink;", "parentStory", "parentStoryAccessKey", "parentStoryId", "parentStoryOwnerId", "photo", "Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "replies", "Lcom/vk/sdk/api/stories/dto/StoriesReplies;", "seen", "type", "Lcom/vk/sdk/api/stories/dto/StoriesStoryType;", "clickableStickers", "Lcom/vk/sdk/api/stories/dto/StoriesClickableStickers;", "video", "Lcom/vk/sdk/api/video/dto/VideoVideo;", "views", "canAsk", "canAskAnonymous", "narrativesCount", "firstNarrativeTitle", "birthdayWishUserId", "canUseInNarrative", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Boolean;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/stories/dto/StoriesStoryLink;Lcom/vk/sdk/api/stories/dto/StoriesStory;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Lcom/vk/sdk/api/stories/dto/StoriesReplies;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/stories/dto/StoriesStoryType;Lcom/vk/sdk/api/stories/dto/StoriesClickableStickers;Lcom/vk/sdk/api/video/dto/VideoVideo;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;)V", "getAccessKey", "()Ljava/lang/String;", "getBirthdayWishUserId", "()Ljava/lang/Integer;", "Ljava/lang/Integer;", "getCanAsk", "()Lcom/vk/sdk/api/base/dto/BaseBoolInt;", "getCanAskAnonymous", "getCanComment", "getCanHide", "getCanLike", "()Ljava/lang/Boolean;", "Ljava/lang/Boolean;", "getCanReply", "getCanSee", "getCanShare", "getCanUseInNarrative", "getClickableStickers", "()Lcom/vk/sdk/api/stories/dto/StoriesClickableStickers;", "getDate", "getDeleted", "getExpiresAt", "getFirstNarrativeTitle", "getId", "()I", "getLink", "()Lcom/vk/sdk/api/stories/dto/StoriesStoryLink;", "getNarrativesCount", "getOwnerId", "()Lcom/vk/dto/common/id/UserId;", "getParentStory", "()Lcom/vk/sdk/api/stories/dto/StoriesStory;", "getParentStoryAccessKey", "getParentStoryId", "getParentStoryOwnerId", "getPhoto", "()Lcom/vk/sdk/api/photos/dto/PhotosPhoto;", "getReplies", "()Lcom/vk/sdk/api/stories/dto/StoriesReplies;", "getSeen", "getType", "()Lcom/vk/sdk/api/stories/dto/StoriesStoryType;", "getVideo", "()Lcom/vk/sdk/api/video/dto/VideoVideo;", "getViews", "component1", "component10", "component11", "component12", "component13", "component14", "component15", "component16", "component17", "component18", "component19", "component2", "component20", "component21", "component22", "component23", "component24", "component25", "component26", "component27", "component28", "component29", "component3", "component30", "component31", "component32", "component4", "component5", "component6", "component7", "component8", "component9", "copy", "(ILcom/vk/dto/common/id/UserId;Ljava/lang/String;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Boolean;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Boolean;Ljava/lang/Boolean;Lcom/vk/sdk/api/stories/dto/StoriesStoryLink;Lcom/vk/sdk/api/stories/dto/StoriesStory;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Integer;Lcom/vk/sdk/api/photos/dto/PhotosPhoto;Lcom/vk/sdk/api/stories/dto/StoriesReplies;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/stories/dto/StoriesStoryType;Lcom/vk/sdk/api/stories/dto/StoriesClickableStickers;Lcom/vk/sdk/api/video/dto/VideoVideo;Ljava/lang/Integer;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Lcom/vk/sdk/api/base/dto/BaseBoolInt;Ljava/lang/Integer;Ljava/lang/String;Ljava/lang/Integer;Ljava/lang/Boolean;)Lcom/vk/sdk/api/stories/dto/StoriesStory;", "equals", "other", "hashCode", "toString", "vkapi_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final /* data */ class StoriesStory {

    @SerializedName("access_key")
    private final String accessKey;

    @SerializedName("birthday_wish_user_id")
    private final Integer birthdayWishUserId;

    @SerializedName("can_ask")
    private final BaseBoolInt canAsk;

    @SerializedName("can_ask_anonymous")
    private final BaseBoolInt canAskAnonymous;

    @SerializedName("can_comment")
    private final BaseBoolInt canComment;

    @SerializedName("can_hide")
    private final BaseBoolInt canHide;

    @SerializedName("can_like")
    private final Boolean canLike;

    @SerializedName("can_reply")
    private final BaseBoolInt canReply;

    @SerializedName("can_see")
    private final BaseBoolInt canSee;

    @SerializedName("can_share")
    private final BaseBoolInt canShare;

    @SerializedName("can_use_in_narrative")
    private final Boolean canUseInNarrative;

    @SerializedName("clickable_stickers")
    private final StoriesClickableStickers clickableStickers;

    @SerializedName("date")
    private final Integer date;

    @SerializedName("deleted")
    private final BaseBoolInt deleted;

    @SerializedName("expires_at")
    private final Integer expiresAt;

    @SerializedName("first_narrative_title")
    private final String firstNarrativeTitle;

    @SerializedName("id")
    private final int id;

    @SerializedName("is_deleted")
    private final Boolean isDeleted;

    @SerializedName("is_expired")
    private final Boolean isExpired;

    @SerializedName("link")
    private final StoriesStoryLink link;

    @SerializedName("narratives_count")
    private final Integer narrativesCount;

    @SerializedName("owner_id")
    private final UserId ownerId;

    @SerializedName("parent_story")
    private final StoriesStory parentStory;

    @SerializedName("parent_story_access_key")
    private final String parentStoryAccessKey;

    @SerializedName("parent_story_id")
    private final Integer parentStoryId;

    @SerializedName("parent_story_owner_id")
    private final Integer parentStoryOwnerId;

    @SerializedName("photo")
    private final PhotosPhoto photo;

    @SerializedName("replies")
    private final StoriesReplies replies;

    @SerializedName("seen")
    private final BaseBoolInt seen;

    @SerializedName("type")
    private final StoriesStoryType type;

    @SerializedName("video")
    private final VideoVideo video;

    @SerializedName("views")
    private final Integer views;

    /* JADX INFO: renamed from: component1, reason: from getter */
    public final int getId() {
        return this.id;
    }

    /* JADX INFO: renamed from: component10, reason: from getter */
    public final Integer getDate() {
        return this.date;
    }

    /* JADX INFO: renamed from: component11, reason: from getter */
    public final Integer getExpiresAt() {
        return this.expiresAt;
    }

    /* JADX INFO: renamed from: component12, reason: from getter */
    public final BaseBoolInt getDeleted() {
        return this.deleted;
    }

    /* JADX INFO: renamed from: component13, reason: from getter */
    public final Boolean getIsDeleted() {
        return this.isDeleted;
    }

    /* JADX INFO: renamed from: component14, reason: from getter */
    public final Boolean getIsExpired() {
        return this.isExpired;
    }

    /* JADX INFO: renamed from: component15, reason: from getter */
    public final StoriesStoryLink getLink() {
        return this.link;
    }

    /* JADX INFO: renamed from: component16, reason: from getter */
    public final StoriesStory getParentStory() {
        return this.parentStory;
    }

    /* JADX INFO: renamed from: component17, reason: from getter */
    public final String getParentStoryAccessKey() {
        return this.parentStoryAccessKey;
    }

    /* JADX INFO: renamed from: component18, reason: from getter */
    public final Integer getParentStoryId() {
        return this.parentStoryId;
    }

    /* JADX INFO: renamed from: component19, reason: from getter */
    public final Integer getParentStoryOwnerId() {
        return this.parentStoryOwnerId;
    }

    /* JADX INFO: renamed from: component2, reason: from getter */
    public final UserId getOwnerId() {
        return this.ownerId;
    }

    /* JADX INFO: renamed from: component20, reason: from getter */
    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    /* JADX INFO: renamed from: component21, reason: from getter */
    public final StoriesReplies getReplies() {
        return this.replies;
    }

    /* JADX INFO: renamed from: component22, reason: from getter */
    public final BaseBoolInt getSeen() {
        return this.seen;
    }

    /* JADX INFO: renamed from: component23, reason: from getter */
    public final StoriesStoryType getType() {
        return this.type;
    }

    /* JADX INFO: renamed from: component24, reason: from getter */
    public final StoriesClickableStickers getClickableStickers() {
        return this.clickableStickers;
    }

    /* JADX INFO: renamed from: component25, reason: from getter */
    public final VideoVideo getVideo() {
        return this.video;
    }

    /* JADX INFO: renamed from: component26, reason: from getter */
    public final Integer getViews() {
        return this.views;
    }

    /* JADX INFO: renamed from: component27, reason: from getter */
    public final BaseBoolInt getCanAsk() {
        return this.canAsk;
    }

    /* JADX INFO: renamed from: component28, reason: from getter */
    public final BaseBoolInt getCanAskAnonymous() {
        return this.canAskAnonymous;
    }

    /* JADX INFO: renamed from: component29, reason: from getter */
    public final Integer getNarrativesCount() {
        return this.narrativesCount;
    }

    /* JADX INFO: renamed from: component3, reason: from getter */
    public final String getAccessKey() {
        return this.accessKey;
    }

    /* JADX INFO: renamed from: component30, reason: from getter */
    public final String getFirstNarrativeTitle() {
        return this.firstNarrativeTitle;
    }

    /* JADX INFO: renamed from: component31, reason: from getter */
    public final Integer getBirthdayWishUserId() {
        return this.birthdayWishUserId;
    }

    /* JADX INFO: renamed from: component32, reason: from getter */
    public final Boolean getCanUseInNarrative() {
        return this.canUseInNarrative;
    }

    /* JADX INFO: renamed from: component4, reason: from getter */
    public final BaseBoolInt getCanComment() {
        return this.canComment;
    }

    /* JADX INFO: renamed from: component5, reason: from getter */
    public final BaseBoolInt getCanReply() {
        return this.canReply;
    }

    /* JADX INFO: renamed from: component6, reason: from getter */
    public final BaseBoolInt getCanSee() {
        return this.canSee;
    }

    /* JADX INFO: renamed from: component7, reason: from getter */
    public final Boolean getCanLike() {
        return this.canLike;
    }

    /* JADX INFO: renamed from: component8, reason: from getter */
    public final BaseBoolInt getCanShare() {
        return this.canShare;
    }

    /* JADX INFO: renamed from: component9, reason: from getter */
    public final BaseBoolInt getCanHide() {
        return this.canHide;
    }

    public final StoriesStory copy(int id, UserId ownerId, String accessKey, BaseBoolInt canComment, BaseBoolInt canReply, BaseBoolInt canSee, Boolean canLike, BaseBoolInt canShare, BaseBoolInt canHide, Integer date, Integer expiresAt, BaseBoolInt deleted, Boolean isDeleted, Boolean isExpired, StoriesStoryLink link, StoriesStory parentStory, String parentStoryAccessKey, Integer parentStoryId, Integer parentStoryOwnerId, PhotosPhoto photo, StoriesReplies replies, BaseBoolInt seen, StoriesStoryType type, StoriesClickableStickers clickableStickers, VideoVideo video, Integer views, BaseBoolInt canAsk, BaseBoolInt canAskAnonymous, Integer narrativesCount, String firstNarrativeTitle, Integer birthdayWishUserId, Boolean canUseInNarrative) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        return new StoriesStory(id, ownerId, accessKey, canComment, canReply, canSee, canLike, canShare, canHide, date, expiresAt, deleted, isDeleted, isExpired, link, parentStory, parentStoryAccessKey, parentStoryId, parentStoryOwnerId, photo, replies, seen, type, clickableStickers, video, views, canAsk, canAskAnonymous, narrativesCount, firstNarrativeTitle, birthdayWishUserId, canUseInNarrative);
    }

    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof StoriesStory)) {
            return false;
        }
        StoriesStory storiesStory = (StoriesStory) other;
        return this.id == storiesStory.id && Intrinsics.areEqual(this.ownerId, storiesStory.ownerId) && Intrinsics.areEqual(this.accessKey, storiesStory.accessKey) && this.canComment == storiesStory.canComment && this.canReply == storiesStory.canReply && this.canSee == storiesStory.canSee && Intrinsics.areEqual(this.canLike, storiesStory.canLike) && this.canShare == storiesStory.canShare && this.canHide == storiesStory.canHide && Intrinsics.areEqual(this.date, storiesStory.date) && Intrinsics.areEqual(this.expiresAt, storiesStory.expiresAt) && this.deleted == storiesStory.deleted && Intrinsics.areEqual(this.isDeleted, storiesStory.isDeleted) && Intrinsics.areEqual(this.isExpired, storiesStory.isExpired) && Intrinsics.areEqual(this.link, storiesStory.link) && Intrinsics.areEqual(this.parentStory, storiesStory.parentStory) && Intrinsics.areEqual(this.parentStoryAccessKey, storiesStory.parentStoryAccessKey) && Intrinsics.areEqual(this.parentStoryId, storiesStory.parentStoryId) && Intrinsics.areEqual(this.parentStoryOwnerId, storiesStory.parentStoryOwnerId) && Intrinsics.areEqual(this.photo, storiesStory.photo) && Intrinsics.areEqual(this.replies, storiesStory.replies) && this.seen == storiesStory.seen && this.type == storiesStory.type && Intrinsics.areEqual(this.clickableStickers, storiesStory.clickableStickers) && Intrinsics.areEqual(this.video, storiesStory.video) && Intrinsics.areEqual(this.views, storiesStory.views) && this.canAsk == storiesStory.canAsk && this.canAskAnonymous == storiesStory.canAskAnonymous && Intrinsics.areEqual(this.narrativesCount, storiesStory.narrativesCount) && Intrinsics.areEqual(this.firstNarrativeTitle, storiesStory.firstNarrativeTitle) && Intrinsics.areEqual(this.birthdayWishUserId, storiesStory.birthdayWishUserId) && Intrinsics.areEqual(this.canUseInNarrative, storiesStory.canUseInNarrative);
    }

    public int hashCode() {
        int iHashCode = ((this.id * 31) + this.ownerId.hashCode()) * 31;
        String str = this.accessKey;
        int iHashCode2 = (iHashCode + (str == null ? 0 : str.hashCode())) * 31;
        BaseBoolInt baseBoolInt = this.canComment;
        int iHashCode3 = (iHashCode2 + (baseBoolInt == null ? 0 : baseBoolInt.hashCode())) * 31;
        BaseBoolInt baseBoolInt2 = this.canReply;
        int iHashCode4 = (iHashCode3 + (baseBoolInt2 == null ? 0 : baseBoolInt2.hashCode())) * 31;
        BaseBoolInt baseBoolInt3 = this.canSee;
        int iHashCode5 = (iHashCode4 + (baseBoolInt3 == null ? 0 : baseBoolInt3.hashCode())) * 31;
        Boolean bool = this.canLike;
        int iHashCode6 = (iHashCode5 + (bool == null ? 0 : bool.hashCode())) * 31;
        BaseBoolInt baseBoolInt4 = this.canShare;
        int iHashCode7 = (iHashCode6 + (baseBoolInt4 == null ? 0 : baseBoolInt4.hashCode())) * 31;
        BaseBoolInt baseBoolInt5 = this.canHide;
        int iHashCode8 = (iHashCode7 + (baseBoolInt5 == null ? 0 : baseBoolInt5.hashCode())) * 31;
        Integer num = this.date;
        int iHashCode9 = (iHashCode8 + (num == null ? 0 : num.hashCode())) * 31;
        Integer num2 = this.expiresAt;
        int iHashCode10 = (iHashCode9 + (num2 == null ? 0 : num2.hashCode())) * 31;
        BaseBoolInt baseBoolInt6 = this.deleted;
        int iHashCode11 = (iHashCode10 + (baseBoolInt6 == null ? 0 : baseBoolInt6.hashCode())) * 31;
        Boolean bool2 = this.isDeleted;
        int iHashCode12 = (iHashCode11 + (bool2 == null ? 0 : bool2.hashCode())) * 31;
        Boolean bool3 = this.isExpired;
        int iHashCode13 = (iHashCode12 + (bool3 == null ? 0 : bool3.hashCode())) * 31;
        StoriesStoryLink storiesStoryLink = this.link;
        int iHashCode14 = (iHashCode13 + (storiesStoryLink == null ? 0 : storiesStoryLink.hashCode())) * 31;
        StoriesStory storiesStory = this.parentStory;
        int iHashCode15 = (iHashCode14 + (storiesStory == null ? 0 : storiesStory.hashCode())) * 31;
        String str2 = this.parentStoryAccessKey;
        int iHashCode16 = (iHashCode15 + (str2 == null ? 0 : str2.hashCode())) * 31;
        Integer num3 = this.parentStoryId;
        int iHashCode17 = (iHashCode16 + (num3 == null ? 0 : num3.hashCode())) * 31;
        Integer num4 = this.parentStoryOwnerId;
        int iHashCode18 = (iHashCode17 + (num4 == null ? 0 : num4.hashCode())) * 31;
        PhotosPhoto photosPhoto = this.photo;
        int iHashCode19 = (iHashCode18 + (photosPhoto == null ? 0 : photosPhoto.hashCode())) * 31;
        StoriesReplies storiesReplies = this.replies;
        int iHashCode20 = (iHashCode19 + (storiesReplies == null ? 0 : storiesReplies.hashCode())) * 31;
        BaseBoolInt baseBoolInt7 = this.seen;
        int iHashCode21 = (iHashCode20 + (baseBoolInt7 == null ? 0 : baseBoolInt7.hashCode())) * 31;
        StoriesStoryType storiesStoryType = this.type;
        int iHashCode22 = (iHashCode21 + (storiesStoryType == null ? 0 : storiesStoryType.hashCode())) * 31;
        StoriesClickableStickers storiesClickableStickers = this.clickableStickers;
        int iHashCode23 = (iHashCode22 + (storiesClickableStickers == null ? 0 : storiesClickableStickers.hashCode())) * 31;
        VideoVideo videoVideo = this.video;
        int iHashCode24 = (iHashCode23 + (videoVideo == null ? 0 : videoVideo.hashCode())) * 31;
        Integer num5 = this.views;
        int iHashCode25 = (iHashCode24 + (num5 == null ? 0 : num5.hashCode())) * 31;
        BaseBoolInt baseBoolInt8 = this.canAsk;
        int iHashCode26 = (iHashCode25 + (baseBoolInt8 == null ? 0 : baseBoolInt8.hashCode())) * 31;
        BaseBoolInt baseBoolInt9 = this.canAskAnonymous;
        int iHashCode27 = (iHashCode26 + (baseBoolInt9 == null ? 0 : baseBoolInt9.hashCode())) * 31;
        Integer num6 = this.narrativesCount;
        int iHashCode28 = (iHashCode27 + (num6 == null ? 0 : num6.hashCode())) * 31;
        String str3 = this.firstNarrativeTitle;
        int iHashCode29 = (iHashCode28 + (str3 == null ? 0 : str3.hashCode())) * 31;
        Integer num7 = this.birthdayWishUserId;
        int iHashCode30 = (iHashCode29 + (num7 == null ? 0 : num7.hashCode())) * 31;
        Boolean bool4 = this.canUseInNarrative;
        return iHashCode30 + (bool4 != null ? bool4.hashCode() : 0);
    }

    public String toString() {
        return "StoriesStory(id=" + this.id + ", ownerId=" + this.ownerId + ", accessKey=" + this.accessKey + ", canComment=" + this.canComment + ", canReply=" + this.canReply + ", canSee=" + this.canSee + ", canLike=" + this.canLike + ", canShare=" + this.canShare + ", canHide=" + this.canHide + ", date=" + this.date + ", expiresAt=" + this.expiresAt + ", deleted=" + this.deleted + ", isDeleted=" + this.isDeleted + ", isExpired=" + this.isExpired + ", link=" + this.link + ", parentStory=" + this.parentStory + ", parentStoryAccessKey=" + this.parentStoryAccessKey + ", parentStoryId=" + this.parentStoryId + ", parentStoryOwnerId=" + this.parentStoryOwnerId + ", photo=" + this.photo + ", replies=" + this.replies + ", seen=" + this.seen + ", type=" + this.type + ", clickableStickers=" + this.clickableStickers + ", video=" + this.video + ", views=" + this.views + ", canAsk=" + this.canAsk + ", canAskAnonymous=" + this.canAskAnonymous + ", narrativesCount=" + this.narrativesCount + ", firstNarrativeTitle=" + this.firstNarrativeTitle + ", birthdayWishUserId=" + this.birthdayWishUserId + ", canUseInNarrative=" + this.canUseInNarrative + ')';
    }

    public StoriesStory(int i, UserId ownerId, String str, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseBoolInt baseBoolInt3, Boolean bool, BaseBoolInt baseBoolInt4, BaseBoolInt baseBoolInt5, Integer num, Integer num2, BaseBoolInt baseBoolInt6, Boolean bool2, Boolean bool3, StoriesStoryLink storiesStoryLink, StoriesStory storiesStory, String str2, Integer num3, Integer num4, PhotosPhoto photosPhoto, StoriesReplies storiesReplies, BaseBoolInt baseBoolInt7, StoriesStoryType storiesStoryType, StoriesClickableStickers storiesClickableStickers, VideoVideo videoVideo, Integer num5, BaseBoolInt baseBoolInt8, BaseBoolInt baseBoolInt9, Integer num6, String str3, Integer num7, Boolean bool4) {
        Intrinsics.checkNotNullParameter(ownerId, "ownerId");
        this.id = i;
        this.ownerId = ownerId;
        this.accessKey = str;
        this.canComment = baseBoolInt;
        this.canReply = baseBoolInt2;
        this.canSee = baseBoolInt3;
        this.canLike = bool;
        this.canShare = baseBoolInt4;
        this.canHide = baseBoolInt5;
        this.date = num;
        this.expiresAt = num2;
        this.deleted = baseBoolInt6;
        this.isDeleted = bool2;
        this.isExpired = bool3;
        this.link = storiesStoryLink;
        this.parentStory = storiesStory;
        this.parentStoryAccessKey = str2;
        this.parentStoryId = num3;
        this.parentStoryOwnerId = num4;
        this.photo = photosPhoto;
        this.replies = storiesReplies;
        this.seen = baseBoolInt7;
        this.type = storiesStoryType;
        this.clickableStickers = storiesClickableStickers;
        this.video = videoVideo;
        this.views = num5;
        this.canAsk = baseBoolInt8;
        this.canAskAnonymous = baseBoolInt9;
        this.narrativesCount = num6;
        this.firstNarrativeTitle = str3;
        this.birthdayWishUserId = num7;
        this.canUseInNarrative = bool4;
    }

    public /* synthetic */ StoriesStory(int i, UserId userId, String str, BaseBoolInt baseBoolInt, BaseBoolInt baseBoolInt2, BaseBoolInt baseBoolInt3, Boolean bool, BaseBoolInt baseBoolInt4, BaseBoolInt baseBoolInt5, Integer num, Integer num2, BaseBoolInt baseBoolInt6, Boolean bool2, Boolean bool3, StoriesStoryLink storiesStoryLink, StoriesStory storiesStory, String str2, Integer num3, Integer num4, PhotosPhoto photosPhoto, StoriesReplies storiesReplies, BaseBoolInt baseBoolInt7, StoriesStoryType storiesStoryType, StoriesClickableStickers storiesClickableStickers, VideoVideo videoVideo, Integer num5, BaseBoolInt baseBoolInt8, BaseBoolInt baseBoolInt9, Integer num6, String str3, Integer num7, Boolean bool4, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this(i, userId, (i2 & 4) != 0 ? null : str, (i2 & 8) != 0 ? null : baseBoolInt, (i2 & 16) != 0 ? null : baseBoolInt2, (i2 & 32) != 0 ? null : baseBoolInt3, (i2 & 64) != 0 ? null : bool, (i2 & 128) != 0 ? null : baseBoolInt4, (i2 & 256) != 0 ? null : baseBoolInt5, (i2 & 512) != 0 ? null : num, (i2 & 1024) != 0 ? null : num2, (i2 & 2048) != 0 ? null : baseBoolInt6, (i2 & 4096) != 0 ? null : bool2, (i2 & 8192) != 0 ? null : bool3, (i2 & 16384) != 0 ? null : storiesStoryLink, (32768 & i2) != 0 ? null : storiesStory, (65536 & i2) != 0 ? null : str2, (131072 & i2) != 0 ? null : num3, (262144 & i2) != 0 ? null : num4, (524288 & i2) != 0 ? null : photosPhoto, (1048576 & i2) != 0 ? null : storiesReplies, (2097152 & i2) != 0 ? null : baseBoolInt7, (4194304 & i2) != 0 ? null : storiesStoryType, (8388608 & i2) != 0 ? null : storiesClickableStickers, (16777216 & i2) != 0 ? null : videoVideo, (33554432 & i2) != 0 ? null : num5, (67108864 & i2) != 0 ? null : baseBoolInt8, (134217728 & i2) != 0 ? null : baseBoolInt9, (268435456 & i2) != 0 ? null : num6, (536870912 & i2) != 0 ? null : str3, (1073741824 & i2) != 0 ? null : num7, (i2 & Integer.MIN_VALUE) != 0 ? null : bool4);
    }

    public final int getId() {
        return this.id;
    }

    public final UserId getOwnerId() {
        return this.ownerId;
    }

    public final String getAccessKey() {
        return this.accessKey;
    }

    public final BaseBoolInt getCanComment() {
        return this.canComment;
    }

    public final BaseBoolInt getCanReply() {
        return this.canReply;
    }

    public final BaseBoolInt getCanSee() {
        return this.canSee;
    }

    public final Boolean getCanLike() {
        return this.canLike;
    }

    public final BaseBoolInt getCanShare() {
        return this.canShare;
    }

    public final BaseBoolInt getCanHide() {
        return this.canHide;
    }

    public final Integer getDate() {
        return this.date;
    }

    public final Integer getExpiresAt() {
        return this.expiresAt;
    }

    public final BaseBoolInt getDeleted() {
        return this.deleted;
    }

    public final Boolean isDeleted() {
        return this.isDeleted;
    }

    public final Boolean isExpired() {
        return this.isExpired;
    }

    public final StoriesStoryLink getLink() {
        return this.link;
    }

    public final StoriesStory getParentStory() {
        return this.parentStory;
    }

    public final String getParentStoryAccessKey() {
        return this.parentStoryAccessKey;
    }

    public final Integer getParentStoryId() {
        return this.parentStoryId;
    }

    public final Integer getParentStoryOwnerId() {
        return this.parentStoryOwnerId;
    }

    public final PhotosPhoto getPhoto() {
        return this.photo;
    }

    public final StoriesReplies getReplies() {
        return this.replies;
    }

    public final BaseBoolInt getSeen() {
        return this.seen;
    }

    public final StoriesStoryType getType() {
        return this.type;
    }

    public final StoriesClickableStickers getClickableStickers() {
        return this.clickableStickers;
    }

    public final VideoVideo getVideo() {
        return this.video;
    }

    public final Integer getViews() {
        return this.views;
    }

    public final BaseBoolInt getCanAsk() {
        return this.canAsk;
    }

    public final BaseBoolInt getCanAskAnonymous() {
        return this.canAskAnonymous;
    }

    public final Integer getNarrativesCount() {
        return this.narrativesCount;
    }

    public final String getFirstNarrativeTitle() {
        return this.firstNarrativeTitle;
    }

    public final Integer getBirthdayWishUserId() {
        return this.birthdayWishUserId;
    }

    public final Boolean getCanUseInNarrative() {
        return this.canUseInNarrative;
    }
}
