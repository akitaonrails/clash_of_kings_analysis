package org.hcg.IF;

import android.util.Log;
import com.elex.chatservice.controller.ChatServiceController;
import com.elex.chatservice.controller.JniController;
import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.entities.data.SFSDataType;
import com.smartfoxserver.v2.entities.data.SFSDataWrapper;
import java.math.BigDecimal;
import java.text.NumberFormat;
import java.util.Collection;
import java.util.Iterator;
import java.util.Map;
import org.hcg.IF.jsondeserializer.ChatServiceJsonDeSerializer;

/* JADX INFO: loaded from: classes7.dex */
public class Net {
    private static native void nativeAddByteArrayToCCArray(long j, byte[] bArr, int i);

    private static native void nativeAddByteArrayToCCDictionary(long j, String str, byte[] bArr, int i);

    private static native void nativeAddCCObjectToCCArray(long j, long j2);

    /* JADX INFO: Access modifiers changed from: private */
    public static native void nativeAddCCObjectToCCDictionary(long j, String str, long j2);

    private static native void nativeAddStringToCCArray(long j, String str);

    private static native void nativeAddStringToCCDictionary(long j, String str, String str2);

    private static native void nativeAppendNetMsgCensus(String str, int i, boolean z);

    private static native long nativeCCArray();

    /* JADX INFO: Access modifiers changed from: private */
    public static native long nativeCCDictionary();

    private static native void nativeConnectMode(String str);

    private static native void nativeOnResponse(long j);

