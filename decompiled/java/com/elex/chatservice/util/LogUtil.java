package com.elex.chatservice.util;

import android.os.Build;
import com.amazonaws.services.s3.model.InstructionFileId;
import com.elex.chatservice.chatui.log.SDKLog;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.model.MailManager;
import com.elex.chatservice.model.TimeManager;
import com.facebook.internal.security.CertificateUtil;
import java.io.UnsupportedEncodingException;
import java.lang.reflect.Array;
import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.util.AbstractMap;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Hashtable;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.apache.commons.lang3.StringUtils;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: loaded from: classes3.dex */
public class LogUtil {
    public static final String CHAT_CONNECT_CONNECT = "connect";
    public static final String CHAT_CONNECT_GET_NEW = "getNew";
    public static final String CHAT_CONNECT_GET_SESSION = "getSession";
    public static final String CHAT_CONNECT_SERVER_LIST = "serverList";
    public static final String CHAT_CONNECT_TOTAL = "total";
    private static final String LINE_INDENT = "\t\t";
    public static final String TAG_ALL = "chatservice";
    public static final String TAG_CORE = "chatservice.core";
    public static final String TAG_DEBUG = "chatservice.debug";
    public static final String TAG_MAIL = "chatservice.mail";
    public static final String TAG_MSG = "chatservice.msg";
    public static final String TAG_VIEW = "chatservice.view";
    public static final String TAG_WS_RECIEVE = "chatservice.websocket.recieve";
    public static final String TAG_WS_SEND = "chatservice.websocket.send";
    public static final String TAG_WS_STATUS = "chatservice.websocket.status";
    public static final String TAG_XM = "xiaomi";
    static final double[] netResponseSections = {0.0d, 0.1d, 0.2d, 0.3d, 0.4d, 0.5d, 0.6d, 0.7d, 0.8d, 0.9d, 1.0d, 2.0d, 3.0d, 4.0d, 5.0d, 6.0d, 7.0d, 8.0d, 9.0d, 10.0d, 11.0d, 12.0d, 13.0d, 14.0d, 15.0d, 20.0d, 25.0d, 30.0d, 40.0d, 50.0d, 60.0d};
    public static IAnalyticTracker tracker;

    public static void printStack() {
        try {
            throw null;
        } catch (Exception e) {
            printException(e);
        }
    }

    public static String printException(Exception exc) {
        return printException(exc, false);
    }

    public static String printException(Exception exc, boolean z) {
        String message;
        String string;
        String message2;
        String string2 = "";
        if (exc == null) {
            return "";
        }
        if (exc.getCause() == null) {
            message = "";
            string = message;
        } else {
            printVariablesWithFuctionName(5, TAG_ALL, "cause:" + exc.getCause().getMessage());
            message = exc.getCause().getMessage();
            StringBuilder sb = new StringBuilder("");
            sb.append(StringUtils.isNotEmpty("") ? "\n" : "");
            sb.append(message);
            string = sb.toString();
        }
        if (exc.getMessage() == null) {
            message2 = "";
        } else {
            printVariablesWithFuctionName(5, TAG_ALL, "message:" + exc.getMessage());
            message2 = exc.getMessage();
            StringBuilder sb2 = new StringBuilder();
            sb2.append(string);
            sb2.append(StringUtils.isNotEmpty(string) ? "\n" : "");
            sb2.append(message2);
            string = sb2.toString();
        }
        exc.printStackTrace();
        StackTraceElement[] stackTrace = exc.getStackTrace();
        if (stackTrace != null) {
            StringBuilder sb3 = new StringBuilder();
            sb3.append(string);
            sb3.append(StringUtils.isNotEmpty(string) ? "\n" : "");
            sb3.append("stack:");
            string = sb3.toString();
            printVariables(5, TAG_ALL, "stack:");
            String strReplace = "";
            for (StackTraceElement stackTraceElement : stackTrace) {
                String string3 = stackTraceElement.toString();
                printVariables(5, TAG_ALL, "    " + string3);
                string = string + "\n    " + string3;
                if (StringUtils.isEmpty(strReplace) && StringUtils.isNotEmpty(string3) && string3.contains("com.elex.chatservice.")) {
                    strReplace = string3.replace("com.elex.chatservice.", "");
                }
            }
            string2 = (!StringUtils.isEmpty(strReplace) || stackTrace.length <= 0) ? strReplace : stackTrace[0].toString();
        }
        if (tracker != null && (!StringUtils.isEmpty(string2) || !StringUtils.isEmpty(message) || !StringUtils.isEmpty(message2))) {
            tracker.trackException("JavaCatched", string2, message, message2);
            if (z) {
                trackNetworkIssue(string2 + " " + message2);
            }
        }
        return string;
    }

