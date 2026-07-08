package org.hcg.IF;

import android.app.Application;
import android.content.SharedPreferences;
import android.content.res.Configuration;
import android.util.Log;
import java.util.Locale;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes7.dex */
public class LanguageAdaptation {
    private static String CACHE_KEY = "locale";
    private static String SHARED_KEY = "COK_LANG";
    private static String TAG = "COK LanguageAdaptation";

    public static void onApplicationCreate(Application application) {
        String string = application.getSharedPreferences(SHARED_KEY, 0).getString(CACHE_KEY, "");
        if (StringUtils.isBlank(string)) {
            Locale.getDefault().getLanguage();
        } else {
            "ar".equals(string);
        }
    }

    public static void updateLanguage(Application application, String str) {
        SharedPreferences.Editor editorEdit = application.getSharedPreferences(SHARED_KEY, 0).edit();
        editorEdit.putString(CACHE_KEY, str);
        editorEdit.apply();
    }

    public static void updateConfig(Application application, String str) {
        Log.d(TAG, str);
        Locale locale = new Locale(str);
        Locale.Builder builder = new Locale.Builder();
        builder.setLocale(locale).setExtension('u', "nu-latn");
        Locale localeBuild = builder.build();
        Configuration configuration = new Configuration();
        if (localeBuild == null) {
            localeBuild = locale;
        }
        configuration.locale = localeBuild;
        configuration.setLayoutDirection(new Locale(locale.getLanguage()));
        application.getResources().updateConfiguration(configuration, application.getResources().getDisplayMetrics());
    }
}
