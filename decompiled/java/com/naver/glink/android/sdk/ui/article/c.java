package com.naver.glink.android.sdk.ui.article;

import android.app.Activity;
import android.app.Dialog;
import android.app.DialogFragment;
import android.app.FragmentManager;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.text.InputFilter;
import android.text.TextUtils;
import android.util.Log;
import android.view.KeyEvent;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import com.android.volley.VolleyError;
import com.naver.glink.android.sdk.R;
import com.naver.glink.android.sdk.a.e;
import com.naver.glink.android.sdk.a.l;
import com.naver.glink.android.sdk.api.Responses;
import com.naver.glink.android.sdk.api.listener.RequestListener;
import com.naver.glink.android.sdk.api.request.CommentRequests;
import com.naver.glink.android.sdk.api.request.Requests;
import com.naver.glink.android.sdk.model.Comment;
import com.naver.glink.android.sdk.ui.widget.PreImeKeyListeningEditText;

/* JADX INFO: compiled from: CommentFragment.java */
/* JADX INFO: loaded from: classes5.dex */
public class c extends DialogFragment {

    /* JADX INFO: renamed from: a, reason: collision with root package name */
    public static final String f257a = "com.naver.glink.COMMENT_BACK_STACK";
    private static final String b = "CommentFragment";
    private static final int c = 1000;
    private Comment d;
    private int e;
    private PreImeKeyListeningEditText f;
    private Button g;

    public static c a() {
        Bundle bundle = new Bundle();
        c cVar = new c();
        cVar.setArguments(bundle);
        return cVar;
    }

    @Override // android.app.Fragment
    public View onCreateView(LayoutInflater layoutInflater, ViewGroup viewGroup, Bundle bundle) {
        View viewInflate = layoutInflater.inflate(R.layout.fragment_comment, viewGroup, false);
        PreImeKeyListeningEditText preImeKeyListeningEditText = (PreImeKeyListeningEditText) viewInflate.findViewById(R.id.comment_edit);
        this.f = preImeKeyListeningEditText;
        preImeKeyListeningEditText.setFilters(new InputFilter[]{new com.naver.glink.android.sdk.a.b(1000)});
        Button button = (Button) viewInflate.findViewById(R.id.comment_save);
        this.g = button;
        button.setOnClickListener(new View.OnClickListener() { // from class: com.naver.glink.android.sdk.ui.article.c.1
            @Override // android.view.View.OnClickListener
            public void onClick(View view) {
                c.this.d();
            }
        });
        PreImeKeyListeningEditText preImeKeyListeningEditText2 = (PreImeKeyListeningEditText) viewInflate.findViewById(R.id.comment_edit);
        this.f = preImeKeyListeningEditText2;
        preImeKeyListeningEditText2.addTextChangedListener(new e() { // from class: com.naver.glink.android.sdk.ui.article.c.2
            @Override // com.naver.glink.android.sdk.a.e, android.text.TextWatcher
            public void onTextChanged(CharSequence charSequence, int i, int i2, int i3) {
                c.this.g.setEnabled(!l.a(charSequence.toString()));
            }
        });
        this.f.setOnKeyPreImeListener(new View.OnKeyListener() { // from class: com.naver.glink.android.sdk.ui.article.c.3
            @Override // android.view.View.OnKeyListener
            public boolean onKey(View view, int i, KeyEvent keyEvent) {
                if (i != 4 || keyEvent.getAction() != 1) {
                    return false;
                }
                c.this.b();
                return true;
            }
        });
        this.f.setOnFocusChangeListener(new View.OnFocusChangeListener() { // from class: com.naver.glink.android.sdk.ui.article.c.4
            @Override // android.view.View.OnFocusChangeListener
            public void onFocusChange(View view, boolean z) {
                if (z) {
                    return;
                }
                c cVar = c.this;
                cVar.b(cVar.f);
            }
        });
        setStyle(1, getTheme());
        return viewInflate;
    }

