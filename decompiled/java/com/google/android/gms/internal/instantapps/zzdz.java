package com.google.android.gms.internal.instantapps;

import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.lang.reflect.Method;
import java.lang.reflect.Modifier;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;
import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-instantapps@@17.0.1 */
/* JADX INFO: loaded from: classes4.dex */
final class zzdz {
    static String zza(zzdx zzdxVar, String str) {
        StringBuilder sb = new StringBuilder();
        sb.append("# ");
        sb.append(str);
        zzd(zzdxVar, sb, 0);
        return sb.toString();
    }

    static final void zzb(StringBuilder sb, int i, String str, Object obj) {
        if (obj instanceof List) {
            Iterator it = ((List) obj).iterator();
            while (it.hasNext()) {
                zzb(sb, i, str, it.next());
            }
            return;
        }
        if (obj instanceof Map) {
            Iterator it2 = ((Map) obj).entrySet().iterator();
            while (it2.hasNext()) {
                zzb(sb, i, str, (Map.Entry) it2.next());
            }
            return;
        }
        sb.append('\n');
        int i2 = 0;
        for (int i3 = 0; i3 < i; i3++) {
            sb.append(' ');
        }
        sb.append(str);
        if (obj instanceof String) {
            sb.append(": \"");
            sb.append(zzeu.zza(zzbw.zzm((String) obj)));
            sb.append(Typography.quote);
            return;
        }
        if (obj instanceof zzbw) {
            sb.append(": \"");
            sb.append(zzeu.zza((zzbw) obj));
            sb.append(Typography.quote);
            return;
        }
        if (obj instanceof zzcu) {
            sb.append(" {");
            zzd((zzcu) obj, sb, i + 2);
            sb.append("\n");
            while (i2 < i) {
                sb.append(' ');
                i2++;
            }
            sb.append("}");
            return;
        }
        if (!(obj instanceof Map.Entry)) {
            sb.append(": ");
            sb.append(obj.toString());
            return;
        }
        sb.append(" {");
        Map.Entry entry = (Map.Entry) obj;
        int i4 = i + 2;
        zzb(sb, i4, "key", entry.getKey());
        zzb(sb, i4, "value", entry.getValue());
        sb.append("\n");
        while (i2 < i) {
            sb.append(' ');
            i2++;
        }
        sb.append("}");
    }