    public static void trackNetworkIssue(String str) {
        if (tracker == null || StringUtils.isEmpty(str)) {
            return;
        }
        String str2 = Build.MANUFACTURER;
        String str3 = Build.MODEL;
        if (NetworkUtil.isConnected(ChatServiceController.hostActivity)) {
            tracker.trackMessage("NetworkIssue", "issue", str, "networkClass", NetworkUtil.getNetworkClass(), "networkSubtype", NetworkUtil.getNetworkSubtype() + "", "SPN", NetworkUtil.getNetworkSPN(), "device", str2 + " " + str3);
        }
    }

    public static void trackMessage(String str) {
        if (tracker == null || StringUtils.isEmpty(str)) {
            return;
        }
        tracker.trackMessage("ChatWarning", "message", str);
    }

    public static void trackPageView(String str) {
        printVariablesWithFuctionName(4, TAG_DEBUG, "page", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackMessage("ChatPageView", "page", str);
        }
    }

    public static void trackAction(String str) {
        printVariablesWithFuctionName(4, TAG_DEBUG, "action", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackMessage("ChatAction", "action", str);
        }
    }

    public static void trackNearby(String str) {
        printVariablesWithFuctionName(4, TAG_DEBUG, "action", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackMessage(MailManager.CHANNELID_NEAR_BY, "action", str);
        }
    }

    public static void trackATplayers(String str) {
        printVariablesWithFuctionName(4, TAG_DEBUG, "action", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackMessage("ATplayers", "action", str);
        }
    }

    public static void trackDriftingBottle(String str) {
        printVariablesWithFuctionName(4, TAG_DEBUG, "action", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackMessage("DriftingBottle", "bottle", str);
        }
    }

    public static void trackNotification(String str) {
        printVariablesWithFuctionName(4, TAG_DEBUG, "messageType", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackMessage("EnterFromPush", "type", str);
            tracker.trackMessage("EnterFromPush", "castle_level", "" + ChatServiceController.currentMainCityLevel);
            tracker.trackMessage("EnterFromPush", RtspHeaders.Values.TIME, "" + TimeManager.getInstance().getCurrentHour());
        }
    }

