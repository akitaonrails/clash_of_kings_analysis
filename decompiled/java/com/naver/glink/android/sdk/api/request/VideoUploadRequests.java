package com.naver.glink.android.sdk.api.request;

import com.facebook.appevents.UserDataStore;
import com.naver.glink.android.sdk.a.d;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.configure.SdkBuildPhase;
import com.navercorp.volleyextensions.volleyer.http.ContentType;
import com.navercorp.volleyextensions.volleyer.multipart.AbstractPart;
import com.navercorp.volleyextensions.volleyer.multipart.FilePart;
import com.navercorp.volleyextensions.volleyer.multipart.StringPart;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/* JADX INFO: loaded from: classes5.dex */
public class VideoUploadRequests {
    public static final int CHUNK_SIZE = 5242880;
    public static final int DEFAULT_ATTACHMENT_TIMEOUT_MS = 60000;
    public static final int DEFAULT_SEND_LOGO_TIMEOUT_MS = 300000;
    private static final String ENCODE_TYPE = "normal";
    public static final int MINUTES = 60000;
    private static final String PREFIX_USER_ID = "plug";
    public static final int SECONDS = 1000;
    static final int SERVICE_ID = 2027;
    static final int SERVICE_ID_DEV = 22027;
    private static String host;

    public static class CheckCompleteUploadResponse extends Response {
        public boolean resultCode;
    }

    public static class UploadInfoResponse extends Response {
        public boolean resultCode;
        public int uploadedChunkNumber;
    }

    public static class UploadKeyResponse extends Response {
        public String key;
        public boolean resultCode;
    }

    public static class VideoInfoResponse extends Response {
        public Data data;
        public boolean resultCode;

        public static class Data {
            public String audioBitrate;
            public String fileSize;
            public String fps;
            public String inKey;
            public String logoImage;
            public String playTime;
            public String sourceHeight;
            public String sourceWidth;
            public String videoBitrate;
            public String videoId;
        }
    }

    public static class VideoThumInfoResponse extends Response {
        public Data data;
        public boolean resultCode;

        public static class Data {
            public List<String> thumbnailList;
        }
    }

    public static Request<UploadKeyResponse> getUploadKey(long j, String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("cs", String.valueOf(CHUNK_SIZE));
        mapDefaultParameters.put("fs", String.valueOf(j));
        mapDefaultParameters.put(UserDataStore.FIRST_NAME, str);
        mapDefaultParameters.put("userId", "plug");
        return get("getUploadKey.nhn", mapDefaultParameters, UploadKeyResponse.class);
    }

