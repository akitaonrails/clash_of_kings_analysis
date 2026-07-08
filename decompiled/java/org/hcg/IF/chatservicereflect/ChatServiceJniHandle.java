package org.hcg.IF.chatservicereflect;

import com.elex.chatservice.util.LogUtil;
import java.lang.reflect.Method;
import java.util.concurrent.Callable;
import java.util.concurrent.FutureTask;
import net.sf.json.xml.JSONTypes;
import org.hcg.IF.IF;

/* JADX INFO: loaded from: classes7.dex */
public class ChatServiceJniHandle {
    private static Object mJniObj;

    /* JADX INFO: Access modifiers changed from: private */
    public static Object getJniInstance() {
        if (mJniObj == null) {
            synchronized (ChatServiceJniHandle.class) {
                if (mJniObj == null) {
                    try {
                        Class<?> cls = Class.forName("com.elex.chatservice.host.GameHost");
                        if (cls != null) {
                            mJniObj = cls.getConstructor(null).newInstance(null);
                        }
                    } catch (Exception e) {
                        LogUtil.printException(e);
                    }
                }
            }
        }
        return mJniObj;
    }

    public static <T> T excuteJNIMethod(String str, final Object[] objArr) {
        final Method method;
        try {
            Class<?> cls = Class.forName("com.elex.chatservice.host.GameHost");
            if (cls == null || (method = cls.getMethod(str, getMethodTypeClass(objArr))) == null) {
                return null;
            }
            IF.getInstance().runOnGLThread(new FutureTask(new Callable() { // from class: org.hcg.IF.chatservicereflect.ChatServiceJniHandle$$ExternalSyntheticLambda0
                @Override // java.util.concurrent.Callable
                public final Object call() {
                    return ChatServiceJniHandle.lambda$excuteJNIMethod$0(method, objArr);
                }
            }));
            return (T) method.invoke(getJniInstance(), objArr);
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    static /* synthetic */ Object lambda$excuteJNIMethod$0(Method method, Object[] objArr) throws Exception {
        try {
            return method.invoke(getJniInstance(), objArr);
        } catch (Exception e) {
            LogUtil.printException(e);
            return null;
        }
    }

    public static void excuteJNIVoidMethod(final String str, final Object[] objArr) {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.chatservicereflect.ChatServiceJniHandle.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    Class<?> cls = Class.forName("com.elex.chatservice.host.GameHost");
                    if (cls != null) {
                        Method method = cls.getMethod(str, ChatServiceJniHandle.getMethodTypeClass(objArr));
                        if (method != null) {
                            method.invoke(ChatServiceJniHandle.getJniInstance(), objArr);
                        }
                    }
                } catch (Exception e) {
                    LogUtil.printException(e);
                }
            }
        });
    }

    private static Class[] getMethodTypeClass(String[] strArr) {
        if (strArr == null || strArr.length == 0) {
            return null;
        }
        int length = strArr.length;
        Class[] clsArr = new Class[length];
        for (int i = 0; i < length; i++) {
            String str = strArr[i];
            if (str != null && !str.trim().equals("")) {
                if (str.equals("int") || str.equals("Integer")) {
                    clsArr[i] = Integer.TYPE;
                } else if (str.equals("long") || str.equals("Long")) {
                    clsArr[i] = Long.TYPE;
                } else if (str.equals(JSONTypes.FLOAT) || str.equals("Float")) {
                    clsArr[i] = Float.TYPE;
                } else if (str.equals("double") || str.equals("Double")) {
                    clsArr[i] = Double.TYPE;
                } else if (str.equals(JSONTypes.BOOLEAN) || str.equals("Boolean")) {
                    clsArr[i] = Boolean.TYPE;
                } else {
                    clsArr[i] = String.class;
                }
            }
        }
        return clsArr;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static Class[] getMethodTypeClass(Object[] objArr) {
        if (objArr == null || objArr.length == 0) {
            return null;
        }
        int length = objArr.length;
        Class[] clsArr = new Class[length];
        for (int i = 0; i < length; i++) {
            Object obj = objArr[i];
            if (obj != null) {
                if (obj instanceof String) {
                    clsArr[i] = String.class;
                } else if (obj instanceof Long) {
                    clsArr[i] = Long.TYPE;
                } else if (obj instanceof Float) {
                    clsArr[i] = Float.TYPE;
                } else if (obj instanceof Integer) {
                    clsArr[i] = Integer.TYPE;
                } else if (obj instanceof Boolean) {
                    clsArr[i] = Boolean.TYPE;
                } else if (obj instanceof Double) {
                    clsArr[i] = Double.TYPE;
                }
            }
        }
        return clsArr;
    }

    private static Object[] getMethodParams(String[] strArr, String[] strArr2) {
        if (strArr == null || strArr2 == null || strArr2.length == 0) {
            return null;
        }
        int length = strArr2.length;
        Object[] objArr = new Object[length];
        for (int i = 0; i < length; i++) {
            String str = strArr2[i];
            String str2 = strArr[i];
            if (str != null && str2 != null) {
                if (str2.equals("int") || str2.equals("Integer")) {
                    objArr[i] = Integer.valueOf(Integer.parseInt(str));
                } else if (str2.equals("long") || str2.equals("Long")) {
                    objArr[i] = Long.valueOf(Long.parseLong(str));
                } else if (str2.equals(JSONTypes.FLOAT) || str2.equals("Float")) {
                    objArr[i] = Float.valueOf(Float.parseFloat(str));
                } else if (str2.equals("double") || str2.equals("Double")) {
                    objArr[i] = Double.valueOf(Double.parseDouble(str));
                } else if (str2.equals(JSONTypes.BOOLEAN) || str2.equals("Boolean")) {
                    objArr[i] = Boolean.valueOf(Boolean.parseBoolean(str));
                } else {
                    objArr[i] = str;
                }
            }
        }
        return objArr;
    }
}