    public static void trackReceiveNotification(String str) {
        printVariablesWithFuctionName(4, TAG_DEBUG, "messageType", str);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackMessage("push_receive", "type", str);
        }
    }

    public static void trackAllianceShareStayTime(int i) {
        String strTime2Section = TimeManager.time2Section(i, new double[]{0.0d, 0.5d, 1.0d, 2.0d, 3.0d, 4.0d, 5.0d, 6.0d, 7.0d, 8.0d, 9.0d, 10.0d, 15.0d, 20.0d, 25.0d, 30.0d, 40.0d, 50.0d, 60.0d}, 60);
        printVariablesWithFuctionName(4, TAG_WS_STATUS, RtspHeaders.Values.TIME, Integer.valueOf(i), "result", strTime2Section);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackValue("AllianceShare", "duration", strTime2Section);
        }
    }

    public static void trackWSPushTime(double d) {
        String strTime2Section = d == -1.0d ? RtspHeaders.Values.TIMEOUT : TimeManager.time2Section(d, netResponseSections, 1000);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackValue("WebsocketCommandTime", "pushtime", strTime2Section);
        }
    }

    public static void trackChatConnectTimeTime(double d, String str) {
        String strTime2Section = d == -1.0d ? RtspHeaders.Values.TIMEOUT : TimeManager.time2Section(d, netResponseSections, 1000);
        printVariablesWithFuctionName(4, TAG_WS_STATUS, "type", str, RtspHeaders.Values.TIME, Double.valueOf(d), "result", strTime2Section);
        IAnalyticTracker iAnalyticTracker = tracker;
        if (iAnalyticTracker != null) {
            iAnalyticTracker.trackValue("ChatConnectTime", str, strTime2Section);
        }
    }

    public static void printVariables(int i, String str, Object... objArr) {
        printVariablesWithFuctionName(i, str, false, false, objArr);
    }

    public static void printVariablesWithFuctionName(int i, String str, Object... objArr) {
        printVariablesWithFuctionName(i, str, true, true, objArr);
    }

    private static void printVariablesWithFuctionName(int i, String str, boolean z, boolean z2, Object... objArr) {
        String variablesOutput;
        if (z) {
            variablesOutput = getFunctionName(false) + ": \n" + getVariablesOutput(z2, objArr);
        } else {
            variablesOutput = getVariablesOutput(false, objArr);
        }
        switch (i) {
            case 2:
                SDKLog.v(str, variablesOutput);
                break;
            case 3:
                SDKLog.d(str, variablesOutput);
                break;
            case 4:
                SDKLog.i(str, variablesOutput);
                break;
            case 5:
                SDKLog.w(str, variablesOutput);
                break;
            case 6:
                SDKLog.e(str, variablesOutput);
                break;
            case 7:
                SDKLog.wtf(str, variablesOutput);
                break;
        }
    }

    private static String getVariablesOutput(boolean z, Object... objArr) {
        String string = "";
        for (int i = 0; i < objArr.length; i += 2) {
            if (i > 0) {
                string = string + "\n";
            }
            int i2 = i + 1;
            if (i2 < objArr.length) {
                StringBuilder sb = new StringBuilder();
                sb.append(string);
                sb.append(z ? "    " : "");
                sb.append(objArr[i]);
                sb.append(" = ");
                sb.append(objArr[i2]);
                string = sb.toString();
            } else {
                StringBuilder sb2 = new StringBuilder();
                sb2.append(string);
                sb2.append(z ? "    " : "");
                sb2.append(objArr[i]);
                string = sb2.toString();
            }
        }
        return string;
    }

    private static String getFunctionName(boolean z) {
        String str;
        StackTraceElement stackTraceElement = Thread.currentThread().getStackTrace()[5];
        StringBuilder sb = new StringBuilder();
        sb.append(trimClassName(stackTraceElement.getClassName()));
        sb.append(InstructionFileId.DOT);
        sb.append(stackTraceElement.getMethodName());
        sb.append("()");
        if (z) {
            str = " line:" + stackTraceElement.getLineNumber();
        } else {
            str = "";
        }
        sb.append(str);
        return sb.toString();
    }

    private static String trimClassName(String str) {
        if (StringUtils.isEmpty(str)) {
            return "";
        }
        return str.split("\\.")[r1.length - 1];
    }

    public static String typeToString(Object obj) {
        return typeToString("", obj, false);
    }

    private static String typeToString(String str, Object obj, boolean z) {
        if (obj == null) {
            return str + ": null\n";
        }
        if (isCollectionType(obj)) {
            return collectionTypeToString(str, obj, new ArrayList(), z);
        }
        if (isComplexType(obj)) {
            return "[" + getCompactObjectId(obj) + "] \n" + complexTypeToString(str, obj, new ArrayList(), z);
        }
        return str + ": " + obj.toString() + "\n\r";
    }

    public static String getCompactObjectId(Object obj) {
        int iLastIndexOf = obj.toString().lastIndexOf(InstructionFileId.DOT);
        if (iLastIndexOf < 0) {
            return obj.toString();
        }
        return obj.toString().substring(iLastIndexOf + 1);
    }

    public static String compareObjects(Object[] objArr) {
        int i;
        String[] strArr;
        String str;
        String str2;
        int length = objArr.length;
        if (length == 0) {
            return "";
        }
        char c = 0;
        char c2 = 1;
        if (length == 1) {
            return typeToString("", objArr[0], true);
        }
        if (!isSameType(objArr)) {
            return "compareObjects: objects are not the same type";
        }
        String str3 = String.format("%-5s%s", "", "Field Name");
        String[] strArr2 = new String[length];
        int i2 = 0;
        while (i2 < length) {
            strArr2[i2] = typeToString("", objArr[i2], true);
            StringBuilder sb = new StringBuilder("%-");
            int i3 = i2 + 1;
            sb.append(i3 * 40);
            sb.append("s%s");
            str3 = String.format(sb.toString(), str3, getCompactObjectId(objArr[i2]));
            i2 = i3;
        }
        int length2 = strArr2[0].split("\n").length;
        String str4 = "[compareObjects]\n" + str3 + "\n";
        int i4 = 1;
        while (i4 < length2) {
            Object[] objArr2 = new String[length];
            for (int i5 = 0; i5 < length; i5++) {
                objArr2[i5] = parseLine(getFieldStringAt(strArr2[i5], i4))[c2];
            }
            boolean z = true;
            for (int i6 = 1; i6 < length; i6++) {
                if (!objArr2[c].equals(objArr2[i6])) {
                    z = false;
                }
            }
            String str5 = "";
            int i7 = 0;
            while (i7 < length) {
                if (i7 == 0) {
                    String str6 = parseLine(getFieldStringAt(strArr2[i7], i4))[0];
                    i = length;
                    StringBuilder sb2 = new StringBuilder();
                    sb2.append(str6);
                    sb2.append(CertificateUtil.DELIMITER);
                    sb2.append(z ? "" : "(*)");
                    strArr = strArr2;
                    str5 = String.format("%-5s%s", "", sb2.toString());
                } else {
                    i = length;
                    strArr = strArr2;
                }
                try {
                    str = new String(objArr2[i7].getBytes("GBK"), "ISO-8859-1");
                    str2 = "%-" + ((i7 + 1) * 40) + "s%s";
                } catch (UnsupportedEncodingException e) {
                    e = e;
                }
                try {
                    Object[] objArr3 = new Object[2];
                    try {
                        objArr3[0] = str5;
                        try {
                            objArr3[1] = str;
                            str5 = String.format(str2, objArr3);
                        } catch (UnsupportedEncodingException e2) {
                            e = e2;
                            printException(e);
                        }
                    } catch (UnsupportedEncodingException e3) {
                        e = e3;
                    }
                } catch (UnsupportedEncodingException e4) {
                    e = e4;
                    printException(e);
                    i7++;
                    length = i;
                    strArr2 = strArr;
                }
                i7++;
                length = i;
                strArr2 = strArr;
            }
            int i8 = length;
            String[] strArr3 = strArr2;
            try {
                str5 = new String(str5.getBytes("ISO-8859-1"), "GBK");
            } catch (UnsupportedEncodingException e5) {
                printException(e5);
            }
            str4 = str4 + str5 + "\n";
            i4++;
            length = i8;
            strArr2 = strArr3;
            c = 0;
            c2 = 1;
        }
        return str4;
    }

    private static boolean isSameType(Object[] objArr) {
        String name = objArr[0].getClass().getName();
        for (int i = 1; i < objArr.length; i++) {
            if (!name.equals(objArr[i].getClass().getName())) {
                return false;
            }
        }
        return true;
    }

    private static String getFieldStringAt(String str, int i) {
        String[] strArrSplit = str.split("\n");
        if (i >= strArrSplit.length) {
            return "";
        }
        return strArrSplit[i];
    }

    private static String[] parseLine(String str) {
        String strReplaceAll = str.replaceAll(LINE_INDENT, "");
        if (strReplaceAll.split(": ").length == 1) {
            return new String[]{strReplaceAll.split(": ")[0], ""};
        }
        return strReplaceAll.split(": ");
    }

    private static String complexTypeToString(String str, Object obj, List list, boolean z) {
        StringBuffer stringBuffer = new StringBuffer("");
        try {
            for (Class<?> superclass = obj.getClass(); superclass != null; superclass = superclass.getSuperclass()) {
                processFields(superclass.getDeclaredFields(), str, obj, stringBuffer, list, z);
            }
        } catch (IllegalAccessException e) {
            stringBuffer.append(e.toString());
        }
        return stringBuffer.toString();
    }

    private static void processFields(Field[] fieldArr, String str, Object obj, StringBuffer stringBuffer, List list, boolean z) throws IllegalAccessException {
        for (int i = 0; i < fieldArr.length; i++) {
            if (!fieldArr[i].getName().equals("__discriminator") && !fieldArr[i].getName().equals("__uninitialized")) {
                fieldArr[i].setAccessible(true);
                if (!Modifier.isStatic(fieldArr[i].getModifiers())) {
                    if (!StringUtils.isEmpty(str)) {
                        stringBuffer.append(typeToString("\t" + str + InstructionFileId.DOT + fieldArr[i].getName(), fieldArr[i].get(obj), list, z));
                    } else if (z) {
                        stringBuffer.append(typeToString(LINE_INDENT + fieldArr[i].getName(), fieldArr[i].get(obj), list, z));
                    } else {
                        String strReplaceAll = typeToString(fieldArr[i].getName(), fieldArr[i].get(obj), list, z).replaceAll("\n", "");
                        stringBuffer.append(String.format("%-40s%s", String.format("%-5s%s", "", parseLine(strReplaceAll)[0] + CertificateUtil.DELIMITER), parseLine(strReplaceAll)[1] + "\n"));
                    }
                }
            }
        }
    }

    private static boolean isCollectionType(Object obj) {
        return obj.getClass().isArray() || (obj instanceof Collection) || (obj instanceof Hashtable) || (obj instanceof HashMap) || (obj instanceof HashSet) || (obj instanceof List) || (obj instanceof AbstractMap);
    }

    private static boolean isComplexType(Object obj) {
        Class<?> cls;
        return ((obj instanceof Boolean) || (obj instanceof Short) || (obj instanceof Byte) || (obj instanceof Integer) || (obj instanceof Long) || (obj instanceof Float) || (obj instanceof Character) || (obj instanceof Double) || (obj instanceof String) || (cls = obj.getClass()) == Boolean.TYPE || cls == Boolean.class || cls == Short.TYPE || cls == Short.class || cls == Byte.TYPE || cls == Byte.class || cls == Integer.TYPE || cls == Integer.class || cls == Long.TYPE || cls == Long.class || cls == Float.TYPE || cls == Float.class || cls == Character.TYPE || cls == Character.class || cls == Double.TYPE || cls == Double.class || cls == String.class) ? false : true;
    }

    private static String collectionTypeToString(String str, Object obj, List list, boolean z) {
        Iterator it;
        int size;
        if (obj == null) {
            return "";
        }
        StringBuffer stringBuffer = new StringBuffer("");
        int i = 0;
        if (obj.getClass().isArray()) {
            if (Array.getLength(obj) > 0) {
                while (i < Array.getLength(obj)) {
                    stringBuffer.append(typeToString(str + "[" + i + "]", Array.get(obj, i), list, z));
                    i++;
                }
            } else {
                stringBuffer.append(str + "[]: empty\n");
            }
        } else {
            boolean z2 = obj instanceof Collection;
            boolean z3 = obj instanceof Hashtable;
            boolean z4 = obj instanceof HashMap;
            boolean z5 = obj instanceof HashSet;
            if ((obj instanceof AbstractMap) || z4 || z3) {
                Map map = (Map) obj;
                Set setKeySet = map.keySet();
                if (setKeySet.size() > 0) {
                    for (Object obj2 : setKeySet) {
                        stringBuffer.append(typeToString(str + "[" + obj2 + "]", map.get(obj2), list, z));
                    }
                } else {
                    stringBuffer.append(str + "[]: empty\n");
                }
            } else if (z2 || z5) {
                if (obj != null) {
                    if (z2) {
                        Collection collection = (Collection) obj;
                        it = collection.iterator();
                        size = collection.size();
                    } else if (z3) {
                        Hashtable hashtable = (Hashtable) obj;
                        it = hashtable.values().iterator();
                        size = hashtable.size();
                    } else if (z5) {
                        HashSet hashSet = (HashSet) obj;
                        it = hashSet.iterator();
                        size = hashSet.size();
                    } else if (z4) {
                        HashMap map2 = (HashMap) obj;
                        it = map2.values().iterator();
                        size = map2.size();
                    } else {
                        it = null;
                        size = 0;
                    }
                    if (size > 0) {
                        while (it.hasNext()) {
                            stringBuffer.append(typeToString(str + "[" + i + "]", it.next(), list, z));
                            i++;
                        }
                    } else {
                        stringBuffer.append(str + "[]: empty\n");
                    }
                } else {
                    stringBuffer.append(str + "[]: null\n");
                }
            }
        }
        return stringBuffer.toString();
    }

    private static String typeToString(String str, Object obj, List list, boolean z) {
        if (obj == null) {
            return str + ": null\n";
        }
        if (isCollectionType(obj)) {
            return collectionTypeToString(str, obj, list, z);
        }
        if (isComplexType(obj)) {
            return str + ": " + getCompactObjectId(obj) + "\n";
        }
        return str + ": " + obj.toString() + "\n";
    }
}
