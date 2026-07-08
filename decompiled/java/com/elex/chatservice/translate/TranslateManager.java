package com.elex.chatservice.translate;

import android.os.Handler;
import android.os.Looper;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.net.URLManager;
import com.elex.chatservice.translate.MultiTranslate;
import com.elex.chatservice.translate.Translate;
import io.reactivex.subjects.PublishSubject;
import io.reactivex.subjects.Subject;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;

/* JADX INFO: loaded from: classes3.dex */
public class TranslateManager {
    private static final String TAG = "TranslateManager";
    private static final String TRANSLATE_MULTI_URL = "https://cok-chat-cdn-service.elex-tech.net/translate/google_cok";
    private static final String URL = "https://translate.elexapp.com/api/v2";
    private static volatile TranslateManager sInstance;
    private Object mPendingLock = new Object();
    private String mDisableLang = "";
    private Handler mHandler = new Handler(Looper.getMainLooper());
    private Translate mTranslate = Translate.Factory.create(URLManager.getInstance().getFuncURL(URLManager.NATIVE_TRANSLATE_URL_PATH, URL));
    private MultiTranslate mMultiTranslate = MultiTranslate.Factory.create(URLManager.getInstance().getFuncURL(URLManager.MULTI_TRANSLATE_URL_PATH, TRANSLATE_MULTI_URL));
    private ConcurrentHashMap<TranslateEntry, TranslateResult> mCache = new ConcurrentHashMap<>();
    private HashMap<TranslateEntry, List<Translate.Listener>> mPending = new HashMap<>();
    private Subject<String> mTranslateSubject = PublishSubject.create();

    public static TranslateManager getInstance() {
        if (sInstance == null) {
            synchronized (TranslateManager.class) {
                if (sInstance == null) {
                    sInstance = new TranslateManager();
                }
            }
        }
        return sInstance;
    }

    private TranslateManager() {
    }

    public String getDisableLang() {
        return this.mDisableLang;
    }

    public void setDisableLang(String str) {
        this.mDisableLang = str;
    }

    public Subject getTranslateSubject() {
        return this.mTranslateSubject;
    }

    public TranslateResult getTranslate(String str, String str2) {
        return getTranslate(str, "", str2);
    }

    public TranslateResult getTranslate(String str, String str2, String str3) {
        return this.mCache.get(new TranslateEntry(str, str2, str3));
    }

    public void translate(MultiTranslateEntry multiTranslateEntry, MultiTranslate.Listener listener) {
        this.mMultiTranslate.translate(multiTranslateEntry, new MultiListenerWrapper(listener));
    }

    public void translate(String str, String str2, Translate.Listener listener) {
        translate(str, "", str2, listener);
    }

    public void translate(String str, String str2, String str3, final Translate.Listener listener) {
        SDKLog.d(TAG, "translate cache size:" + this.mCache.size());
        final TranslateEntry translateEntry = new TranslateEntry(str, str2, str3);
        if (this.mCache.contains(translateEntry)) {
            final TranslateResult translateResult = this.mCache.get(translateEntry);
            this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.translate.TranslateManager.1
                @Override // java.lang.Runnable
                public void run() {
                    Translate.Listener listener2 = listener;
                    if (listener2 != null) {
                        listener2.onTranslateComplete(translateEntry, translateResult);
                    }
                }
            });
        } else {
            translate(translateEntry, listener);
        }
    }

    public void translate(TranslateEntry translateEntry, Translate.Listener listener) {
        List<Translate.Listener> arrayList;
        boolean z;
        SDKLog.d(TAG, "translate pending size:" + this.mPending.size());
        synchronized (this.mPendingLock) {
            if (this.mPending.containsKey(translateEntry)) {
                arrayList = this.mPending.get(translateEntry);
                z = true;
            } else {
                arrayList = new ArrayList<>();
                z = false;
            }
            arrayList.add(listener);
            this.mPending.put(translateEntry, arrayList);
        }
        if (z) {
            return;
        }
        this.mTranslate.translate(translateEntry, new ListenerWrapper());
    }

    private class MultiListenerWrapper implements MultiTranslate.Listener {
        private final MultiTranslate.Listener listener;

        MultiListenerWrapper(MultiTranslate.Listener listener) {
            this.listener = listener;
        }

        @Override // com.elex.chatservice.translate.MultiTranslate.Listener
        public void onTranslateComplete(final MultiTranslateEntry multiTranslateEntry, final MultiTranslateResult multiTranslateResult) {
            TranslateManager.this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.translate.TranslateManager.MultiListenerWrapper.1
                @Override // java.lang.Runnable
                public void run() {
                    if (MultiListenerWrapper.this.listener != null) {
                        MultiListenerWrapper.this.listener.onTranslateComplete(multiTranslateEntry, multiTranslateResult);
                    }
                }
            });
            TranslateManager.this.mTranslateSubject.onNext("multiTranslate");
        }

        @Override // com.elex.chatservice.translate.MultiTranslate.Listener
        public void onTranslateError(final MultiTranslateEntry multiTranslateEntry) {
            TranslateManager.this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.translate.TranslateManager.MultiListenerWrapper.2
                @Override // java.lang.Runnable
                public void run() {
                    if (MultiListenerWrapper.this.listener != null) {
                        MultiListenerWrapper.this.listener.onTranslateError(multiTranslateEntry);
                    }
                }
            });
        }
    }

    private class ListenerWrapper implements Translate.Listener {
        ListenerWrapper() {
        }

        @Override // com.elex.chatservice.translate.Translate.Listener
        public void onTranslateComplete(final TranslateEntry translateEntry, final TranslateResult translateResult) {
            final List list;
            TranslateManager.this.mCache.put(translateEntry, translateResult);
            synchronized (TranslateManager.this.mPendingLock) {
                list = (List) TranslateManager.this.mPending.remove(translateEntry);
            }
            if (list == null) {
                return;
            }
            TranslateManager.this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.translate.TranslateManager.ListenerWrapper.1
                @Override // java.lang.Runnable
                public void run() {
                    Iterator it = list.iterator();
                    while (it.hasNext()) {
                        ((Translate.Listener) it.next()).onTranslateComplete(translateEntry, translateResult);
                    }
                }
            });
        }

        @Override // com.elex.chatservice.translate.Translate.Listener
        public void onTranslateError(final TranslateEntry translateEntry) {
            final List list;
            synchronized (TranslateManager.this.mPendingLock) {
                list = (List) TranslateManager.this.mPending.remove(translateEntry);
            }
            if (list == null) {
                return;
            }
            TranslateManager.this.mHandler.post(new Runnable() { // from class: com.elex.chatservice.translate.TranslateManager.ListenerWrapper.2
                @Override // java.lang.Runnable
                public void run() {
                    Iterator it = list.iterator();
                    while (it.hasNext()) {
                        ((Translate.Listener) it.next()).onTranslateError(translateEntry);
                    }
                }
            });
        }
    }
}
