package com.elex.timeline.manager;

import android.content.Context;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.timeline.utils.DESUtil;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.database.DatabaseReference;
import com.google.firebase.database.FirebaseDatabase;
import java.nio.charset.StandardCharsets;

/* JADX INFO: loaded from: classes3.dex */
public class FirebaseDatabaseMgr {
    private static final String API_KEY_ENC = "ÕV*Â\u0010\u009b8\u00060®zmÀ§8+Ä#ôÁO\u008bÿ¶'9:{\u0002«»\u008d\u0003\u0006c{-3\tÅ";
    private static final String APP_ID = "1:1078834146011:android:10e947016fa7fe92";
    private static final String COMMON_DATABASE = "common_database";
    private static final String CONFIG_DATABASE = "config_database";
    private static final String CORE = "coreData";
    protected static final String DATABASE_ID = "100001";
    protected static final String DATABASE_ID_TEST = "111111";
    private static final String FREE = "freeData";
    private static final String GCM_SENDER_ID = "1078834146011";
    private static final String OPEN_DATABASE = "open_database";
    private static final String PROJECT_ID = "forum-proj";
    private static final String STORAGE_BUCKET = "forum-proj.appspot.com";
    private static final String TAG = "FirebaseDatabaseMgr";
    private static volatile FirebaseDatabaseMgr sInstance;
    private Context mApplicationContext;
    private DatabaseReference mCommonFireBase = null;
    private DatabaseReference mConfigFireBase = null;
    private DatabaseReference mOpenFireBase = null;

    public static FirebaseDatabaseMgr getInstance(Context context) {
        if (sInstance == null) {
            synchronized (FirebaseDatabaseMgr.class) {
                if (sInstance == null) {
                    sInstance = new FirebaseDatabaseMgr(context);
                }
            }
        }
        return sInstance;
    }

    private FirebaseDatabaseMgr(Context context) {
        initFirbaseDatabase(context);
    }

    public DatabaseReference getCommon() {
        return this.mCommonFireBase;
    }

    public DatabaseReference getCommonCore() {
        return this.mCommonFireBase.child("coreData");
    }

    public DatabaseReference getCommonFree() {
        return this.mCommonFireBase.child("freeData");
    }

    public DatabaseReference getConfig() {
        return this.mConfigFireBase;
    }

    public DatabaseReference getOpen() {
        return this.mOpenFireBase;
    }

    private void initFirbaseDatabase(Context context) {
        String str;
        try {
            str = new String(DESUtil.decode(API_KEY_ENC.getBytes(StandardCharsets.ISO_8859_1)), StandardCharsets.ISO_8859_1);
        } catch (Exception e) {
            SDKLog.e(TAG, e.getMessage());
            str = "";
        }
        this.mApplicationContext = context.getApplicationContext();
        FirebaseApp firebaseAppInitializeApp = FirebaseApp.initializeApp(this.mApplicationContext, new FirebaseOptions.Builder().setApplicationId(APP_ID).setGcmSenderId(GCM_SENDER_ID).setApiKey(str).setDatabaseUrl(getFirebaseUrl(this.mApplicationContext)).setStorageBucket(STORAGE_BUCKET).setProjectId(PROJECT_ID).build(), COMMON_DATABASE);
        FirebaseDatabase.getInstance(firebaseAppInitializeApp).setPersistenceEnabled(true);
        FirebaseDatabase.getInstance(firebaseAppInitializeApp).setPersistenceCacheSizeBytes(31457280L);
        this.mCommonFireBase = FirebaseDatabase.getInstance(firebaseAppInitializeApp).getReference();
        FirebaseApp firebaseAppInitializeApp2 = FirebaseApp.initializeApp(this.mApplicationContext, new FirebaseOptions.Builder().setApplicationId(APP_ID).setGcmSenderId(GCM_SENDER_ID).setApiKey(str).setDatabaseUrl(getConfigFirebaseUrl(this.mApplicationContext)).setStorageBucket(STORAGE_BUCKET).setProjectId(PROJECT_ID).build(), CONFIG_DATABASE);
        FirebaseDatabase.getInstance(firebaseAppInitializeApp2).setPersistenceEnabled(true);
        FirebaseDatabase.getInstance(firebaseAppInitializeApp2).setPersistenceCacheSizeBytes(31457280L);
        this.mConfigFireBase = FirebaseDatabase.getInstance(firebaseAppInitializeApp2).getReference();
        FirebaseApp firebaseAppInitializeApp3 = FirebaseApp.initializeApp(this.mApplicationContext, new FirebaseOptions.Builder().setApplicationId(APP_ID).setGcmSenderId(GCM_SENDER_ID).setApiKey(str).setDatabaseUrl(getOpenFirebaseUrl(this.mApplicationContext)).setStorageBucket(STORAGE_BUCKET).setProjectId(PROJECT_ID).build(), OPEN_DATABASE);
        FirebaseDatabase.getInstance(firebaseAppInitializeApp3).setPersistenceEnabled(true);
        FirebaseDatabase.getInstance(firebaseAppInitializeApp3).setPersistenceCacheSizeBytes(31457280L);
        this.mOpenFireBase = FirebaseDatabase.getInstance(firebaseAppInitializeApp3).getReference();
        DatabaseReference.goOnline();
    }

    private static String getFirebaseUrl(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://forumdb111111.firebaseio.com/";
        }
        return "https://forumdb100001.firebaseio.com/";
    }

    private static String getConfigFirebaseUrl(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://forumdbconfig111111.firebaseio.com/";
        }
        return "https://forumdbconfig100001.firebaseio.com/";
    }

    private static String getOpenFirebaseUrl(Context context) {
        if (context.getPackageName().contains("inner")) {
            return "https://forumdbopen111111.firebaseio.com/";
        }
        return "https://forumdbopen100001.firebaseio.com/";
    }
}
