package com.google.android.gms.internal.wearable;

import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.lang.reflect.Method;
import java.lang.reflect.Modifier;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;
import kotlin.text.Typography;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes4.dex */
final class zzde {
    static String zza(zzdc zzdcVar, String str) {
        StringBuilder sb = new StringBuilder();
        sb.append("# ");
        sb.append(str);
        zzd(zzdcVar, sb, 0);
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
            sb.append(zzec.zza(zzaw.zzo((String) obj)));
            sb.append(Typography.quote);
            return;
        }
        if (obj instanceof zzaw) {
            sb.append(": \"");
            sb.append(zzec.zza((zzaw) obj));
            sb.append(Typography.quote);
            return;
        }
        if (obj instanceof zzbv) {
            sb.append(" {");
            zzd((zzbv) obj, sb, i + 2);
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
            sb.append(obj);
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

    private static void zzd(zzdc zzdcVar, StringBuilder sb, int i) {
        boolean zEquals;
        HashMap map = new HashMap();
        HashMap map2 = new HashMap();
        TreeSet<String> treeSet = new TreeSet();
        for (Method method : zzdcVar.getClass().getDeclaredMethods()) {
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
                String strConcat = String.valueOf(strSubstring.substring(0, 1).toLowerCase()).concat(String.valueOf(strSubstring.substring(1, strSubstring.length() - 4)));
                Method method2 = (Method) map.get(str);
                if (method2 != null && method2.getReturnType().equals(List.class)) {
                    zzb(sb, i, zzc(strConcat), zzbv.zzX(method2, zzdcVar, new Object[0]));
                }
            }
            if (strSubstring.endsWith("Map") && !strSubstring.equals("Map")) {
                String strConcat2 = String.valueOf(strSubstring.substring(0, 1).toLowerCase()).concat(String.valueOf(strSubstring.substring(1, strSubstring.length() - 3)));
                Method method3 = (Method) map.get(str);
                if (method3 != null && method3.getReturnType().equals(Map.class) && !method3.isAnnotationPresent(Deprecated.class) && Modifier.isPublic(method3.getModifiers())) {
                    zzb(sb, i, zzc(strConcat2), zzbv.zzX(method3, zzdcVar, new Object[0]));
                }
            }
            if (((Method) map2.get("set".concat(String.valueOf(strSubstring)))) != null && (!strSubstring.endsWith("Bytes") || !map.containsKey("get".concat(String.valueOf(strSubstring.substring(0, strSubstring.length() - 5)))))) {
                String strConcat3 = String.valueOf(strSubstring.substring(0, 1).toLowerCase()).concat(String.valueOf(strSubstring.substring(1)));
                Method method4 = (Method) map.get("get".concat(String.valueOf(strSubstring)));
                Method method5 = (Method) map.get("has".concat(String.valueOf(strSubstring)));
                if (method4 != null) {
                    Object objZzX = zzbv.zzX(method4, zzdcVar, new Object[0]);
                    if (method5 == null) {
                        if (objZzX instanceof Boolean) {
                            if (((Boolean) objZzX).booleanValue()) {
                                zzb(sb, i, zzc(strConcat3), objZzX);
                            }
                        } else if (objZzX instanceof Integer) {
                            if (((Integer) objZzX).intValue() != 0) {
                                zzb(sb, i, zzc(strConcat3), objZzX);
                            }
                        } else if (objZzX instanceof Float) {
                            if (Float.floatToRawIntBits(((Float) objZzX).floatValue()) != 0) {
                                zzb(sb, i, zzc(strConcat3), objZzX);
                            }
                        } else if (!(objZzX instanceof Double)) {
                            if (objZzX instanceof String) {
                                zEquals = objZzX.equals("");
                            } else if (objZzX instanceof zzaw) {
                                zEquals = objZzX.equals(zzaw.zzb);
                            } else if (objZzX instanceof zzdc) {
                                if (objZzX != ((zzdc) objZzX).zzac()) {
                                    zzb(sb, i, zzc(strConcat3), objZzX);
                                }
                            } else if (!(objZzX instanceof Enum) || ((Enum) objZzX).ordinal() != 0) {
                                zzb(sb, i, zzc(strConcat3), objZzX);
                            }
                            if (!zEquals) {
                                zzb(sb, i, zzc(strConcat3), objZzX);
                            }
                        } else if (Double.doubleToRawLongBits(((Double) objZzX).doubleValue()) != 0) {
                            zzb(sb, i, zzc(strConcat3), objZzX);
                        }
                    } else if (((Boolean) zzbv.zzX(method5, zzdcVar, new Object[0])).booleanValue()) {
                        zzb(sb, i, zzc(strConcat3), objZzX);
                    }
                }
            }
        }
        if (zzdcVar instanceof zzbt) {
            zzbo zzboVar = ((zzbt) zzdcVar).zzb;
            throw null;
        }
        zzef zzefVar = ((zzbv) zzdcVar).zzc;
        if (zzefVar != null) {
            zzefVar.zzg(sb, i);
        }
    }
}