    @Override // android.app.DialogFragment
    public Dialog onCreateDialog(Bundle bundle) {
        Dialog dialogOnCreateDialog = super.onCreateDialog(bundle);
        dialogOnCreateDialog.getWindow().requestFeature(1);
        return dialogOnCreateDialog;
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStart() {
        super.onStart();
        if (getDialog() == null) {
            return;
        }
        com.naver.glink.android.sdk.c.c(getActivity(), 18);
        WindowManager.LayoutParams attributes = getDialog().getWindow().getAttributes();
        attributes.width = -1;
        attributes.height = -2;
        attributes.horizontalMargin = 0.0f;
        attributes.dimAmount = 0.0f;
        getDialog().getWindow().setAttributes(attributes);
        getDialog().getWindow().clearFlags(2);
        getDialog().getWindow().setGravity(83);
        getDialog().getWindow().setFlags(32, 32);
        getDialog().setCanceledOnTouchOutside(true);
        getDialog().getWindow().setBackgroundDrawable(new ColorDrawable(0));
        c();
        a(this.f);
    }

    @Override // android.app.DialogFragment, android.app.Fragment
    public void onStop() {
        com.naver.glink.android.sdk.c.c(getActivity(), 34);
        super.onStop();
    }

    public void a(Activity activity, Comment comment, int i) {
        if (activity == null || comment == null) {
            return;
        }
        this.d = comment;
        this.e = i;
        FragmentManager fragmentManager = activity.getFragmentManager();
        String name = getClass().getName();
        if (fragmentManager.findFragmentByTag(name) == null) {
            fragmentManager.beginTransaction().add(this, name).addToBackStack(f257a).commitAllowingStateLoss();
        } else {
            c();
        }
    }

    private void c() {
        this.f.setText(this.d.content);
        PreImeKeyListeningEditText preImeKeyListeningEditText = this.f;
        preImeKeyListeningEditText.setSelection(preImeKeyListeningEditText.getText().length());
    }

    public void b() {
        if (getFragmentManager() == null) {
            return;
        }
        getFragmentManager().popBackStack(f257a, 1);
        this.d = null;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void d() {
        this.d.content = this.f.getText().toString();
        boolean z = true;
        if (com.naver.glink.android.sdk.c.f()) {
            Requests.saveCommentRequest(this.d).execute(getActivity(), new RequestListener<Responses.CommentSaveResponse>(z) { // from class: com.naver.glink.android.sdk.ui.article.c.5
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(Responses.CommentSaveResponse commentSaveResponse) {
                    com.naver.glink.android.sdk.a.a.a().post(new b(c.this.d, commentSaveResponse));
                    if (c.this.d.isNewComment()) {
                        com.naver.glink.android.sdk.b.a(c.this.d.articleId);
                    }
                    c.this.b();
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(Responses.CommentSaveResponse commentSaveResponse, VolleyError volleyError) {
                    if (commentSaveResponse == null || !commentSaveResponse.hasErrorMessage()) {
                        return;
                    }
                    com.naver.glink.android.sdk.ui.a.a(c.this.getFragmentManager(), commentSaveResponse.getError().errorMessage);
                }
            });
        } else {
            CommentRequests.saveRequest(this.d, this.e).execute(getActivity(), new RequestListener<CommentRequests.CommentPostResponse>(z) { // from class: com.naver.glink.android.sdk.ui.article.c.6
                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onSuccess(CommentRequests.CommentPostResponse commentPostResponse) {
                    if (commentPostResponse.success) {
                        com.naver.glink.android.sdk.a.a.a().post(new b(c.this.d, commentPostResponse));
                        if (c.this.d.isNewComment()) {
                            com.naver.glink.android.sdk.b.a(c.this.d.articleId);
                        }
                    } else {
                        com.naver.glink.android.sdk.ui.a.a(c.this.getFragmentManager(), commentPostResponse.getMessage());
                    }
                    c.this.b();
                }

                @Override // com.naver.glink.android.sdk.api.listener.RequestListener
                /* JADX INFO: renamed from: a, reason: merged with bridge method [inline-methods] */
                public void onFailure(CommentRequests.CommentPostResponse commentPostResponse, VolleyError volleyError) {
                    if (commentPostResponse == null || TextUtils.isEmpty(commentPostResponse.getMessage())) {
                        return;
                    }
                    com.naver.glink.android.sdk.ui.a.a(c.this.getFragmentManager(), commentPostResponse.getMessage());
                }
            });
        }
    }

    private void a(final View view) {
        view.requestFocus();
        view.postDelayed(new Runnable() { // from class: com.naver.glink.android.sdk.ui.article.c.7
            @Override // java.lang.Runnable
            public void run() {
                try {
                    ((InputMethodManager) c.this.getActivity().getSystemService("input_method")).showSoftInput(view, 2);
                } catch (Exception e) {
                    Log.d(c.b, "exception: " + e);
                }
            }
        }, 300L);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void b(View view) {
        ((InputMethodManager) getActivity().getSystemService("input_method")).hideSoftInputFromWindow(view.getWindowToken(), 0);
        view.clearFocus();
    }

    /* JADX INFO: compiled from: CommentFragment.java */
    public static class b {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final Comment f266a;
        public final Responses.CommentSaveResponse b;
        public final CommentRequests.CommentPostResponse c;

        b(Comment comment, Responses.CommentSaveResponse commentSaveResponse) {
            this.f266a = comment;
            this.b = commentSaveResponse;
            this.c = null;
        }

        b(Comment comment, CommentRequests.CommentPostResponse commentPostResponse) {
            this.f266a = comment;
            this.b = null;
            this.c = commentPostResponse;
        }
    }

    /* JADX INFO: compiled from: CommentFragment.java */
    public static class a {

        /* JADX INFO: renamed from: a, reason: collision with root package name */
        public final int f265a;
        public final CommentRequests.CommentPostResponse b;

        a(int i, CommentRequests.CommentPostResponse commentPostResponse) {
            this.f265a = i;
            this.b = commentPostResponse;
        }
    }
}
