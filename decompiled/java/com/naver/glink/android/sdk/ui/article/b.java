package com.naver.glink.android.sdk.ui.article;

import android.app.Activity;
import android.app.Fragment;
import android.content.ComponentCallbacks2;
import android.content.DialogInterface;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.f;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.model.BaseModel;
import com.naver.glink.android.sdk.ui.a;
import com.naver.glink.android.sdk.ui.a.e;
import com.naver.glink.android.sdk.ui.write.d;
import com.naver.glink.android.sdk.ui.write.model.WritingArticle;
import java.util.List;

/* JADX INFO: compiled from: ArticleCompat.java */
/* JADX INFO: loaded from: classes5.dex */
public class b {
    static void a(final Fragment fragment, int i) {
        if (!f.a(fragment.getActivity())) {
            com.naver.glink.android.sdk.ui.a.a(fragment.getFragmentManager(), fragment.getString(R.string.internet_not_connected_error));
            return;
        }
        d dVarA = d.a(WritingArticle.a(-1, i).a());
        dVarA.a(new d.InterfaceC0099d() { // from class: com.naver.glink.android.sdk.ui.article.b.1
            @Override // com.naver.glink.android.sdk.ui.write.d.InterfaceC0099d
            public void a(Responses.WriteArticleResponse writeArticleResponse, VolleyError volleyError) {
                String string;
                if (volleyError != null) {
                    string = fragment.getResources().getString(R.string.internet_not_connected_error);
                } else {
                    string = writeArticleResponse.getError().errorMessage;
                }
                com.naver.glink.android.sdk.ui.a.b(fragment.getFragmentManager(), string, new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.article.b.1.1
                    @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a, android.content.DialogInterface.OnClickListener
                    public void onClick(DialogInterface dialogInterface, int i2) {
                        com.naver.glink.android.sdk.ui.a.b.a(fragment.getActivity());
                    }
                });
            }
        });
        com.naver.glink.android.sdk.ui.a.b.a(fragment.getActivity(), dVarA);
    }

    static void a(final Fragment fragment, final int i, boolean z) {
        if (!z) {
            com.naver.glink.android.sdk.ui.a.a(fragment.getFragmentManager(), fragment.getString(R.string.delete_confirm_message), new a.AbstractDialogInterfaceOnClickListenerC0079a() { // from class: com.naver.glink.android.sdk.ui.article.b.2
                @Override // com.naver.glink.android.sdk.ui.a.AbstractDialogInterfaceOnClickListenerC0079a
                public void a(DialogInterface dialogInterface, int i2) {
                    b.a(fragment, i, true);
                }
            });
        } else {
            (com.naver.glink.android.sdk.c.f() ? Requests.deleteArticleRequest(i) : GRequests.deleteArticleRequest(i)).execute(fragment.getActivity(), new RequestListener<Responses.SuccessResponse>(true) { // from class: com.naver.glink.android.sdk.ui.article.b.3
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.SuccessResponse successResponse) {
                    com.naver.glink.android.sdk.ui.tabs.b.d();
                    ComponentCallbacks2 componentCallbacks2 = fragment;
                    if (componentCallbacks2 instanceof e) {
                        ((e) componentCallbacks2).a(new a(i));
                    }
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.SuccessResponse successResponse, VolleyError volleyError) {
                    if (successResponse == null || !successResponse.hasErrorMessage()) {
                        return;
                    }
                    com.naver.glink.android.sdk.ui.a.a(fragment.getFragmentManager(), successResponse.getError().errorMessage);
                }
            });
        }
    }

    public static void a(Activity activity, int i, List<String> list) {
        if (activity.getFragmentManager().findFragmentByTag("image") != null) {
            return;
        }
        activity.getFragmentManager().beginTransaction().add(com.naver.glink.android.sdk.ui.widget.a.b.a(i, list), "image").commit();
    }

    /* JADX INFO: compiled from: ArticleCompat.java */
    public static class a extends BaseModel {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final int f256a;

        a(int i) {
            this.f256a = i;
        }
    }
}
