package com.naver.glink.android.sdk.ui.profile;

import android.app.Activity;
import android.content.Context;
import android.os.Handler;
import android.text.InputFilter;
import android.text.TextUtils;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.g;
import com.naver.glink.android.sdk.api.Response;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.GRequests;
import com.naver.glink.android.sdk.api.request.Request;
import com.naver.glink.android.sdk.api.request.Requests;
import java.util.HashMap;
import java.util.Map;
import org.apache.http.HttpStatus;

/* JADX INFO: compiled from: NickNameHelper.java */
/* JADX INFO: loaded from: classes5.dex */
public class a {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    static final int f400a = 20;
    private static final Map<Integer, Integer> b;
    private Request<Responses.AvailableResponse> c;
    private Handler d = new Handler();
    private InterfaceC0091a e;

    /* JADX INFO: renamed from: com.naver.glink.android.sdk.ui.profile.a$a, reason: collision with other inner class name */
    /* JADX INFO: compiled from: NickNameHelper.java */
    public interface InterfaceC0091a {
        void a();

        void a(Response response);

        void a(Response response, VolleyError volleyError);

        void a(Responses.AvailableResponse availableResponse, String str, boolean z, int i);
    }

    static {
        HashMap map = new HashMap();
        b = map;
        map.put(200, Integer.valueOf(R.string.available_nickname_message));
        map.put(400, Integer.valueOf(R.string.not_available_nickname_message));
        map.put(Integer.valueOf(HttpStatus.SC_UNAUTHORIZED), Integer.valueOf(R.string.already_exist_nickname_message));
        map.put(402, Integer.valueOf(R.string.exist_prohibit_word_nickname_message));
    }

    public a(InterfaceC0091a interfaceC0091a) {
        this.e = interfaceC0091a;
    }

    public void a(String str, boolean z, boolean z2, Responses.MemberResponse memberResponse, final Activity activity) {
        if (activity == null || activity.isFinishing()) {
            return;
        }
        Request<Responses.AvailableResponse> request = this.c;
        if (request != null) {
            request.cancel();
            this.c = null;
        }
        if (TextUtils.isEmpty(str)) {
            InterfaceC0091a interfaceC0091a = this.e;
            if (interfaceC0091a != null) {
                interfaceC0091a.a(null, a(activity), false, R.color.gray4);
                return;
            }
            return;
        }
        if (z && memberResponse != null && TextUtils.equals(memberResponse.nickname, str)) {
            InterfaceC0091a interfaceC0091a2 = this.e;
            if (interfaceC0091a2 != null) {
                interfaceC0091a2.a(null, a(activity), false, R.color.gray4);
                return;
            }
            return;
        }
        if (z2) {
            InterfaceC0091a interfaceC0091a3 = this.e;
            if (interfaceC0091a3 != null) {
                interfaceC0091a3.a();
            }
            final Request<Responses.AvailableResponse> requestNicknameAvailableRequest = com.naver.glink.android.sdk.c.f() ? Requests.nicknameAvailableRequest(str) : GRequests.nicknameAvailableRequest(str);
            this.c = requestNicknameAvailableRequest;
            this.d.postDelayed(new Runnable() { // from class: com.naver.glink.android.sdk.ui.profile.a.1
                @Override // java.lang.Runnable
                public void run() {
                    if (requestNicknameAvailableRequest == a.this.c) {
                        requestNicknameAvailableRequest.execute(activity, new RequestListener<Responses.AvailableResponse>() { // from class: com.naver.glink.android.sdk.ui.profile.a.1.1
                            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                            /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                            public void onSuccess(Responses.AvailableResponse availableResponse) {
                                if (requestNicknameAvailableRequest == a.this.c) {
                                    a.this.c = null;
                                    Integer numValueOf = (Integer) a.b.get(Integer.valueOf(availableResponse.messageCode));
                                    if (numValueOf == null) {
                                        numValueOf = Integer.valueOf(R.string.not_available_nickname_message);
                                    }
                                    String string = activity.getString(numValueOf.intValue());
                                    if (a.this.e != null) {
                                        a.this.e.a(availableResponse, string, availableResponse.available, availableResponse.available ? R.color.blue2 : R.color.red1);
                                    }
                                }
                            }
                        });
                    }
                }
            }, 1000L);
        }
    }

    public void a(String str, Responses.MemberResponse memberResponse, String str2, String str3, Activity activity) {
        Request<Response> requestMembersRequest;
        if (memberResponse == null || activity == null || memberResponse.getError() != null) {
            return;
        }
        if (com.naver.glink.android.sdk.c.f()) {
            requestMembersRequest = Requests.membersRequest(memberResponse.memberId, str, str2, str3);
        } else {
            requestMembersRequest = GRequests.membersRequest(memberResponse.memberId, str, str2, str3);
        }
        requestMembersRequest.execute(activity, new RequestListener<Response>(true) { // from class: com.naver.glink.android.sdk.ui.profile.a.2
            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            public void onSuccess(Response response) {
                a.this.e.a(response);
            }

            @Override // com.naver.glink.android.sdk.api.listener.RequestListener
            public void onFailure(Response response, VolleyError volleyError) {
                if (response == null || !response.hasErrorMessage()) {
                    return;
                }
                a.this.e.a(response, volleyError);
            }
        });
    }

    public void a(String str, Responses.MemberResponse memberResponse, Activity activity) {
        if (memberResponse == null || activity == null) {
            return;
        }
        if (memberResponse.getError().isNeedJoinError() || memberResponse.getError().isAgreeTermsError()) {
            Requests.joinRequest(str, g.c(activity).f101a, true).execute(activity, new RequestListener<Responses.JoinResponse>(true) { // from class: com.naver.glink.android.sdk.ui.profile.a.3
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.JoinResponse joinResponse) {
                    a.this.e.a(joinResponse);
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.JoinResponse joinResponse, VolleyError volleyError) {
                    if (joinResponse == null || !joinResponse.getError().isGeneralError()) {
                        return;
                    }
                    a.this.e.a(joinResponse, volleyError);
                }
            });
        }
    }

    public static InputFilter[] a() {
        if (com.naver.glink.android.sdk.c.f()) {
            return new InputFilter[]{new com.naver.glink.android.sdk.a.b(20)};
        }
        return new InputFilter[]{new InputFilter.LengthFilter(20)};
    }

    public static String a(Context context) {
        return context.getString(com.naver.glink.android.sdk.c.f() ? R.string.nickname_rule_message : R.string.nickname_rule_global_message);
    }
}
