package com.elex.chatservice.model;

import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes3.dex */
public class LanguageManager {
    private static LanguagePack chatText;

    public static String getLangImage(String str) {
        return getLangKey(str).replace("-", EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR).toLowerCase();
    }

    /* JADX WARN: Removed duplicated region for block: B:63:0x00ee A[PHI: r1
      0x00ee: PHI (r1v1 java.lang.String) = 
      (r1v0 java.lang.String)
      (r1v0 java.lang.String)
      (r1v0 java.lang.String)
      (r1v0 java.lang.String)
      (r1v0 java.lang.String)
      (r1v2 java.lang.String)
      (r1v2 java.lang.String)
      (r1v2 java.lang.String)
      (r1v2 java.lang.String)
      (r1v2 java.lang.String)
     binds: [B:9:0x0021, B:11:0x002a, B:13:0x0030, B:15:0x0039, B:17:0x0042, B:20:0x0050, B:22:0x0059, B:24:0x005f, B:26:0x0068, B:28:0x0071] A[DONT_GENERATE, DONT_INLINE]] */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private static java.lang.String getLangKey(java.lang.String r2) {
        /*
            Method dump skipped, instruction units count: 254
            To view this dump add '--comments-level debug' option
        */
        throw new UnsupportedOperationException("Method not decompiled: com.elex.chatservice.model.LanguageManager.getLangKey(java.lang.String):java.lang.String");
    }

    public static String getOriginalLangByKey(String str) {
        LanguagePack languagePack;
        String langKey = getLangKey(str);
        LanguagePack languagePack2 = chatText;
        String textByKey = languagePack2 != null ? languagePack2.getTextByKey(langKey) : langKey;
        if ((StringUtils.isEmpty(textByKey) || textByKey.equals(langKey)) && ChatServiceController.getInstance().host != null) {
            textByKey = ChatServiceController.getInstance().getHost().getLang(langKey);
            if (StringUtils.isNotEmpty(textByKey) && (languagePack = chatText) != null) {
                languagePack.putLangInMap(langKey, textByKey);
            }
        }
        if (!StringUtils.isEmpty(textByKey)) {
            return textByKey;
        }
        return "lang." + str;
    }

    public static String getNPCName() {
        return getLangByKey(LanguageKeys.NPC_NAME);
    }

    public static String getLangByKey(String str) {
        LanguagePack languagePack;
        LanguagePack languagePack2 = chatText;
        String textByKey = languagePack2 != null ? languagePack2.getTextByKey(str) : str;
        if ((StringUtils.isEmpty(textByKey) || textByKey.equals(str)) && ChatServiceController.getInstance().getHost() != null) {
            textByKey = (String) JniController.getInstance().excuteJNIMethod("getLang", new Object[]{str});
            if (StringUtils.isNotEmpty(textByKey) && (languagePack = chatText) != null) {
                languagePack.putLangInMap(str, textByKey);
            }
        }
        if (!StringUtils.isEmpty(textByKey)) {
            return textByKey;
        }
        return "lang." + str;
    }

    public static String getLangByKey(String str, String str2) {
        String langByKey = getLangByKey(str);
        String textByKey = (chatText == null || !StringUtils.isNotEmpty(langByKey)) ? str : chatText.getTextByKey(langByKey, str2);
        if ((StringUtils.isEmpty(textByKey) || textByKey.equals(str)) && ChatServiceController.getInstance().host != null) {
            textByKey = ChatServiceController.getInstance().host.getLang1ByKey(str, str2);
        }
        if (!StringUtils.isEmpty(textByKey)) {
            return textByKey;
        }
        return "lang." + str;
    }

    public static String getLangByKey(String str, String str2, String str3) {
        String langByKey = getLangByKey(str);
        String textByKey = (chatText == null || !StringUtils.isNotEmpty(langByKey)) ? str : chatText.getTextByKey(langByKey, str2, str3);
        if ((StringUtils.isEmpty(textByKey) || textByKey.equals(str)) && ChatServiceController.getInstance().host != null) {
            textByKey = ChatServiceController.getInstance().host.getLang2ByKey(str, str2, str3);
        }
        if (!StringUtils.isEmpty(textByKey)) {
            return textByKey;
        }
        return "lang." + str;
    }

    public static String getLangByKey(String str, String str2, String str3, String str4) {
        String langByKey = getLangByKey(str);
        String textByKey = (chatText == null || !StringUtils.isNotEmpty(langByKey)) ? str : chatText.getTextByKey(langByKey, str2, str3, str4);
        if ((StringUtils.isEmpty(textByKey) || textByKey.equals(str)) && ChatServiceController.getInstance().host != null) {
            textByKey = ChatServiceController.getInstance().host.getLang3ByKey(str, str2, str3, str4);
        }
        if (!StringUtils.isEmpty(textByKey)) {
            return textByKey;
        }
        return "lang." + str;
    }

