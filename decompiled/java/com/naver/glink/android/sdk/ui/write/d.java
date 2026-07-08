package com.naver.glink.android.sdk.ui.write;

import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.text.InputFilter;
import android.text.TextUtils;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.AbsListView;
import android.widget.BaseAdapter;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.TextView;
import android.widget.Toast;
import com.android.volley.VolleyError;
import com.bumptech.glide.Glide;
import com.bumptech.glide.signature.StringSignature;
import com.facebook.internal.security.CertificateUtil;
import com.naver.glink.android.sdk.Glink;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.f;
import com.naver.glink.android.sdk.a.i;
import com.naver.glink.android.sdk.a.j;
import com.naver.glink.android.sdk.a.n;
import com.naver.glink.android.sdk.api.CacheRequests;
import com.naver.glink.android.sdk.api.GResponses;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.api.request.VideoUploadRequests;
import com.naver.glink.android.sdk.c;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.model.Menu;
import com.naver.glink.android.sdk.ui.ItemsDialogFragment;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.a.g;
import com.naver.glink.android.sdk.ui.write.a;
import com.naver.glink.android.sdk.ui.write.c;
import com.naver.glink.android.sdk.ui.write.model.Attachment;
import com.naver.glink.android.sdk.ui.write.model.ImageAttachment;
import com.naver.glink.android.sdk.ui.write.model.Text;
import com.naver.glink.android.sdk.ui.write.model.VideoAttachment;
import com.naver.glink.android.sdk.ui.write.model.WritingArticle;
import com.squareup.otto.Subscribe;
import java.io.File;
import java.lang.ref.WeakReference;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.Iterator;
import java.util.List;
import org.hcg.IF.IF;

