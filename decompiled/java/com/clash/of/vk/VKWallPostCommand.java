package com.clash.of.vk;

import android.net.Uri;
import com.facebook.share.internal.ShareConstants;
import com.vk.api.sdk.VKApiManager;
import com.vk.api.sdk.VKApiResponseParser;
import com.vk.api.sdk.VKHttpPostCall;
import com.vk.api.sdk.VKMethodCall;
import com.vk.api.sdk.exceptions.VKApiIllegalResponseException;
import com.vk.api.sdk.internal.ApiCommand;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.TimeUnit;
import kotlin.Metadata;
import kotlin.collections.CollectionsKt;
import kotlin.jvm.internal.DefaultConstructorMarker;
import kotlin.jvm.internal.Intrinsics;
import org.json.JSONException;
import org.json.JSONObject;

/* JADX INFO: compiled from: VKWallPostCommand.kt */
/* JADX INFO: loaded from: classes.dex */
@Metadata(d1 = {"\u00006\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0010\b\n\u0000\n\u0002\u0010\u000e\n\u0000\n\u0002\u0010 \n\u0002\u0018\u0002\n\u0002\b\u0002\n\u0002\u0010\u000b\n\u0002\b\u0003\n\u0002\u0018\u0002\n\u0000\n\u0002\u0018\u0002\n\u0002\b\u000b\u0018\u0000 \u00162\b\u0012\u0004\u0012\u00020\u00020\u0001:\u0005\u0016\u0017\u0018\u0019\u001aB?\u0012\n\b\u0002\u0010\u0003\u001a\u0004\u0018\u00010\u0004\u0012\u000e\b\u0002\u0010\u0005\u001a\b\u0012\u0004\u0012\u00020\u00070\u0006\u0012\b\b\u0002\u0010\b\u001a\u00020\u0002\u0012\b\b\u0002\u0010\t\u001a\u00020\n\u0012\b\b\u0002\u0010\u000b\u001a\u00020\n¢\u0006\u0002\u0010\fJ\u0010\u0010\r\u001a\u00020\u000e2\u0006\u0010\u000f\u001a\u00020\u0010H\u0002J\u0015\u0010\u0011\u001a\u00020\u00022\u0006\u0010\u000f\u001a\u00020\u0010H\u0014¢\u0006\u0002\u0010\u0012J \u0010\u0013\u001a\u00020\u00042\u0006\u0010\u0014\u001a\u00020\u00072\u0006\u0010\u0015\u001a\u00020\u000e2\u0006\u0010\u000f\u001a\u00020\u0010H\u0002R\u000e\u0010\t\u001a\u00020\nX\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\u000b\u001a\u00020\nX\u0082\u0004¢\u0006\u0002\n\u0000R\u0010\u0010\u0003\u001a\u0004\u0018\u00010\u0004X\u0082\u0004¢\u0006\u0002\n\u0000R\u000e\u0010\b\u001a\u00020\u0002X\u0082\u0004¢\u0006\u0002\n\u0000R\u0014\u0010\u0005\u001a\b\u0012\u0004\u0012\u00020\u00070\u0006X\u0082\u0004¢\u0006\u0002\n\u0000¨\u0006\u001b"}, d2 = {"Lcom/clash/of/vk/VKWallPostCommand;", "Lcom/vk/api/sdk/internal/ApiCommand;", "", "message", "", "photos", "", "Landroid/net/Uri;", "ownerId", "friendsOnly", "", "fromGroup", "(Ljava/lang/String;Ljava/util/List;IZZ)V", "getServerUploadInfo", "Lcom/clash/of/vk/VKServerUploadInfo;", "manager", "Lcom/vk/api/sdk/VKApiManager;", "onExecute", "(Lcom/vk/api/sdk/VKApiManager;)Ljava/lang/Integer;", "uploadPhoto", ShareConstants.MEDIA_URI, "serverUploadInfo", "Companion", "FileUploadInfoParser", "ResponseApiParser", "SaveInfoParser", "ServerUploadInfoParser", "proj.android_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
public final class VKWallPostCommand extends ApiCommand<Integer> {
    public static final int RETRY_COUNT = 3;
    private final boolean friendsOnly;
    private final boolean fromGroup;
    private final String message;
    private final int ownerId;
    private final List<Uri> photos;

    public VKWallPostCommand() {
        this(null, null, 0, false, false, 31, null);
    }

    public /* synthetic */ VKWallPostCommand(String str, List list, int i, boolean z, boolean z2, int i2, DefaultConstructorMarker defaultConstructorMarker) {
        this((i2 & 1) != 0 ? null : str, (i2 & 2) != 0 ? CollectionsKt.emptyList() : list, (i2 & 4) != 0 ? 0 : i, (i2 & 8) != 0 ? false : z, (i2 & 16) == 0 ? z2 : false);
    }

    /* JADX WARN: Multi-variable type inference failed */
    public VKWallPostCommand(String str, List<? extends Uri> photos, int i, boolean z, boolean z2) {
        Intrinsics.checkNotNullParameter(photos, "photos");
        this.message = str;
        this.photos = photos;
        this.ownerId = i;
        this.friendsOnly = z;
        this.fromGroup = z2;
    }

    /* JADX INFO: Access modifiers changed from: protected */
    /* JADX WARN: Can't rename method to resolve collision */
    @Override // com.vk.api.sdk.internal.ApiCommand
    public Integer onExecute(VKApiManager manager) {
        Intrinsics.checkNotNullParameter(manager, "manager");
        VKMethodCall.Builder builderVersion = new VKMethodCall.Builder().method("wall.post").args("friends_only", Integer.valueOf(this.friendsOnly ? 1 : 0)).args("from_group", Integer.valueOf(this.fromGroup ? 1 : 0)).version(manager.getConfig().getVersion());
        String str = this.message;
        if (str != null) {
            builderVersion.args("message", str);
        }
        int i = this.ownerId;
        if (i != 0) {
            builderVersion.args("owner_id", Integer.valueOf(i));
        }
        if (!this.photos.isEmpty()) {
            VKServerUploadInfo serverUploadInfo = getServerUploadInfo(manager);
            List<Uri> list = this.photos;
            ArrayList arrayList = new ArrayList(CollectionsKt.collectionSizeOrDefault(list, 10));
            Iterator<T> it = list.iterator();
            while (it.hasNext()) {
                arrayList.add(uploadPhoto((Uri) it.next(), serverUploadInfo, manager));
            }
            builderVersion.args("attachments", CollectionsKt.joinToString$default(arrayList, ",", null, null, 0, null, null, 62, null));
        }
        return (Integer) manager.execute(builderVersion.build(), new ResponseApiParser());
    }

    private final VKServerUploadInfo getServerUploadInfo(VKApiManager manager) {
        return (VKServerUploadInfo) manager.execute(new VKMethodCall.Builder().method("photos.getWallUploadServer").version(manager.getConfig().getVersion()).build(), new ServerUploadInfoParser());
    }

    private final String uploadPhoto(Uri uri, VKServerUploadInfo serverUploadInfo, VKApiManager manager) {
        VKFileUploadInfo vKFileUploadInfo = (VKFileUploadInfo) manager.execute(new VKHttpPostCall.Builder().url(serverUploadInfo.getUploadUrl()).args("photo", uri, "image.jpg").timeout(TimeUnit.MINUTES.toMillis(5L)).retryCount(3).build(), null, new FileUploadInfoParser());
        return ((VKSaveInfo) manager.execute(new VKMethodCall.Builder().method("photos.saveWallPhoto").args("server", vKFileUploadInfo.getServer()).args("photo", vKFileUploadInfo.getPhoto()).args("hash", vKFileUploadInfo.getHash()).version(manager.getConfig().getVersion()).build(), new SaveInfoParser())).getAttachment();
    }

    /* JADX INFO: compiled from: VKWallPostCommand.kt */
    @Metadata(d1 = {"\u0000\u0018\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0010\b\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0002\b\u0002\b\u0002\u0018\u00002\b\u0012\u0004\u0012\u00020\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0003J\u0015\u0010\u0004\u001a\u00020\u00022\u0006\u0010\u0005\u001a\u00020\u0006H\u0016¢\u0006\u0002\u0010\u0007¨\u0006\b"}, d2 = {"Lcom/clash/of/vk/VKWallPostCommand$ResponseApiParser;", "Lcom/vk/api/sdk/VKApiResponseParser;", "", "()V", "parse", "response", "", "(Ljava/lang/String;)Ljava/lang/Integer;", "proj.android_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    private static final class ResponseApiParser implements VKApiResponseParser<Integer> {
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // com.vk.api.sdk.VKApiResponseParser
        public Integer parse(String response) throws VKApiIllegalResponseException {
            Intrinsics.checkNotNullParameter(response, "response");
            try {
                return Integer.valueOf(new JSONObject(response).getJSONObject("response").getInt(ShareConstants.WEB_DIALOG_RESULT_PARAM_POST_ID));
            } catch (JSONException e) {
                throw new VKApiIllegalResponseException(e);
            }
        }
    }

    /* JADX INFO: compiled from: VKWallPostCommand.kt */
    @Metadata(d1 = {"\u0000\u0016\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0002\u0018\u00002\b\u0012\u0004\u0012\u00020\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0003J\u0010\u0010\u0004\u001a\u00020\u00022\u0006\u0010\u0005\u001a\u00020\u0006H\u0016¨\u0006\u0007"}, d2 = {"Lcom/clash/of/vk/VKWallPostCommand$ServerUploadInfoParser;", "Lcom/vk/api/sdk/VKApiResponseParser;", "Lcom/clash/of/vk/VKServerUploadInfo;", "()V", "parse", "response", "", "proj.android_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    private static final class ServerUploadInfoParser implements VKApiResponseParser<VKServerUploadInfo> {
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // com.vk.api.sdk.VKApiResponseParser
        public VKServerUploadInfo parse(String response) throws VKApiIllegalResponseException {
            Intrinsics.checkNotNullParameter(response, "response");
            try {
                JSONObject jSONObject = new JSONObject(response).getJSONObject("response");
                String string = jSONObject.getString("upload_url");
                Intrinsics.checkNotNullExpressionValue(string, "joResponse.getString(\"upload_url\")");
                return new VKServerUploadInfo(string, jSONObject.getInt("album_id"), jSONObject.getInt("user_id"));
            } catch (JSONException e) {
                throw new VKApiIllegalResponseException(e);
            }
        }
    }

    /* JADX INFO: compiled from: VKWallPostCommand.kt */
    @Metadata(d1 = {"\u0000\u0016\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0002\u0018\u00002\b\u0012\u0004\u0012\u00020\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0003J\u0010\u0010\u0004\u001a\u00020\u00022\u0006\u0010\u0005\u001a\u00020\u0006H\u0016¨\u0006\u0007"}, d2 = {"Lcom/clash/of/vk/VKWallPostCommand$FileUploadInfoParser;", "Lcom/vk/api/sdk/VKApiResponseParser;", "Lcom/clash/of/vk/VKFileUploadInfo;", "()V", "parse", "response", "", "proj.android_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    private static final class FileUploadInfoParser implements VKApiResponseParser<VKFileUploadInfo> {
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // com.vk.api.sdk.VKApiResponseParser
        public VKFileUploadInfo parse(String response) throws VKApiIllegalResponseException {
            Intrinsics.checkNotNullParameter(response, "response");
            try {
                JSONObject jSONObject = new JSONObject(response);
                String string = jSONObject.getString("server");
                Intrinsics.checkNotNullExpressionValue(string, "joResponse.getString(\"server\")");
                String string2 = jSONObject.getString("photo");
                Intrinsics.checkNotNullExpressionValue(string2, "joResponse.getString(\"photo\")");
                String string3 = jSONObject.getString("hash");
                Intrinsics.checkNotNullExpressionValue(string3, "joResponse.getString(\"hash\")");
                return new VKFileUploadInfo(string, string2, string3);
            } catch (JSONException e) {
                throw new VKApiIllegalResponseException(e);
            }
        }
    }

    /* JADX INFO: compiled from: VKWallPostCommand.kt */
    @Metadata(d1 = {"\u0000\u0016\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\u0018\u0002\n\u0002\b\u0003\n\u0002\u0010\u000e\n\u0000\b\u0002\u0018\u00002\b\u0012\u0004\u0012\u00020\u00020\u0001B\u0005¢\u0006\u0002\u0010\u0003J\u0010\u0010\u0004\u001a\u00020\u00022\u0006\u0010\u0005\u001a\u00020\u0006H\u0016¨\u0006\u0007"}, d2 = {"Lcom/clash/of/vk/VKWallPostCommand$SaveInfoParser;", "Lcom/vk/api/sdk/VKApiResponseParser;", "Lcom/clash/of/vk/VKSaveInfo;", "()V", "parse", "response", "", "proj.android_release"}, k = 1, mv = {1, 7, 1}, xi = 48)
    private static final class SaveInfoParser implements VKApiResponseParser<VKSaveInfo> {
        /* JADX WARN: Can't rename method to resolve collision */
        @Override // com.vk.api.sdk.VKApiResponseParser
        public VKSaveInfo parse(String response) throws VKApiIllegalResponseException {
            Intrinsics.checkNotNullParameter(response, "response");
            try {
                JSONObject jSONObject = new JSONObject(response).getJSONArray("response").getJSONObject(0);
                return new VKSaveInfo(jSONObject.getInt("id"), jSONObject.getInt("album_id"), jSONObject.getInt("owner_id"));
            } catch (JSONException e) {
                throw new VKApiIllegalResponseException(e);
            }
        }
    }
}