    public static String getLangByKey(String str, String str2, String str3, String str4, String str5) {
        String langByKey = getLangByKey(str);
        String textByKey = (chatText == null || !StringUtils.isNotEmpty(langByKey)) ? str : chatText.getTextByKey(langByKey, str2, str3, str4, str5);
        if ((StringUtils.isEmpty(textByKey) || textByKey.equals(str)) && ChatServiceController.getInstance().host != null) {
            textByKey = ChatServiceController.getInstance().host.getLang4ByKey(str, str2, str3, str4, str5);
        }
        if (!StringUtils.isEmpty(textByKey)) {
            return textByKey;
        }
        return "lang." + str;
    }

    public static String getLangByKey(String str, String str2, String str3, String str4, String str5, String str6) {
        String langByKey = getLangByKey(str);
        String textByKey = (chatText == null || !StringUtils.isNotEmpty(langByKey)) ? str : chatText.getTextByKey(langByKey, str2, str3, str4, str5, str6);
        if ((StringUtils.isEmpty(textByKey) || textByKey.equals(str)) && ChatServiceController.getInstance().host != null) {
            textByKey = ChatServiceController.getInstance().host.getLang5ByKey(str, str2, str3, str4, str5, str6);
        }
        if (!StringUtils.isEmpty(textByKey)) {
            return textByKey;
        }
        return "lang." + str;
    }

    public static void initChatLanguage(LanguageItem[] languageItemArr) {
        chatText = new LanguagePack(languageItemArr);
    }

    public static void initChatLanguage(ArrayList<LanguageItem> arrayList) {
        chatText = new LanguagePack(arrayList);
    }

    private static class LanguagePack {
        private Map<String, String> textMap = new HashMap();

        public LanguagePack(LanguageItem[] languageItemArr) {
            for (int i = 0; i < languageItemArr.length; i++) {
                this.textMap.put(languageItemArr[i].key, languageItemArr[i].langValue);
            }
        }

        public LanguagePack(ArrayList<LanguageItem> arrayList) {
            for (int i = 0; i < arrayList.size(); i++) {
                this.textMap.put(arrayList.get(i).key, arrayList.get(i).langValue);
            }
        }

        public void putLangInMap(String str, String str2) {
            if (this.textMap != null && StringUtils.isNotEmpty(str) && StringUtils.isNotEmpty(str2)) {
                this.textMap.put(str, str2);
            }
        }

        public String getTextByKey(String str) {
            Map<String, String> map;
            return (StringUtils.isEmpty(str) || (map = this.textMap) == null || map.size() == 0 || !this.textMap.containsKey(str) || this.textMap.get(str) == null || this.textMap.get(str).equals("")) ? "" : this.textMap.get(str);
        }

        public String getTextByKey(String str, String str2) {
            if (str2 == null) {
                str2 = "";
            }
            return str.contains("{0}") ? str.replace("{0}", str2) : str;
        }

        public String getTextByKey(String str, String str2, String str3) {
            if (str2 == null) {
                str2 = "";
            }
            if (str3 == null) {
                str3 = "";
            }
            if (str.contains("{0}")) {
                str = str.replace("{0}", str2);
            }
            return str.contains("{1}") ? str.replace("{1}", str3) : str;
        }

        public String getTextByKey(String str, String str2, String str3, String str4) {
            if (str2 == null) {
                str2 = "";
            }
            if (str3 == null) {
                str3 = "";
            }
            if (str4 == null) {
                str4 = "";
            }
            if (str.contains("{0}")) {
                str = str.replace("{0}", str2);
            }
            if (str.contains("{1}")) {
                str = str.replace("{1}", str3);
            }
            return str.contains("{2}") ? str.replace("{2}", str4) : str;
        }

        public String getTextByKey(String str, String str2, String str3, String str4, String str5) {
            if (str2 == null) {
                str2 = "";
            }
            if (str3 == null) {
                str3 = "";
            }
            if (str4 == null) {
                str4 = "";
            }
            if (str5 == null) {
                str5 = "";
            }
            if (str.contains("{0}")) {
                str = str.replace("{0}", str2);
            }
            if (str.contains("{1}")) {
                str = str.replace("{1}", str3);
            }
            if (str.contains("{2}")) {
                str = str.replace("{2}", str4);
            }
            return str.contains("{3}") ? str.replace("{3}", str5) : str;
        }

        public String getTextByKey(String str, String str2, String str3, String str4, String str5, String str6) {
            if (str2 == null) {
                str2 = "";
            }
            if (str3 == null) {
                str3 = "";
            }
            if (str4 == null) {
                str4 = "";
            }
            if (str5 == null) {
                str5 = "";
            }
            if (str6 == null) {
                str6 = "";
            }
            if (str.contains("{0}")) {
                str = str.replace("{0}", str2);
            }
            if (str.contains("{1}")) {
                str = str.replace("{1}", str3);
            }
            if (str.contains("{2}")) {
                str = str.replace("{2}", str4);
            }
            if (str.contains("{3}")) {
                str = str.replace("{3}", str5);
            }
            return str.contains("{4}") ? str.replace("{4}", str6) : str;
        }
    }
}