/* JADX INFO: compiled from: WriteFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class d extends com.naver.glink.android.sdk.ui.a.c {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    static final int f489a = 209715200;
    private static final int b = 500;
    private static final int c = 501;
    private static final int d = 502;
    private static final int e = 503;
    private static final String f = "com.naver.glink.ARG_ARTICLE";
    private WritingArticle g;
    private e h;
    private Responses.WriteArticleResponse i;
    private Responses.AttachAuthResponse j;
    private List<Request<? extends Response>> k;
    private List<Attachment> l = new ArrayList();
    private boolean m;
    private boolean n;
    private boolean o;
    private Responses.SaveArticleResponse p;
    private InterfaceC0099d q;
    private EditText r;
    private EditText s;

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.write.d$d, reason: collision with other inner class name */
    /* JADX INFO: compiled from: WriteFragment.java */
    public interface InterfaceC0099d {
        void a(Responses.WriteArticleResponse writeArticleResponse, VolleyError volleyError);
    }

    public static d a(WritingArticle writingArticle) {
        d dVar = new d();
        Bundle bundle = new Bundle();
        bundle.putParcelable(f, writingArticle);
        dVar.setArguments(bundle);
        return dVar;
    }

    @Override // android.app.Fragment
    public void onCreate(Bundle bundle) {
        super.onCreate(bundle);
        if (getArguments() != null) {
            WritingArticle writingArticle = (WritingArticle) getArguments().getParcelable(f);
            this.g = writingArticle;
            if (writingArticle != null) {
                writingArticle.b(com.naver.glink.android.sdk.c.b() ? 4 : 2);
            }
        }
    }

    @Override // android.app.ListFragment, android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        return layoutInflater.inflate(R.layout.fragment_write, viewGroup, false);
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.ListFragment, android.app.Fragment
    public void onViewCreated(View view, Bundle bundle) {
        super.onViewCreated(view, bundle);
        if (com.naver.glink.android.sdk.ui.a.b.a() && bundle != null) {
            com.naver.glink.android.sdk.c.g(getActivity());
            return;
        }
        if (com.naver.glink.android.sdk.c.b()) {
            view.findViewById(R.id.navigation_for_portrait).setVisibility(8);
        } else {
            a(view.findViewById(R.id.navigation_for_portrait), (ViewGroup) null);
        }
        View viewFindViewById = view.findViewById(R.id.pick_image);
        com.naver.glink.android.sdk.c.e().a(viewFindViewById, R.drawable.gl_btn_flpic);
        viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.write.d.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (d.this.i == null) {
                    return;
                }
                d.this.n();
            }
        });
        View viewFindViewById2 = view.findViewById(R.id.pick_movie);
        com.naver.glink.android.sdk.c.e().a(viewFindViewById2, R.drawable.gl_btn_flmov);
        viewFindViewById2.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.write.d.12
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                if (d.this.i == null) {
                    return;
                }
                d.this.o();
            }
        });
        getListView().setFocusable(false);
        getListView().setOnScrollListener(new AbsListView.OnScrollListener() { // from class: com.naver.glink.android.sdk.ui.write.d.16
            @Override // android.widget.AbsListView.OnScrollListener
            public void onScrollStateChanged(AbsListView absListView, int i) {
            }

            /* JADX WARN: Type inference failed for: r1v13, types: [boolean] */
            @Override // android.widget.AbsListView.OnScrollListener
            public void onScroll(AbsListView absListView, int i, int i2, int i3) {
                if (d.this.r != null && i > com.naver.glink.android.sdk.c.b() && d.this.r.isFocused()) {
                    d dVar = d.this;
                    dVar.a(dVar.r);
                }
                if (d.this.s != null) {
                    if (i <= (com.naver.glink.android.sdk.c.b() ? 2 : 1) || !d.this.s.isFocused()) {
                        return;
                    }
                    d dVar2 = d.this;
                    dVar2.a(dVar2.s);
                }
            }
        });
        d();
        if (com.naver.glink.android.sdk.c.g()) {
            com.naver.glink.android.sdk.ui.write.c.b(getActivity());
        }
    }

    @Override // com.naver.glink.android.sdk.ui.a.c, android.app.Fragment
    public void onResume() {
        super.onResume();
        if (this.o) {
            a(false);
            return;
        }
        if (getView() != null) {
            getView().postDelayed(new Runnable() { // from class: com.naver.glink.android.sdk.ui.write.d.17
                @Override // java.lang.Runnable
                public void run() {
                    if (d.this.h != null) {
                        d.this.h.notifyDataSetChanged();
                    }
                }
            }, 300L);
        }
        Responses.SaveArticleResponse saveArticleResponse = this.p;
        if (saveArticleResponse != null) {
            a(saveArticleResponse);
        }
        com.naver.glink.android.sdk.c.l();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void c() {
        Request<Responses.WriteArticleResponse> requestModifyArticleRequest;
        if (!com.naver.glink.android.sdk.login.a.a((Context) getActivity())) {
            com.naver.glink.android.sdk.login.a.b(getActivity(), new c(this)).a(com.naver.glink.android.sdk.c.f() ? getString(R.string.require_login_message) : getString(R.string.need_login), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.write.d.18
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a, android.content.DialogInterface.OnClickListener
                public void onClick(DialogInterface dialogInterface, int i) {
                    if (i != -1) {
                        d.this.a(false);
                    }
                }
            }).a();
            return;
        }
        if (CacheRequests.getCafeResponse() == null) {
            CacheRequests.loadCafeResponse(getActivity(), new RequestListener<Responses.CafeResponse>() { // from class: com.naver.glink.android.sdk.ui.write.d.19
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.CafeResponse cafeResponse) {
                    d.this.c();
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.CafeResponse cafeResponse, VolleyError volleyError) {
                    d.this.a(false);
                    Response.showErrorToast(d.this.getActivity(), cafeResponse);
                }
            });
        } else if (this.i == null) {
            if (this.g.g()) {
                requestModifyArticleRequest = com.naver.glink.android.sdk.c.f() ? Requests.writeArticleRequest() : GRequests.writeArticleRequest();
            } else {
                requestModifyArticleRequest = com.naver.glink.android.sdk.c.f() ? Requests.modifyArticleRequest(this.g.b()) : GRequests.modifyArticleRequest(this.g.b());
            }
            requestModifyArticleRequest.execute(getActivity(), new RequestListener<Responses.WriteArticleResponse>(true) { // from class: com.naver.glink.android.sdk.ui.write.d.20
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.WriteArticleResponse writeArticleResponse) {
                    if (d.this.g.c() != -1 && writeArticleResponse.getMenu(d.this.g.c()) == null) {
                        d.this.g.a(-1);
                        com.naver.glink.android.sdk.ui.a.a(d.this.getFragmentManager(), d.this.getString(R.string.write_permission_error));
                    }
                    d.this.i = writeArticleResponse;
                    d.this.g.a(d.this.i);
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.WriteArticleResponse writeArticleResponse, VolleyError volleyError) {
                    if (d.this.q != null) {
                        d.this.q.a(writeArticleResponse, volleyError);
                    }
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: b, reason: merged with bridge method [inline-methods] */
                public void onFinally(Responses.WriteArticleResponse writeArticleResponse, VolleyError volleyError) {
                    if (d.this.getListAdapter() == null) {
                        d.this.h = d.this.new e();
                        d dVar = d.this;
                        dVar.setListAdapter(dVar.h);
                    }
                    d.this.h.notifyDataSetChanged();
                }
            });
        }
    }

    private void d() {
        final ArrayList arrayList = new ArrayList();
        for (final ImageAttachment imageAttachment : this.g.m()) {
            if (imageAttachment.f520a == null) {
                arrayList.add(imageAttachment);
                com.naver.glink.android.sdk.ui.write.a.a(getActivity(), imageAttachment.d, new a.InterfaceC0098a() { // from class: com.naver.glink.android.sdk.ui.write.d.21
                    @Override // com.naver.glink.android.sdk.ui.write.a.InterfaceC0098a
                    public void a(Uri uri) {
                        if (d.this.getActivity() == null) {
                            return;
                        }
                        File fileB = com.naver.glink.android.sdk.ui.write.a.b(d.this.getActivity());
                        if (uri != null && uri.getPath().contains(fileB.getPath())) {
                            d.this.g.a(imageAttachment, new ImageAttachment(uri));
                        }
                        arrayList.remove(imageAttachment);
                        if (arrayList.isEmpty()) {
                            d.this.c();
                        }
                    }
                });
            }
        }
        if (arrayList.isEmpty()) {
            c();
        }
    }

    @Subscribe
    public void a(c.a aVar) {
        a(this.r);
        a(this.s);
    }

    public void a(InterfaceC0099d interfaceC0099d) {
        this.q = interfaceC0099d;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void e() {
        int iIndexOf;
        if (this.i == null) {
            c();
            return;
        }
        ArrayList arrayList = new ArrayList();
        Iterator<Menu> it = this.i.menus.iterator();
        while (it.hasNext()) {
            arrayList.add(it.next().getMenuName());
        }
        Iterator<Menu> it2 = this.i.menus.iterator();
        while (true) {
            if (!it2.hasNext()) {
                iIndexOf = -1;
                break;
            }
            Menu next = it2.next();
            if (this.g.c() == next.getMenuId()) {
                iIndexOf = this.i.menus.indexOf(next);
                break;
            }
        }
        ItemsDialogFragment.newInstance(getString(R.string.select_menu), arrayList, iIndexOf).show(getFragmentManager(), ItemsDialogFragment.MENU_DIALOG_TAG);
    }

    @Subscribe
    public void a(ItemsDialogFragment.ItemClickedEvent itemClickedEvent) {
        if (this.i != null && TextUtils.equals(itemClickedEvent.tag, ItemsDialogFragment.MENU_DIALOG_TAG)) {
            this.g.a(this.i.menus.get(itemClickedEvent.which).getMenuId());
            this.h.notifyDataSetChanged();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(boolean z) {
        if (!isResumed()) {
            this.o = true;
        } else if (z) {
            b(new Runnable() { // from class: com.naver.glink.android.sdk.ui.write.d.22
                @Override // java.lang.Runnable
                public void run() {
                    com.naver.glink.android.sdk.ui.a.b.a(d.this.getActivity());
                }
            });
        } else {
            com.naver.glink.android.sdk.ui.a.b.a(getActivity());
        }
    }

    public void b(final Runnable runnable) {
        j();
        if (this.g.i()) {
            com.naver.glink.android.sdk.ui.a.b.a(getActivity());
        } else {
            if (this.n) {
                return;
            }
            this.n = true;
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), getString(R.string.cancel_article_write_confirm_message), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.write.d.2
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i) {
                    Runnable runnable2 = runnable;
                    if (runnable2 != null) {
                        runnable2.run();
                    }
                }

                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void b(DialogInterface dialogInterface) {
                    super.b(dialogInterface);
                    d.this.n = false;
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void l() throws Throwable {
        j();
        String strH = this.g.h();
        if (!TextUtils.isEmpty(strH)) {
            Toast.makeText(getActivity(), strH, 1).show();
            return;
        }
        if (!f.a(getActivity())) {
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), getString(R.string.internet_not_connected_error));
            return;
        }
        if (!g.b()) {
            g.a(getActivity(), getString(R.string.article_save_progress_message), this.g.e().size() != 1);
        }
        List<Attachment> listL = this.g.l();
        listL.removeAll(this.l);
        if (listL.size() > 0) {
            a(listL);
        } else {
            (com.naver.glink.android.sdk.c.f() ? Requests.saveArticleRequest(this.g) : GRequests.saveArticleRequest(this.g)).execute(getActivity(), new RequestListener<Responses.SaveArticleResponse>() { // from class: com.naver.glink.android.sdk.ui.write.d.3
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.SaveArticleResponse saveArticleResponse) {
                    d.this.p = saveArticleResponse;
                    d.this.a(saveArticleResponse);
                    if (d.this.g.g()) {
                        com.naver.glink.android.sdk.b.a(saveArticleResponse.menuId, d.this.g.m().size(), d.this.g.n().size());
                    }
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.SaveArticleResponse saveArticleResponse, VolleyError volleyError) {
                    if (saveArticleResponse == null || !saveArticleResponse.hasErrorMessage()) {
                        return;
                    }
                    com.naver.glink.android.sdk.ui.a.a(d.this.getFragmentManager(), saveArticleResponse.getError().errorMessage);
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: b, reason: merged with bridge method [inline-methods] */
                public void onFinally(Responses.SaveArticleResponse saveArticleResponse, VolleyError volleyError) {
                    g.a();
                }
            });
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Responses.SaveArticleResponse saveArticleResponse) {
        a(new a(saveArticleResponse));
        com.naver.glink.android.sdk.ui.write.a.a(getActivity());
        com.naver.glink.android.sdk.ui.a.b.a(getActivity());
        Toast.makeText(getActivity(), R.string.article_save_complete_message, 0).show();
        g.a();
    }

    private void a(List<Attachment> list) throws Throwable {
        if (this.j == null) {
            (com.naver.glink.android.sdk.c.f() ? Requests.attachAuthRequest() : GRequests.photoKeyRequest()).execute(getActivity(), new RequestListener<Responses.AttachAuthResponse>() { // from class: com.naver.glink.android.sdk.ui.write.d.4
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.AttachAuthResponse attachAuthResponse) throws Throwable {
                    d.this.j = attachAuthResponse;
                    d.this.l();
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.AttachAuthResponse attachAuthResponse, VolleyError volleyError) {
                    g.a();
                }
            });
            return;
        }
        this.k = new ArrayList();
        if (com.naver.glink.android.sdk.c.g()) {
            com.naver.glink.android.sdk.ui.write.c.b();
        }
        for (Attachment attachment : list) {
            if (attachment instanceof ImageAttachment) {
                final ImageAttachment imageAttachment = (ImageAttachment) attachment;
                String strA = com.naver.glink.android.sdk.a.d.a(getActivity(), imageAttachment.d);
                if (TextUtils.isEmpty(strA)) {
                    this.l.add(attachment);
                } else {
                    File file = new File(strA);
                    if (com.naver.glink.android.sdk.c.f()) {
                        final Request<Responses.AttachImageResponse> requestAttachImageRequest = Requests.attachImageRequest(this.j, file);
                        requestAttachImageRequest.execute(getActivity(), new RequestListener<Responses.AttachImageResponse>() { // from class: com.naver.glink.android.sdk.ui.write.d.5
                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onSuccess(Responses.AttachImageResponse attachImageResponse) {
                                d.this.a(imageAttachment, requestAttachImageRequest, attachImageResponse, null);
                            }

                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onFailure(Responses.AttachImageResponse attachImageResponse, VolleyError volleyError) {
                                d.this.a(imageAttachment, requestAttachImageRequest, attachImageResponse, volleyError);
                            }
                        });
                        this.k.add(requestAttachImageRequest);
                    } else {
                        final Request<GResponses.AttachImageResponse> requestAttachImageRequest2 = GRequests.attachImageRequest(this.j, file);
                        requestAttachImageRequest2.execute(getActivity(), new RequestListener<GResponses.AttachImageResponse>() { // from class: com.naver.glink.android.sdk.ui.write.d.6
                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onSuccess(GResponses.AttachImageResponse attachImageResponse) {
                                d.this.a(imageAttachment, requestAttachImageRequest2, attachImageResponse, null);
                            }

                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onFailure(GResponses.AttachImageResponse attachImageResponse, VolleyError volleyError) {
                                d.this.a(imageAttachment, requestAttachImageRequest2, attachImageResponse, volleyError);
                            }
                        });
                        this.k.add(requestAttachImageRequest2);
                    }
                }
            } else if (attachment instanceof VideoAttachment) {
                final VideoAttachment videoAttachment = (VideoAttachment) attachment;
                String strA2 = com.naver.glink.android.sdk.a.d.a(getActivity(), videoAttachment.d);
                if (TextUtils.isEmpty(strA2)) {
                    this.l.add(attachment);
                } else {
                    File file2 = new File(strA2);
                    if (com.naver.glink.android.sdk.c.f()) {
                        final Request<Responses.AttachMovieResponse> requestAttachMovieRequest = Requests.attachMovieRequest(this.j, file2);
                        requestAttachMovieRequest.execute(getActivity(), new RequestListener<Responses.AttachMovieResponse>() { // from class: com.naver.glink.android.sdk.ui.write.d.7
                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onSuccess(Responses.AttachMovieResponse attachMovieResponse) {
                                d.this.a(videoAttachment, requestAttachMovieRequest, attachMovieResponse, null);
                            }

                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onFailure(Responses.AttachMovieResponse attachMovieResponse, VolleyError volleyError) {
                                d.this.a(videoAttachment, requestAttachMovieRequest, attachMovieResponse, volleyError);
                            }
                        });
                        this.k.add(requestAttachMovieRequest);
                    } else {
                        final com.naver.glink.android.sdk.ui.write.c cVarA = com.naver.glink.android.sdk.ui.write.c.a();
                        final Request<? extends Response> requestA = cVarA.a(getActivity(), file2, new RequestListener<VideoUploadRequests.UploadKeyResponse>() { // from class: com.naver.glink.android.sdk.ui.write.d.8
                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onSuccess(VideoUploadRequests.UploadKeyResponse uploadKeyResponse) {
                                super.onSuccess(uploadKeyResponse);
                                cVarA.a(d.this.getActivity(), uploadKeyResponse.key);
                            }

                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onFailure(VideoUploadRequests.UploadKeyResponse uploadKeyResponse, VolleyError volleyError) {
                                d.this.a(videoAttachment, null, uploadKeyResponse, volleyError);
                            }
                        });
                        if (requestA == null) {
                            a(videoAttachment, null, null, new VolleyError());
                            return;
                        } else {
                            cVarA.a(new c.a() { // from class: com.naver.glink.android.sdk.ui.write.d.9
                                @Override // com.naver.glink.android.sdk.ui.write.c.a
                                public void a(Response response, Request request) {
                                    d.this.a(videoAttachment, requestA, response, null);
                                }

                                @Override // com.naver.glink.android.sdk.ui.write.c.a
                                public void a(int i, int i2) {
                                    if (d.this.g == null || d.this.g.e().size() - 1 <= 0) {
                                        return;
                                    }
                                    g.a((100 / (d.this.g.e().size() - 1)) / i2);
                                }

                                @Override // com.naver.glink.android.sdk.ui.write.c.a
                                public void a(Response response, VolleyError volleyError, Request request) {
                                    d.this.a(videoAttachment, requestA, response, volleyError);
                                }
                            });
                            this.k.add(requestA);
                        }
                    }
                }
            } else {
                continue;
            }
        }
        if (com.naver.glink.android.sdk.c.g()) {
            com.naver.glink.android.sdk.ui.write.c.a(getActivity());
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void a(Attachment attachment, Request<? extends Response> request, Response response, VolleyError volleyError) {
        if (volleyError == null && response.getError() == null) {
            attachment.a(response);
            if (this.g != null && r4.e().size() - 1 > 0 && (!com.naver.glink.android.sdk.c.g() || !(attachment instanceof VideoAttachment))) {
                g.a(100 / (this.g.e().size() - 1));
            }
            List<Request<? extends Response>> list = this.k;
            if (list != null) {
                list.remove(request);
                if (this.k.isEmpty()) {
                    this.k = null;
                    l();
                    return;
                }
                return;
            }
            return;
        }
        a(response, volleyError);
    }

    private void a(Response response, VolleyError volleyError) {
        if (volleyError != null) {
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), getString(R.string.article_save_fail_message), getString(R.string.retry), getString(R.string.cancel), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.write.d.10
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i) throws Throwable {
                    d.this.l();
                }
            });
        } else if (response.getError() != null) {
            String string = response.getError().errorMessage;
            if (TextUtils.equals(string, "illegal type of image file.")) {
                string = getString(R.string.image_upload_fail_message);
            }
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), string);
        }
        this.j = null;
        m();
        if (com.naver.glink.android.sdk.c.g()) {
            com.naver.glink.android.sdk.ui.write.c.b();
        }
        g.a();
    }

    private void m() {
        List<Request<? extends Response>> list = this.k;
        if (list != null) {
            Iterator<Request<? extends Response>> it = list.iterator();
            while (it.hasNext()) {
                it.next().cancel();
            }
            this.k = null;
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void n() {
        if (this.m) {
            return;
        }
        if (!com.naver.glink.android.sdk.ui.write.b.a(this, "android.permission.READ_EXTERNAL_STORAGE")) {
            com.naver.glink.android.sdk.ui.write.b.a(this, 502, "android.permission.READ_EXTERNAL_STORAGE");
            return;
        }
        Intent intent = new Intent("android.intent.action.PICK");
        intent.setType(IF.IMAGE_UNSPECIFIED);
        if (com.naver.glink.android.sdk.a.c.a(getActivity(), intent)) {
            this.m = true;
            startActivityForResult(intent, 500);
        } else {
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), getString(R.string.attachment_add_fail_message));
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void o() {
        if (this.m) {
            return;
        }
        if (!com.naver.glink.android.sdk.ui.write.b.a(this, "android.permission.READ_EXTERNAL_STORAGE")) {
            com.naver.glink.android.sdk.ui.write.b.a(this, 503, "android.permission.READ_EXTERNAL_STORAGE");
            return;
        }
        Intent intent = new Intent("android.intent.action.PICK");
        intent.setType("video/*");
        intent.putExtra("android.intent.extra.LOCAL_ONLY", true);
        if (com.naver.glink.android.sdk.a.c.a(getActivity(), intent)) {
            this.m = true;
            startActivityForResult(intent, 501);
        } else {
            com.naver.glink.android.sdk.ui.a.a(getFragmentManager(), getString(R.string.attachment_add_fail_message));
        }
    }

    public WritingArticle a() {
        return this.g;
    }

    @Override // android.app.Fragment
    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        if (i != 502) {
            if (i == 503) {
                if (com.naver.glink.android.sdk.ui.write.b.a(iArr)) {
                    o();
                } else {
                    Toast.makeText(getActivity(), R.string.movie_permission_setting_message, 1).show();
                }
            }
        } else if (com.naver.glink.android.sdk.ui.write.b.a(iArr)) {
            n();
        } else {
            Toast.makeText(getActivity(), R.string.image_permission_setting_message, 1).show();
        }
        super.onRequestPermissionsResult(i, strArr, iArr);
    }

    @Override // android.app.Fragment
    public void onActivityResult(int i, int i2, Intent intent) {
        this.m = false;
        if (i2 == -1) {
            if (i == 500) {
                com.naver.glink.android.sdk.ui.write.a.a(getActivity(), intent.getData(), new a.InterfaceC0098a() { // from class: com.naver.glink.android.sdk.ui.write.d.11
                    @Override // com.naver.glink.android.sdk.ui.write.a.InterfaceC0098a
                    public void a(Uri uri) {
                        d.this.g.a(new ImageAttachment(uri));
                        d.this.h.notifyDataSetChanged();
                        d.this.getListView().setSelection(d.this.getListView().getCount() - 1);
                    }
                });
            } else if (i == 501) {
                Uri data = intent.getData();
                if (com.naver.glink.android.sdk.a.d.b(getActivity(), data) < 209715200) {
                    this.g.a(new VideoAttachment(data));
                    this.h.notifyDataSetChanged();
                    getListView().setSelection(getListView().getCount() - 1);
                } else {
                    a(new Runnable() { // from class: com.naver.glink.android.sdk.ui.write.d.13
                        @Override // java.lang.Runnable
                        public void run() {
                            com.naver.glink.android.sdk.ui.a.a(d.this.getFragmentManager(), d.this.getString(R.string.movie_over_limit_size_message));
                        }
                    });
                }
            }
        }
        super.onActivityResult(i, i2, intent);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public View a(View view, ViewGroup viewGroup) {
        if (view == null) {
            view = LayoutInflater.from(getActivity()).inflate(R.layout.item_write_navigation, viewGroup, false);
        }
        view.setPadding(n.a(11.0f), n.a(24.0f, 18.0f), n.a(11.0f), 0);
        view.findViewById(R.id.cancel).setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.write.d.14
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) {
                d.this.a(true);
            }
        });
        View viewFindViewById = view.findViewById(R.id.save);
        com.naver.glink.android.sdk.c.e().f(viewFindViewById);
        viewFindViewById.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.write.d.15
            @Override // android.view.View.OnClickListener
            public void onClick(View view2) throws Throwable {
                d.this.l();
            }
        });
        return view;
    }

    /* JADX INFO: compiled from: WriteFragment.java */
    public static class a extends BaseModel {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final Responses.SaveArticleResponse f512a;

        a(Responses.SaveArticleResponse saveArticleResponse) {
            this.f512a = saveArticleResponse;
        }
    }

    /* JADX INFO: compiled from: WriteFragment.java */
    static class b {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        final int f513a;
        final int b;
        final int c;
        final int d;
        final int e;

        b(int i, int i2, int i3, int i4, int i5) {
            this.f513a = i;
            this.b = i2;
            this.c = i3;
            this.d = i4;
            this.e = i5;
        }
    }

    /* JADX INFO: compiled from: WriteFragment.java */
    private static class c implements Glink.OnLoggedInListener {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        private final WeakReference<d> f514a;

        c(d dVar) {
            this.f514a = new WeakReference<>(dVar);
        }

        @Override // com.naver.glink.android.sdk.Glink.OnLoggedInListener
        public void onLoggedIn(boolean z) {
            d dVar = this.f514a.get();
            if (dVar == null || dVar.getActivity() == null) {
                return;
            }
            if (z) {
                dVar.c();
            } else {
                dVar.a(false);
            }
        }
    }

    /* JADX INFO: compiled from: WriteFragment.java */
    class e extends BaseAdapter {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        static final int f515a = 200;
        static final int b = 0;
        static final int c = 1;
        static final int d = 2;
        static final int e = 3;
        final List<Integer> f;
        final List<b> g = Arrays.asList(new b(R.id.attachment1, R.id.thumbnail1, R.id.delete_attachment1, R.id.video_icon1, R.id.video_gradient1), new b(R.id.attachment2, R.id.thumbnail2, R.id.delete_attachment2, R.id.video_icon2, R.id.video_gradient2), new b(R.id.attachment3, R.id.thumbnail3, R.id.delete_attachment3, R.id.video_icon3, R.id.video_gradient3), new b(R.id.attachment4, R.id.thumbnail4, R.id.delete_attachment4, R.id.video_icon4, R.id.video_gradient4));

        @Override // android.widget.Adapter
        public long getItemId(int i) {
            return i;
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getViewTypeCount() {
            return 4;
        }

        e() {
            ArrayList arrayList = new ArrayList();
            if (com.naver.glink.android.sdk.c.b()) {
                arrayList.add(0);
            }
            arrayList.add(1);
            arrayList.add(2);
            arrayList.add(3);
            this.f = Collections.unmodifiableList(arrayList);
        }

        @Override // android.widget.BaseAdapter, android.widget.Adapter
        public int getItemViewType(int i) {
            return this.f.get(Math.min(i, r0.size() - 1)).intValue();
        }

        @Override // android.widget.Adapter
        public int getCount() {
            return (this.f.size() - 1) + d.this.g.o();
        }

        @Override // android.widget.Adapter
        public Object getItem(int i) {
            int itemViewType = getItemViewType(i);
            if (itemViewType == 0 || itemViewType == 1) {
                return null;
            }
            if (itemViewType == 2) {
                return d.this.g.e().get(0);
            }
            if (itemViewType == 3) {
                return d.this.g.c(i - (this.f.size() - 1));
            }
            throw new IllegalStateException("지원하지 않는 view type 입니다.");
        }

        @Override // android.widget.Adapter
        public View getView(int i, View view, ViewGroup viewGroup) {
            int itemViewType = getItemViewType(i);
            if (itemViewType == 0) {
                return d.this.a(view, viewGroup);
            }
            if (itemViewType == 1) {
                return a(view, viewGroup);
            }
            if (itemViewType == 2) {
                return a((Text) getItem(i), view, viewGroup);
            }
            if (itemViewType == 3) {
                return a((List<Attachment>) getItem(i), view, viewGroup);
            }
            throw new IllegalStateException("지원하지 않는 viewType 입니다.");
        }

        private View a(View view, ViewGroup viewGroup) {
            boolean z;
            if (view == null) {
                view = LayoutInflater.from(d.this.getActivity()).inflate(R.layout.item_write_header, viewGroup, false);
                z = true;
            } else {
                z = false;
            }
            TextView textView = (TextView) view.findViewById(R.id.menus_button);
            Menu menu = d.this.i == null ? null : d.this.i.getMenu(d.this.g.c());
            if (menu == null) {
                textView.setText(d.this.getString(R.string.select_menu_button));
            } else {
                textView.setText(menu.getMenuName());
            }
            textView.setOnClickListener(new j() { // from class: com.naver.glink.android.sdk.ui.write.d.e.1
                @Override // com.naver.glink.android.sdk.a.j
                public void a(View view2) {
                    d.this.e();
                }
            });
            d.this.r = (EditText) view.findViewById(R.id.subject);
            d.this.r.setText(d.this.g.d());
            if (z) {
                d.this.r.setFilters(new InputFilter[]{new com.naver.glink.android.sdk.a.b(200)});
                d.this.r.addTextChangedListener(new com.naver.glink.android.sdk.a.e() { // from class: com.naver.glink.android.sdk.ui.write.d.e.2
                    @Override // com.naver.glink.android.sdk.a.e, android.text.TextWatcher
                    public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                        d.this.g.a(charSequence.toString());
                    }
                });
            }
            return view;
        }

        private View a(Text text, View view, ViewGroup viewGroup) {
            boolean z = false;
            if (view == null) {
                view = LayoutInflater.from(d.this.getActivity()).inflate(R.layout.item_write_text, viewGroup, false);
                z = true;
            }
            d.this.s = (EditText) view.findViewById(R.id.content);
            d.this.s.setText(text.a());
            d.this.s.setTag(text);
            if (z) {
                d.this.s.addTextChangedListener(new com.naver.glink.android.sdk.a.e() { // from class: com.naver.glink.android.sdk.ui.write.d.e.3
                    @Override // com.naver.glink.android.sdk.a.e, android.text.TextWatcher
                    public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                        if (d.this.s.getTag() != null) {
                            ((Text) d.this.s.getTag()).a(charSequence.toString());
                        }
                    }
                });
            }
            return view;
        }

        private View a(List<Attachment> list, View view, ViewGroup viewGroup) {
            int i = 0;
            if (view == null) {
                view = LayoutInflater.from(d.this.getActivity()).inflate(R.layout.item_write_attachments, viewGroup, false);
                ViewGroup.LayoutParams layoutParams = view.getLayoutParams();
                layoutParams.height = (com.naver.glink.android.sdk.c.h().c * 77) / ((d.this.g.f() * 128) + ((d.this.g.f() - 1) * 4));
                view.setLayoutParams(layoutParams);
            }
            while (i < this.g.size()) {
                b bVar = this.g.get(i);
                if (i < d.this.g.f()) {
                    a(view, bVar, i < list.size() ? list.get(i) : null);
                } else {
                    view.findViewById(bVar.f513a).setVisibility(8);
                }
                i++;
            }
            return view;
        }

        private void a(View view, b bVar, final Attachment attachment) {
            View viewFindViewById = view.findViewById(bVar.f513a);
            if (attachment == null) {
                viewFindViewById.setVisibility(4);
                return;
            }
            viewFindViewById.setVisibility(0);
            ImageView imageView = (ImageView) view.findViewById(bVar.b);
            if (attachment instanceof ImageAttachment) {
                Uri uriI = ((ImageAttachment) attachment).i();
                if (com.naver.glink.android.sdk.ui.write.a.a(d.this.getActivity(), uriI)) {
                    Glide.with(d.this.getActivity()).load(uriI).asBitmap().centerCrop().into(imageView);
                } else {
                    Glide.with(d.this.getActivity()).load(uriI).error(R.drawable.gl_img_write_nothumbnail_pic).centerCrop().into(i.a(imageView));
                }
                view.findViewById(bVar.d).setVisibility(8);
                view.findViewById(bVar.e).setVisibility(8);
            } else if (attachment instanceof VideoAttachment) {
                VideoAttachment videoAttachment = (VideoAttachment) attachment;
                Glide.with(d.this.getActivity()).load(videoAttachment.e()).signature(new StringSignature(videoAttachment.e() + CertificateUtil.DELIMITER + d.this)).error(R.drawable.gl_img_write_nothumbnail_mov).centerCrop().into(i.a(imageView));
                view.findViewById(bVar.d).setVisibility(0);
                view.findViewById(bVar.e).setVisibility(0);
            }
            view.findViewById(bVar.c).setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.write.d.e.4
                @Override // android.view.View.OnClickListener
                public void onClick(View view2) {
                    d.this.g.b(attachment);
                    d.this.h.notifyDataSetChanged();
                }
            });
        }
    }
}