    public static Request<UploadInfoResponse> getUploadInfo(UploadKeyResponse uploadKeyResponse, int i, String str) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("key", uploadKeyResponse.key);
        mapDefaultParameters.put("fs", String.valueOf(i));
        mapDefaultParameters.put(UserDataStore.FIRST_NAME, str);
        mapDefaultParameters.put("userId", "plug");
        return get("getUploadInfo.nhn", mapDefaultParameters, UploadInfoResponse.class);
    }

    public static Request<VideoChunkUploadResponse> uploadMovieRequest(int i, long j, String str, File file, int i2) {
        ArrayList arrayList = new ArrayList();
        arrayList.add(new StringPart("key", str));
        arrayList.add(new StringPart("sid", String.valueOf(getServiceId())));
        arrayList.add(new StringPart("fs", String.valueOf(file.length())));
        arrayList.add(new StringPart(UserDataStore.FIRST_NAME, file.getName()));
        arrayList.add(new StringPart("cn", String.valueOf(i)));
        arrayList.add(new StringPart("cs", String.valueOf(CHUNK_SIZE)));
        arrayList.add(new StringPart("ccs", String.valueOf(j)));
        arrayList.add(new StringPart("userId", "plug"));
        arrayList.add(new BytePart("file", ContentType.createContentType(d.b(file)), file, i2, (int) j));
        return attachRequest("multipartChunk.nhn", null, arrayList, VideoChunkUploadResponse.class);
    }

    public static Request<VideoChunkUploadResponse> uploadSingleMovieRequest(int i, long j, String str, File file) {
        ArrayList arrayList = new ArrayList();
        arrayList.add(new StringPart("key", str));
        arrayList.add(new StringPart("sid", String.valueOf(getServiceId())));
        arrayList.add(new StringPart("fs", String.valueOf(file.length())));
        arrayList.add(new StringPart(UserDataStore.FIRST_NAME, file.getName()));
        arrayList.add(new StringPart("cn", String.valueOf(i)));
        arrayList.add(new StringPart("cs", String.valueOf(CHUNK_SIZE)));
        arrayList.add(new StringPart("ccs", String.valueOf(j)));
        arrayList.add(new StringPart("userId", "plug"));
        arrayList.add(new FilePart("file", file, ContentType.createContentType(d.b(file))));
        return attachRequest("multipartChunk.nhn", null, arrayList, VideoChunkUploadResponse.class);
    }

    public static Request<CheckCompleteUploadResponse> checkCompleteUpload(String str, String str2, String str3) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("key", str);
        mapDefaultParameters.put(UserDataStore.FIRST_NAME, str2);
        mapDefaultParameters.put("userId", "plug");
        mapDefaultParameters.put("chunkList", str3);
        return get("completeUploadFile.nhn", mapDefaultParameters, CheckCompleteUploadResponse.class);
    }

    public static Request<VideoThumInfoResponse> getUploadedVideoInfo(String str, String str2) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("key", str);
        mapDefaultParameters.put(UserDataStore.FIRST_NAME, str2);
        mapDefaultParameters.put("encodeType", ENCODE_TYPE);
        mapDefaultParameters.put("userId", "plug");
        return get("getVideoInfo.nhn", mapDefaultParameters, VideoThumInfoResponse.class);
    }

    public static Request<VideoInfoResponse> sendLogoImage(String str, String str2, String str3) {
        Map<String, String> mapDefaultParameters = defaultParameters();
        mapDefaultParameters.put("key", str);
        mapDefaultParameters.put(UserDataStore.FIRST_NAME, str2);
        mapDefaultParameters.put("logoImage", str3);
        mapDefaultParameters.put("userId", "plug");
        return sendLogoGetRequest(1, "sendLogoImage.nhn", mapDefaultParameters, VideoInfoResponse.class);
    }

    private static <T extends Response> Request<T> get(String str, Map<String, String> map, Class<T> cls) {
        return request(0, str, map, cls);
    }

    private static <T extends Response> Request<T> post(String str, Map<String, String> map, Class<T> cls) {
        return request(1, str, map, cls);
    }

    private static <T extends Response> Request<T> attachRequest(String str, Map<String, String> map, List<AbstractPart> list, Class<T> cls) {
        return new Request<>(Builders.videoUploadBuilder(1, host, str, map, list, cls), 60000);
    }

    private static <T extends Response> Request<T> request(int i, String str, Map<String, String> map, Class<T> cls) {
        return new Request<>(Builders.videoUploadBuilder(i, host, str, map, null, cls), 10000);
    }

    private static <T extends Response> Request<T> sendLogoGetRequest(int i, String str, Map<String, String> map, Class<T> cls) {
        return new Request<>(Builders.videoUploadBuilder(i, host, str, map, null, cls), DEFAULT_SEND_LOGO_TIMEOUT_MS);
    }

    static Map<String, String> defaultParameters() {
        HashMap map = new HashMap();
        map.put("sid", String.valueOf(getServiceId()));
        return map;
    }

    private static int getServiceId() {
        return c.d().b == SdkBuildPhase.DEV ? SERVICE_ID_DEV : SERVICE_ID;
    }

    public static void setHost(String str) {
        host = str;
    }

    public static boolean isNullHost() {
        return host == null;
    }

    public static class VideoChunkUploadResponse extends Response {
        public Data data;
        public String key;
        public boolean resultCode;

        public class Data {
            public String chunkNum;
            public String chunkSize;

            public Data() {
            }
        }
    }
}