    private static final String zzc(String str) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < str.length(); i++) {
            char cCharAt = str.charAt(i);
            if (Character.isUpperCase(cCharAt)) {
                sb.append(EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR);
            }
            sb.append(Character.toLowerCase(cCharAt));
        }
        return sb.toString();
    }

    private static void zzd(zzdx zzdxVar, StringBuilder sb, int i) {
        boolean zEquals;
        HashMap map = new HashMap();
        HashMap map2 = new HashMap();
        TreeSet<String> treeSet = new TreeSet();
        for (Method method : zzdxVar.getClass().getDeclaredMethods()) {
            map2.put(method.getName(), method);
            if (method.getParameterTypes().length == 0) {
                map.put(method.getName(), method);
                if (method.getName().startsWith("get")) {
                    treeSet.add(method.getName());
                }
            }
        }
        for (String str : treeSet) {
            String strSubstring = str.startsWith("get") ? str.substring(3) : str;
            if (strSubstring.endsWith("List") && !strSubstring.endsWith("OrBuilderList") && !strSubstring.equals("List")) {
                String strValueOf = String.valueOf(strSubstring.substring(0, 1).toLowerCase());
                String strValueOf2 = String.valueOf(strSubstring.substring(1, strSubstring.length() - 4));
                String strConcat = strValueOf2.length() != 0 ? strValueOf.concat(strValueOf2) : new String(strValueOf);
                Method method2 = (Method) map.get(str);
                if (method2 != null && method2.getReturnType().equals(List.class)) {
                    zzb(sb, i, zzc(strConcat), zzcu.zzq(method2, zzdxVar, new Object[0]));
                }
            }
            if (strSubstring.endsWith("Map") && !strSubstring.equals("Map")) {
                String strValueOf3 = String.valueOf(strSubstring.substring(0, 1).toLowerCase());
                String strValueOf4 = String.valueOf(strSubstring.substring(1, strSubstring.length() - 3));
                String strConcat2 = strValueOf4.length() != 0 ? strValueOf3.concat(strValueOf4) : new String(strValueOf3);
                Method method3 = (Method) map.get(str);
                if (method3 != null && method3.getReturnType().equals(Map.class) && !method3.isAnnotationPresent(Deprecated.class) && Modifier.isPublic(method3.getModifiers())) {
                    zzb(sb, i, zzc(strConcat2), zzcu.zzq(method3, zzdxVar, new Object[0]));
                }
            }
            String strValueOf5 = String.valueOf(strSubstring);
            if (((Method) map2.get(strValueOf5.length() != 0 ? "set".concat(strValueOf5) : new String("set"))) != null) {
                if (strSubstring.endsWith("Bytes")) {
                    String strValueOf6 = String.valueOf(strSubstring.substring(0, strSubstring.length() - 5));
                    if (!map.containsKey(strValueOf6.length() != 0 ? "get".concat(strValueOf6) : new String("get"))) {
                    }
                }
                String strValueOf7 = String.valueOf(strSubstring.substring(0, 1).toLowerCase());
                String strValueOf8 = String.valueOf(strSubstring.substring(1));
                String strConcat3 = strValueOf8.length() != 0 ? strValueOf7.concat(strValueOf8) : new String(strValueOf7);
                String strValueOf9 = String.valueOf(strSubstring);
                Method method4 = (Method) map.get(strValueOf9.length() != 0 ? "get".concat(strValueOf9) : new String("get"));
                String strValueOf10 = String.valueOf(strSubstring);
                Method method5 = (Method) map.get(strValueOf10.length() != 0 ? "has".concat(strValueOf10) : new String("has"));
                if (method4 != null) {
                    Object objZzq = zzcu.zzq(method4, zzdxVar, new Object[0]);
                    if (method5 == null) {
                        if (objZzq instanceof Boolean) {
                            if (((Boolean) objZzq).booleanValue()) {
                                zzb(sb, i, zzc(strConcat3), objZzq);
                            }
                        } else if (objZzq instanceof Integer) {
                            if (((Integer) objZzq).intValue() != 0) {
                                zzb(sb, i, zzc(strConcat3), objZzq);
                            }
                        } else if (objZzq instanceof Float) {
                            if (((Float) objZzq).floatValue() != 0.0f) {
                                zzb(sb, i, zzc(strConcat3), objZzq);
                            }
                        } else if (!(objZzq instanceof Double)) {
                            if (objZzq instanceof String) {
                                zEquals = objZzq.equals("");
                            } else if (objZzq instanceof zzbw) {
                                zEquals = objZzq.equals(zzbw.zzb);
                            } else if (objZzq instanceof zzdx) {
                                if (objZzq != ((zzdx) objZzq).zzm()) {
                                    zzb(sb, i, zzc(strConcat3), objZzq);
                                }
                            } else if (!(objZzq instanceof Enum) || ((Enum) objZzq).ordinal() != 0) {
                                zzb(sb, i, zzc(strConcat3), objZzq);
                            }
                            if (!zEquals) {
                                zzb(sb, i, zzc(strConcat3), objZzq);
                            }
                        } else if (((Double) objZzq).doubleValue() != 0.0d) {
                            zzb(sb, i, zzc(strConcat3), objZzq);
                        }
                    } else if (((Boolean) zzcu.zzq(method5, zzdxVar, new Object[0])).booleanValue()) {
                        zzb(sb, i, zzc(strConcat3), objZzq);
                    }
                }
            }
        }
        if (zzdxVar instanceof zzcs) {
            zzcn zzcnVar = ((zzcs) zzdxVar).zzb;
            throw null;
        }
        zzex zzexVar = ((zzcu) zzdxVar).zzc;
        if (zzexVar != null) {
            zzexVar.zzg(sb, i);
        }
    }
}
