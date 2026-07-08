package net.aihelp.data.localize.util;

import android.text.TextUtils;
import java.io.File;
import net.aihelp.common.API;
import net.aihelp.common.Const;
import net.aihelp.config.AIHelpContext;
import net.aihelp.utils.TLog;

/* JADX INFO: loaded from: classes6.dex */
public class LocalizeUtil {
    public static boolean isAIMLLocalized() {
        return isAlreadyLocalized(1003);
    }

    public static boolean isFallbackUrl(int i, String str) {
        return (i == 1001 || i == 1002) && str.endsWith(String.format("%s-from-api.json", Const.CORRECT_LANGUAGE));
    }

    public static String getFileLocation(int i, String str) {
        String str2;
        File filesDir = AIHelpContext.getInstance().getContext().getFilesDir();
        if (filesDir == null) {
            str2 = "";
        } else {
            str2 = filesDir.getAbsolutePath() + "/AIHelp" + getFolderName(i) + Const.CORRECT_LANGUAGE;
            File file = new File(str2);
            if (!file.exists() && file.mkdirs()) {
                return file.getAbsolutePath() + File.separator + str;
            }
        }
        return str2 + File.separator + str;
    }

    public static String getFileLocation(int i) {
        return getFileLocation(i, getFileName(i));
    }

    public static String getUrl(int i) {
        switch (i) {
            case 1005:
                return API.LOCALE_FILE_URL;
            case 1006:
                return API.CONFIG_STYLE_SHEET_URL;
            case 1007:
                return API.CONFIG_BUSINESS_LOGIC_URL;
            case 1008:
                return API.CONFIG_OPINION_URL;
            case 1009:
                return API.CONFIG_FAQ_HOT_TOPIC_URL;
            case 1010:
                return API.CONFIG_PROCESS_URL;
            case 1011:
                return API.CONFIG_TEXT_URL;
            default:
                return API.CDN_URL + getFolderName(i) + Const.APP_ID + File.separator + getFileName(i);
        }
    }

    public static boolean isAlreadyLocalized(int i) {
        File[] fileArrListFiles;
        try {
            File file = new File(getFileLocation(i));
            if (file.exists()) {
                return true;
            }
            File parentFile = file.getParentFile();
            if (parentFile != null && (fileArrListFiles = parentFile.listFiles()) != null && fileArrListFiles.length > 0) {
                for (File file2 : fileArrListFiles) {
                    if (file2.delete()) {
                        return false;
                    }
                }
            }
        } catch (Exception unused) {
            TLog.e("LocalizeHelper check localize status failed.");
        }
        return false;
    }

    public static String getFolderName(int i) {
        switch (i) {
            case 1001:
                return "/FAQ/";
            case 1002:
                return "/OPerMode/";
            case 1003:
                return "/AIML/";
            case 1004:
            default:
                return "";
            case 1005:
                return "/locale/";
            case 1006:
                return "/stylesheet/";
            case 1007:
                return "/toggle/";
            case 1008:
                return "/opinion/";
            case 1009:
                return "/hotTopic/";
            case 1010:
                return "/process/";
            case 1011:
                return "/text/";
        }
    }

    public static String getFileName(int i) {
        switch (i) {
            case 1001:
                return getLocalizeFileName(Const.FAQ_FILE);
            case 1002:
                return getLocalizeFileName(Const.OP_FILE);
            case 1003:
                return Const.STORY_FILE;
            case 1004:
            default:
                return "";
            case 1005:
                return getLocalizeFileName(API.LOCALE_FILE_URL);
            case 1006:
                return getLocalizeFileName(API.CONFIG_STYLE_SHEET_URL);
            case 1007:
                return getLocalizeFileName(API.CONFIG_BUSINESS_LOGIC_URL);
            case 1008:
                return getLocalizeFileName(API.CONFIG_OPINION_URL);
            case 1009:
                return getLocalizeFileName(API.CONFIG_FAQ_HOT_TOPIC_URL);
            case 1010:
                return getLocalizeFileName(API.CONFIG_PROCESS_URL);
            case 1011:
                return getLocalizeFileName(API.CONFIG_TEXT_URL);
        }
    }

    private static String getLocalizeFileName(String str) {
        if (!TextUtils.isEmpty(str)) {
            String[] strArrSplit = str.split("/");
            if (strArrSplit.length > 0) {
                return strArrSplit[strArrSplit.length - 1];
            }
        }
        return String.format("%s-from-api.json", Const.CORRECT_LANGUAGE);
    }
}