    public static void transportMailInfo(final String str, final int i) {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.Net.1
            @Override // java.lang.Runnable
            public void run() {
                try {
                    long jNativeCCDictionary = Net.nativeCCDictionary();
                    Net.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, "mailInfo", Net.sfsObjectToCCDictionary(ChatServiceJsonDeSerializer.getInstance().newFromJsonData(str)));
                    JniController.getInstance().excuteJNIVoidMethod("transportMailInfo", new Object[]{Long.valueOf(jNativeCCDictionary), Integer.valueOf(i)});
                } catch (Exception unused) {
                    System.out.println("Net transportMailInfo json error:" + str);
                }
            }
        });
    }

    public static void transportMailArray(String str) {
        try {
            final long jSfsArrayToCCArray = sfsArrayToCCArray(ChatServiceJsonDeSerializer.getInstance().newArrayFromJsonData(str));
            IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.Net.2
                @Override // java.lang.Runnable
                public void run() {
                    ChatServiceController.getInstance().host.transportMailArray(jSfsArrayToCCArray);
                }
            });
        } catch (Exception unused) {
            System.out.println("Net transportMailArray json error:" + str);
        }
    }

    private static long sfsArrayToCCArray(ISFSArray iSFSArray) {
        long jNativeCCArray = nativeCCArray();
        for (SFSDataWrapper sFSDataWrapper : iSFSArray) {
            switch (AnonymousClass3.$SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[sFSDataWrapper.getTypeId().ordinal()]) {
                case 1:
                    nativeAddStringToCCArray(jNativeCCArray, ((Boolean) sFSDataWrapper.getObject()).booleanValue() ? "1" : "0");
                    continue;
                case 2:
                case 3:
                case 4:
                case 5:
                case 6:
                case 7:
                    nativeAddStringToCCArray(jNativeCCArray, sFSDataWrapper.getObject().toString());
                    continue;
                case 8:
                    nativeAddStringToCCArray(jNativeCCArray, (String) sFSDataWrapper.getObject());
                    continue;
                case 9:
                    nativeAddCCObjectToCCArray(jNativeCCArray, sfsObjectToCCDictionary((ISFSObject) sFSDataWrapper.getObject()));
                    continue;
                case 10:
                    nativeAddCCObjectToCCArray(jNativeCCArray, sfsArrayToCCArray((ISFSArray) sFSDataWrapper.getObject()));
                    continue;
                case 11:
                case 12:
                case 13:
                case 14:
                case 15:
                case 16:
                case 17:
                    long jNativeCCArray2 = nativeCCArray();
                    Iterator it = ((Collection) sFSDataWrapper.getObject()).iterator();
                    while (it.hasNext()) {
                        nativeAddStringToCCArray(jNativeCCArray2, it.next().toString());
                    }
                    nativeAddCCObjectToCCArray(jNativeCCArray, jNativeCCArray2);
                    continue;
                case 18:
                    long jNativeCCArray3 = nativeCCArray();
                    Iterator it2 = ((Collection) sFSDataWrapper.getObject()).iterator();
                    while (it2.hasNext()) {
                        nativeAddStringToCCArray(jNativeCCArray3, (String) it2.next());
                    }
                    nativeAddCCObjectToCCArray(jNativeCCArray, jNativeCCArray3);
                    continue;
                case 19:
                    Log.d("Net sfsArrayToCCArray", " CLASS");
                    break;
            }
            Log.d("Net sfsArrayToCCArray", " NULL");
        }
        return jNativeCCArray;
    }

    /* JADX INFO: renamed from: org.hcg.IF.Net$3, reason: invalid class name */
    static /* synthetic */ class AnonymousClass3 {
        static final /* synthetic */ int[] $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType;

        static {
            int[] iArr = new int[SFSDataType.valuesCustom().length];
            $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType = iArr;
            try {
                iArr[SFSDataType.BOOL.ordinal()] = 1;
            } catch (NoSuchFieldError unused) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.BYTE.ordinal()] = 2;
            } catch (NoSuchFieldError unused2) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.DOUBLE.ordinal()] = 3;
            } catch (NoSuchFieldError unused3) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.FLOAT.ordinal()] = 4;
            } catch (NoSuchFieldError unused4) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.INT.ordinal()] = 5;
            } catch (NoSuchFieldError unused5) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.LONG.ordinal()] = 6;
            } catch (NoSuchFieldError unused6) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.SHORT.ordinal()] = 7;
            } catch (NoSuchFieldError unused7) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.UTF_STRING.ordinal()] = 8;
            } catch (NoSuchFieldError unused8) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.SFS_OBJECT.ordinal()] = 9;
            } catch (NoSuchFieldError unused9) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.SFS_ARRAY.ordinal()] = 10;
            } catch (NoSuchFieldError unused10) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.BOOL_ARRAY.ordinal()] = 11;
            } catch (NoSuchFieldError unused11) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.BYTE_ARRAY.ordinal()] = 12;
            } catch (NoSuchFieldError unused12) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.DOUBLE_ARRAY.ordinal()] = 13;
            } catch (NoSuchFieldError unused13) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.FLOAT_ARRAY.ordinal()] = 14;
            } catch (NoSuchFieldError unused14) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.INT_ARRAY.ordinal()] = 15;
            } catch (NoSuchFieldError unused15) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.LONG_ARRAY.ordinal()] = 16;
            } catch (NoSuchFieldError unused16) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.SHORT_ARRAY.ordinal()] = 17;
            } catch (NoSuchFieldError unused17) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.UTF_STRING_ARRAY.ordinal()] = 18;
            } catch (NoSuchFieldError unused18) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.CLASS.ordinal()] = 19;
            } catch (NoSuchFieldError unused19) {
            }
            try {
                $SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[SFSDataType.NULL.ordinal()] = 20;
            } catch (NoSuchFieldError unused20) {
            }
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static long sfsObjectToCCDictionary(ISFSObject iSFSObject) {
        long jNativeCCDictionary = nativeCCDictionary();
        if (iSFSObject == null) {
            return jNativeCCDictionary;
        }
        for (Map.Entry<String, SFSDataWrapper> entry : iSFSObject) {
            String key = entry.getKey();
            SFSDataWrapper value = entry.getValue();
            switch (AnonymousClass3.$SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[value.getTypeId().ordinal()]) {
                case 1:
                    nativeAddStringToCCDictionary(jNativeCCDictionary, key, ((Boolean) value.getObject()).booleanValue() ? "1" : "0");
                    continue;
                case 2:
                case 5:
                case 6:
                case 7:
                    nativeAddStringToCCDictionary(jNativeCCDictionary, key, value.getObject().toString());
                    continue;
                case 3:
                    NumberFormat numberFormat = NumberFormat.getInstance();
                    numberFormat.setGroupingUsed(false);
                    nativeAddStringToCCDictionary(jNativeCCDictionary, key, numberFormat.format(value.getObject()));
                    continue;
                case 4:
                    nativeAddStringToCCDictionary(jNativeCCDictionary, key, new BigDecimal(value.getObject().toString()).toPlainString());
                    continue;
                case 8:
                    nativeAddStringToCCDictionary(jNativeCCDictionary, key, (String) value.getObject());
                    continue;
                case 9:
                    nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, sfsObjectToCCDictionary((ISFSObject) value.getObject()));
                    continue;
                case 10:
                    nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, sfsArrayToCCArray((ISFSArray) value.getObject()));
                    continue;
                case 11:
                case 13:
                case 14:
                case 15:
                case 16:
                case 17:
                    long jNativeCCArray = nativeCCArray();
                    Iterator it = ((Collection) value.getObject()).iterator();
                    while (it.hasNext()) {
                        nativeAddStringToCCArray(jNativeCCArray, it.next().toString());
                    }
                    nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, jNativeCCArray);
                    continue;
                case 12:
                    byte[] byteArray = iSFSObject.getByteArray(key);
                    nativeAddByteArrayToCCDictionary(jNativeCCDictionary, key, byteArray, byteArray.length);
                    continue;
                case 18:
                    long jNativeCCArray2 = nativeCCArray();
                    Iterator it2 = ((Collection) value.getObject()).iterator();
                    while (it2.hasNext()) {
                        nativeAddStringToCCArray(jNativeCCArray2, (String) it2.next());
                    }
                    nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, jNativeCCArray2);
                    continue;
                case 19:
                    Log.d("Net sfsArrayToCCArray", " CLASS");
                    break;
            }
            Log.d("Net sfsArrayToCCArray", " NULL");
        }
        return jNativeCCDictionary;
    }
}
