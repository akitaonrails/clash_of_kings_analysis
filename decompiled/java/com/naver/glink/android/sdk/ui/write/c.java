package com.naver.glink.android.sdk.ui.write;

import android.app.Activity;
import com.android.volley.VolleyError;
import com.google.gson.GsonBuilder;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.api.request.VideoUploadRequests;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Vector;

/* JADX INFO: compiled from: VideoUploadHelper.java */
/* JADX INFO: loaded from: classes5.dex */
public class c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    private static Vector<Request> f483a = new Vector<>();
    private File b;
    private int c;
    private Vector<Request> d;
    private a e;

    /* JADX INFO: compiled from: VideoUploadHelper.java */
    public interface a {
        void a(int i, int i2);

        void a(Response response, VolleyError volleyError, Request request);

        void a(Response response, Request request);
    }

    static /* synthetic */ int b(c cVar) {
        int i = cVar.c;
        cVar.c = i + 1;
        return i;
    }

    public static synchronized c a() {
        return new c();
    }

    private c() {
    }

    public Request a(Activity activity, File file, RequestListener<VideoUploadRequests.UploadKeyResponse> requestListener) {
        this.b = file;
        if (file == null || !file.exists()) {
            return null;
        }
        if (VideoUploadRequests.isNullHost()) {
            b(activity);
            return null;
        }
        Request<VideoUploadRequests.UploadKeyResponse> uploadKey = VideoUploadRequests.getUploadKey(file.length(), file.getName());
        uploadKey.setTag(requestListener);
        f483a.add(uploadKey);
        return uploadKey;
    }

    public void a(final Activity activity, final String str) {
        this.d = new Vector<>();
        if (this.b.length() <= 5242880) {
            final Request<VideoUploadRequests.VideoChunkUploadResponse> requestUploadSingleMovieRequest = VideoUploadRequests.uploadSingleMovieRequest(1, this.b.length(), str, this.b);
            requestUploadSingleMovieRequest.execute(activity, new RequestListener<VideoUploadRequests.VideoChunkUploadResponse>() { // from class: com.naver.glink.android.sdk.ui.write.c.1
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(VideoUploadRequests.VideoChunkUploadResponse videoChunkUploadResponse) {
                    if (c.this.e != null) {
                        c.this.e.a(1, 1);
                    }
                    c.this.c(activity, str);
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(VideoUploadRequests.VideoChunkUploadResponse videoChunkUploadResponse, VolleyError volleyError) {
                    if (c.this.e != null) {
                        c.this.e.a(videoChunkUploadResponse, volleyError, requestUploadSingleMovieRequest);
                    }
                }
            });
        } else {
            b(activity, str);
        }
    }

    private void b(Activity activity, String str) {
        int iA = a(this.b);
        int i = 0;
        int i2 = 0;
        while (i < iA) {
            int i3 = iA - 1;
            int length = VideoUploadRequests.CHUNK_SIZE;
            int i4 = i + 1;
            Request<VideoUploadRequests.VideoChunkUploadResponse> requestUploadMovieRequest = VideoUploadRequests.uploadMovieRequest(i4, i == i3 ? (int) (this.b.length() % 5242880) : VideoUploadRequests.CHUNK_SIZE, str, this.b, i2);
            if (i == i3) {
                length = (int) (this.b.length() % 5242880);
            }
            i2 += length;
            this.d.add(requestUploadMovieRequest);
            i = i4;
        }
        a(activity, str, 0);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(final Activity activity, final String str, int i) {
        Vector<Request> vector = this.d;
        if (vector == null || vector.size() <= i) {
            return;
        }
        final Request request = this.d.get(i);
        request.execute(activity, new RequestListener<VideoUploadRequests.VideoChunkUploadResponse>() { // from class: com.naver.glink.android.sdk.ui.write.c.2
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(VideoUploadRequests.VideoChunkUploadResponse videoChunkUploadResponse) {
                synchronized (this) {
                    c.b(c.this);
                    if (c.this.d != null || c.this.d.size() > c.this.c) {
                        c cVar = c.this;
                        cVar.a(activity, str, cVar.c);
                    }
                    if (c.this.e != null) {
                        c.this.e.a(c.this.c, c.this.d.size());
                    }
                }
                int i2 = c.this.c;
                c cVar2 = c.this;
                if (i2 >= cVar2.a(cVar2.b)) {
                    c.this.c(activity, str);
                }
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(VideoUploadRequests.VideoChunkUploadResponse videoChunkUploadResponse, VolleyError volleyError) {
                if (c.this.e != null) {
                    c.this.e.a(videoChunkUploadResponse, volleyError, request);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c(final Activity activity, final String str) {
        final Request<VideoUploadRequests.CheckCompleteUploadResponse> requestCheckCompleteUpload = VideoUploadRequests.checkCompleteUpload(str, this.b.getName(), c());
        requestCheckCompleteUpload.execute(activity, new RequestListener<VideoUploadRequests.CheckCompleteUploadResponse>() { // from class: com.naver.glink.android.sdk.ui.write.c.3
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(VideoUploadRequests.CheckCompleteUploadResponse checkCompleteUploadResponse) {
                super.onSuccess(checkCompleteUploadResponse);
                if (checkCompleteUploadResponse.resultCode) {
                    c.this.d(activity, str);
                }
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(VideoUploadRequests.CheckCompleteUploadResponse checkCompleteUploadResponse, VolleyError volleyError) {
                super.onFailure(checkCompleteUploadResponse, volleyError);
                if (c.this.e != null) {
                    c.this.e.a(checkCompleteUploadResponse, volleyError, requestCheckCompleteUpload);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void d(final Activity activity, final String str) {
        final Request<VideoUploadRequests.VideoThumInfoResponse> uploadedVideoInfo = VideoUploadRequests.getUploadedVideoInfo(str, this.b.getName());
        uploadedVideoInfo.execute(activity, new RequestListener<VideoUploadRequests.VideoThumInfoResponse>() { // from class: com.naver.glink.android.sdk.ui.write.c.4
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(VideoUploadRequests.VideoThumInfoResponse videoThumInfoResponse) {
                super.onSuccess(videoThumInfoResponse);
                if (!videoThumInfoResponse.resultCode || videoThumInfoResponse.data.thumbnailList.size() == 0) {
                    return;
                }
                c.this.a(activity, str, videoThumInfoResponse.data.thumbnailList.get(0));
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(VideoUploadRequests.VideoThumInfoResponse videoThumInfoResponse, VolleyError volleyError) {
                super.onFailure(videoThumInfoResponse, volleyError);
                if (c.this.e != null) {
                    c.this.e.a(videoThumInfoResponse, volleyError, uploadedVideoInfo);
                }
            }
        });
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(final Activity activity, String str, String str2) {
        final Request<VideoUploadRequests.VideoInfoResponse> requestSendLogoImage = VideoUploadRequests.sendLogoImage(str, this.b.getName(), str2);
        requestSendLogoImage.execute(activity, new RequestListener<VideoUploadRequests.VideoInfoResponse>() { // from class: com.naver.glink.android.sdk.ui.write.c.5
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(VideoUploadRequests.VideoInfoResponse videoInfoResponse) {
                super.onSuccess(videoInfoResponse);
                if (c.this.e != null) {
                    c.this.e.a(videoInfoResponse, requestSendLogoImage);
                }
                c.a(activity);
                c.this.d();
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onFailure(VideoUploadRequests.VideoInfoResponse videoInfoResponse, VolleyError volleyError) {
                super.onFailure(videoInfoResponse, volleyError);
                if (c.this.e != null) {
                    c.this.e.a(videoInfoResponse, volleyError, requestSendLogoImage);
                }
                c.this.d();
            }
        });
    }

    private String c() {
        int length = (int) (this.b.length() % 5242880);
        int iA = a(this.b);
        ArrayList arrayList = new ArrayList();
        int i = 0;
        while (i < iA) {
            HashMap map = new HashMap();
            int i2 = i + 1;
            map.put("chunkNum", String.valueOf(i2));
            map.put("chunkSize", String.valueOf(i == iA + (-1) ? length : VideoUploadRequests.CHUNK_SIZE));
            arrayList.add(map);
            i = i2;
        }
        return new GsonBuilder().create().toJson(arrayList);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public int a(File file) {
        return ((int) (file.length() / 5242880)) + (file.length() % 5242880 == 0 ? 0 : 1);
    }

    public void a(a aVar) {
        this.e = aVar;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void d() {
        this.d.clear();
    }

    public static void a(Activity activity) {
        Vector<Request> vector = f483a;
        if (vector == null || vector.size() == 0) {
            return;
        }
        Request request = f483a.get(0);
        if (request != null) {
            request.execute(activity, (RequestListener) request.getTag());
        }
        f483a.remove(0);
    }

    public static void b() {
        Iterator<Request> it = f483a.iterator();
        while (it.hasNext()) {
            it.next().cancel();
        }
        f483a.clear();
    }

    public static void b(Activity activity) {
        CacheRequests.connectionsRequest.execute(activity, new RequestListener<GResponses.ConnectionsResponse>() { // from class: com.naver.glink.android.sdk.ui.write.c.6
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
            public void onSuccess(GResponses.ConnectionsResponse connectionsResponse) {
                if (connectionsResponse.optional.apis.video == null || connectionsResponse.optional.apis.video.size() == 0) {
                    return;
                }
                VideoUploadRequests.setHost(connectionsResponse.optional.apis.video.get((int) (Math.random() * ((double) connectionsResponse.optional.apis.video.size()))));
            }
        });
    }
}
