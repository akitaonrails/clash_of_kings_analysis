package org.hcg.IF;

import android.util.Log;
import com.amazonaws.services.s3.internal.Constants;
import com.elex.chatservice.controller.JniController;
import com.facebook.devicerequests.internal.DeviceRequestsHelper;
import com.facebook.internal.NativeProtocol;
import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.entities.data.ISFSObject;
import com.smartfoxserver.v2.entities.data.SFSArray;
import com.smartfoxserver.v2.entities.data.SFSDataType;
import com.smartfoxserver.v2.entities.data.SFSDataWrapper;
import com.smartfoxserver.v2.entities.data.SFSObject;
import com.smartfoxserver.v2.exceptions.SFSException;
import com.twitter.sdk.android.core.internal.scribe.EventsFilesManager;
import java.math.BigDecimal;
import java.text.NumberFormat;
import java.util.Collection;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.UUID;
import java.util.Vector;
import org.apache.commons.lang3.StringUtils;
import org.cocos2dx.ext.Native;
import org.hcg.IF.jsondeserializer.ChatServiceJsonDeSerializer;
import org.hcg.stac.empire.publish.IPublishChannel;
import org.hcg.util.DeviceUtil;
import org.hcg.util.GameContext;
import sfs2x.client.SmartFox;
import sfs2x.client.core.BaseEvent;
import sfs2x.client.core.IEventListener;
import sfs2x.client.core.SFSEvent;
import sfs2x.client.core.sockets.SocketEvent;
import sfs2x.client.requests.BaseRequest;
import sfs2x.client.requests.ExtensionRequest;
import sfs2x.client.requests.JoinRoomRequest;
import sfs2x.client.requests.LoginRequest;
import sfs2x.client.requests.LogoutRequest;

/* JADX INFO: compiled from: NetClientManager.java */
/* JADX INFO: loaded from: classes7.dex */
class NetClient implements IEventListener {
    public static boolean debug = false;
    public static boolean isBeta = false;
    private String mZone = "COK1";
    private boolean newConnection = false;
    public SmartFox sfsClient;
    public String uid;

    public NetClient() {
        this.uid = "";
        this.uid = UUID.randomUUID().toString();
        isBeta = GameContext.getGamePublisher().getPublishChannel().equals(IPublishChannel.PUBLISH_BETA);
    }

    @Override // sfs2x.client.core.IEventListener
    public void dispatch(final BaseEvent baseEvent) throws SFSException {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.NetClient.1
            @Override // java.lang.Runnable
            public void run() {
                if (baseEvent.getType().equalsIgnoreCase(SFSEvent.EXTENSION_RESPONSE)) {
                    NetClient.this.onResponse(baseEvent.getArguments());
                    return;
                }
                if (baseEvent.getType().equalsIgnoreCase(SFSEvent.CONNECTION_LOST) || baseEvent.getType().equalsIgnoreCase(SocketEvent.OnDisconnect)) {
                    Log.d("Net", "COK Net dispatch >>>>>> CONNECTION_LOST");
                    Native.nativeConnectionLost(NetClient.this.uid, baseEvent.getType() + EventsFilesManager.ROLL_OVER_FILE_NAME_SEPARATOR + ((String) baseEvent.getArguments().get("reason")));
                    return;
                }
                if (baseEvent.getType().equalsIgnoreCase(SFSEvent.SOCKET_ERROR) || baseEvent.getType().equalsIgnoreCase(SocketEvent.OnError)) {
                    Log.d("Net", "COK Net dispatch >>>>>> SOCKET_ERROR");
                    Log.e("Net.java", "type = " + baseEvent.getType());
                    Native.nativeSFSConnectError(NetClient.this.uid, baseEvent.getType());
                    return;
                }
                if (baseEvent.getType().equalsIgnoreCase(SFSEvent.CONNECTION)) {
                    if (NetClient.this.sfsClient != null) {
                        Native.nativeConnectMode(NetClient.this.sfsClient.getConnectionMode());
                    }
                    if (baseEvent.getArguments().get("success").equals(true)) {
                        NetClient.this.newConnection = false;
                        Native.nativeConnectioSuccess(NetClient.this.uid);
                        return;
                    } else {
                        Log.d("Net", "COK Net dispatch >>>>>> CONNECTION not success");
                        Native.nativeSFSConnectError(NetClient.this.uid, "connectError");
                        return;
                    }
                }
                if (baseEvent.getType().equalsIgnoreCase(SFSEvent.LOGIN_ERROR)) {
                    HashMap map = new HashMap();
                    map.put("cmd", "login");
                    SFSObject sFSObject = new SFSObject();
                    sFSObject.putUtfString("errorMessage", (String) baseEvent.getArguments().get("errorMessage"));
                    if (baseEvent.getArguments().containsKey("errorCode")) {
                        sFSObject.putShort("errorCode", ((Short) baseEvent.getArguments().get("errorCode")).shortValue());
                    }
                    map.put(NativeProtocol.WEB_DIALOG_PARAMS, sFSObject);
                    NetClient.this.onResponse(map);
                    return;
                }
                if (baseEvent.getType().equalsIgnoreCase("login")) {
                    Log.d("Net", "COK Net dispatch >>>>>> login ok.");
                    if (NetClient.this.sfsClient != null) {
                        NetClient.this.sfsClient.enableLagMonitor(true);
                    }
                    HashMap map2 = new HashMap();
                    map2.put("cmd", "login");
                    map2.put(NativeProtocol.WEB_DIALOG_PARAMS, (ISFSObject) baseEvent.getArguments().get("data"));
                    NetClient.this.onResponse(map2);
                    return;
                }
                if (baseEvent.getType().equalsIgnoreCase("logout")) {
                    HashMap map3 = new HashMap();
                    map3.put("cmd", "logout");
                    SFSObject sFSObject2 = new SFSObject();
                    sFSObject2.putUtfString("zoneName", "");
                    map3.put(NativeProtocol.WEB_DIALOG_PARAMS, sFSObject2);
                    NetClient.this.onResponse(map3);
                    return;
                }
                if (baseEvent.getType().equalsIgnoreCase(SFSEvent.PUBLIC_MESSAGE)) {
                    HashMap map4 = new HashMap();
                    map4.put("cmd", "push.chat");
                    ISFSObject iSFSObject = (ISFSObject) baseEvent.getArguments().get("data");
                    iSFSObject.putUtfString("msg", (String) baseEvent.getArguments().get("message"));
                    map4.put(NativeProtocol.WEB_DIALOG_PARAMS, iSFSObject);
                    NetClient.this.onResponse(map4);
                    return;
                }
                if (baseEvent.getType().equalsIgnoreCase(SFSEvent.PING_PONG)) {
                    Native.nativeConnectionPingPong(NetClient.this.uid, 0);
                }
            }
        });
    }

    public void releaseSfsClient() {
        Log.d("Net", "COK Net releaseSfsClient >>>>>> sfs release");
        if (this.sfsClient != null) {
            removeListener();
            this.sfsClient = null;
        }
    }

    private void addListener() {
        SmartFox smartFox = this.sfsClient;
        if (smartFox == null) {
            return;
        }
        smartFox.addEventListener(SFSEvent.CONNECTION, this);
        this.sfsClient.addEventListener(SFSEvent.CONNECTION_LOST, this);
        this.sfsClient.addEventListener(SFSEvent.SOCKET_ERROR, this);
        this.sfsClient.getSocketEngine().getSocket().addEventListener(SocketEvent.OnError, this);
        this.sfsClient.getSocketEngine().getSocket().addEventListener(SocketEvent.OnDisconnect, this);
        this.sfsClient.addEventListener(SFSEvent.EXTENSION_RESPONSE, this);
        this.sfsClient.addEventListener("login", this);
        this.sfsClient.addEventListener(SFSEvent.LOGIN_ERROR, this);
        this.sfsClient.addEventListener("logout", this);
        this.sfsClient.addEventListener(SFSEvent.PUBLIC_MESSAGE, this);
        this.sfsClient.addEventListener(SFSEvent.CONNECTION_ATTEMPT_HTTP, this);
        this.sfsClient.addEventListener(SFSEvent.PING_PONG, this);
    }

    private void removeListener() {
        this.sfsClient.removeEventListener(SFSEvent.CONNECTION, this);
        this.sfsClient.removeEventListener(SFSEvent.CONNECTION_LOST, this);
        this.sfsClient.removeEventListener(SFSEvent.SOCKET_ERROR, this);
        this.sfsClient.removeEventListener(SFSEvent.EXTENSION_RESPONSE, this);
        this.sfsClient.removeEventListener("login", this);
        this.sfsClient.removeEventListener(SFSEvent.LOGIN_ERROR, this);
        this.sfsClient.removeEventListener("logout", this);
        this.sfsClient.removeEventListener(SFSEvent.PUBLIC_MESSAGE, this);
        this.sfsClient.removeEventListener(SFSEvent.CONNECTION_ATTEMPT_HTTP, this);
        this.sfsClient.removeEventListener(SFSEvent.PING_PONG, this);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onResponse(Map<String, Object> map) {
        long jNativeCCDictionary = Native.nativeCCDictionary();
        String string = map.get("cmd").toString();
        IF.getInstance().saveLastcmd(string);
        Native.nativeAddStringToCCDictionary(jNativeCCDictionary, "cmd", string);
        boolean z = StringUtils.isNotEmpty(string) && string.equals("chat.get.system.mails.v2");
        ISFSObject iSFSObject = (ISFSObject) map.get(NativeProtocol.WEB_DIALOG_PARAMS);
        byte[] byteArray = iSFSObject != null ? iSFSObject.getByteArray("rlQW45Y") : null;
        if (byteArray != null) {
            try {
                SFSObject sFSObjectNewFromBinaryData = SFSObject.newFromBinaryData(Native.nativeDataR(byteArray, iSFSObject.getInt("qqq").intValue()));
                if (z) {
                    ChatServiceJsonDeSerializer.getInstance().parseObject(sFSObjectNewFromBinaryData);
                    return;
                }
                Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, NativeProtocol.WEB_DIALOG_PARAMS, sfsObjectToCCDictionary(sFSObjectNewFromBinaryData));
            } catch (Exception e) {
                Log.e("onResponse", "chat.get.system.mails.v2 isGetMutiMailCmd");
                e.printStackTrace();
            }
        } else {
            byte[] byteArray2 = iSFSObject.getByteArray("r1QW4SY");
            if (byteArray2 != null) {
                try {
                    SFSObject sFSObjectNewFromBinaryData2 = SFSObject.newFromBinaryData(Native.BlowFishDecrypt(byteArray2));
                    if (z) {
                        ChatServiceJsonDeSerializer.getInstance().parseObject(sFSObjectNewFromBinaryData2);
                        return;
                    }
                    Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, NativeProtocol.WEB_DIALOG_PARAMS, sfsObjectToCCDictionary(sFSObjectNewFromBinaryData2));
                } catch (Exception e2) {
                    Log.e("onResponse", "chat.get.system.mails.v2 isGetMutiMailCmd");
                    e2.printStackTrace();
                }
            } else {
                if (z) {
                    ChatServiceJsonDeSerializer.getInstance().parseObject((SFSObject) iSFSObject);
                    Log.e("onResponse", "chat.get.system.mails.v2 isGetMutiMailCmd and return");
                    return;
                }
                Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, NativeProtocol.WEB_DIALOG_PARAMS, sfsObjectToCCDictionary(iSFSObject));
            }
        }
        Native.nativeOnResponse(this.uid, jNativeCCDictionary);
    }

    public void ReceveObj(ISFSObject iSFSObject) {
        iSFSObject.getByte("c");
        Short sh = iSFSObject.getShort("a");
        System.out.printf("zym ReceveObj:%d", sh);
        if (sh.shortValue() == 1) {
            ISFSObject sFSObject = iSFSObject.getSFSObject("p");
            Short sh2 = sFSObject.getShort(BaseRequest.KEY_ERROR_CODE);
            Map<String, Object> map = new HashMap<>();
            map.put("cmd", "login");
            if (sh2 != null) {
                Collection<String> utfStringArray = sFSObject.getUtfStringArray(BaseRequest.KEY_ERROR_PARAMS);
                if (utfStringArray != null) {
                    SFSObject sFSObject2 = new SFSObject();
                    System.out.print("zym err:" + utfStringArray.toString());
                    sFSObject2.putUtfString("errorMessage", utfStringArray.toString());
                    map.put(NativeProtocol.WEB_DIALOG_PARAMS, sFSObject2);
                }
            } else {
                map.put(NativeProtocol.WEB_DIALOG_PARAMS, sFSObject.getSFSObject("p"));
            }
            onResponse(map);
            return;
        }
        if (sh.shortValue() == 0 || sh.shortValue() == 26) {
            return;
        }
        if (sh.shortValue() == 29) {
            Native.nativeConnectionPingPong(this.uid, 0);
            return;
        }
        if (sh.shortValue() == 2 || sh.shortValue() == 1005 || sh.shortValue() != 13) {
            return;
        }
        ISFSObject sFSObject3 = iSFSObject.getSFSObject("p");
        String utfString = sFSObject3.getUtfString("c");
        System.out.printf("zym ReceveObj: " + utfString, new Object[0]);
        Map<String, Object> map2 = new HashMap<>();
        map2.put("cmd", utfString);
        map2.put(NativeProtocol.WEB_DIALOG_PARAMS, sFSObject3.getSFSObject("p"));
        onResponse(map2);
    }

    public static void transportMailInfo(final String str, final boolean z) {
        IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.NetClient.2
            @Override // java.lang.Runnable
            public void run() {
                try {
                    long jNativeCCDictionary = Native.nativeCCDictionary();
                    Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, "mailInfo", NetClient.sfsObjectToCCDictionary(ChatServiceJsonDeSerializer.getInstance().newFromJsonData(str)));
                    JniController.getInstance().excuteJNIVoidMethod("transportMailInfo", new Object[]{Long.valueOf(jNativeCCDictionary), Boolean.valueOf(z)});
                } catch (Exception unused) {
                    System.out.println("Net transportMailInfo json error:" + str);
                }
            }
        });
    }

    private static long sfsArrayToCCArray(ISFSArray iSFSArray) {
        long jNativeCCArray = Native.nativeCCArray();
        for (SFSDataWrapper sFSDataWrapper : iSFSArray) {
            switch (AnonymousClass4.$SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[sFSDataWrapper.getTypeId().ordinal()]) {
                case 1:
                    Native.nativeAddStringToCCArray(jNativeCCArray, ((Boolean) sFSDataWrapper.getObject()).booleanValue() ? "1" : "0");
                    continue;
                case 2:
                case 3:
                case 4:
                case 5:
                case 6:
                case 7:
                    Native.nativeAddStringToCCArray(jNativeCCArray, sFSDataWrapper.getObject().toString());
                    continue;
                case 8:
                    Native.nativeAddStringToCCArray(jNativeCCArray, (String) sFSDataWrapper.getObject());
                    continue;
                case 9:
                    Native.nativeAddCCObjectToCCArray(jNativeCCArray, sfsObjectToCCDictionary((ISFSObject) sFSDataWrapper.getObject()));
                    continue;
                case 10:
                    Native.nativeAddCCObjectToCCArray(jNativeCCArray, sfsArrayToCCArray((ISFSArray) sFSDataWrapper.getObject()));
                    continue;
                case 11:
                case 12:
                case 13:
                case 14:
                case 15:
                case 16:
                case 17:
                    long jNativeCCArray2 = Native.nativeCCArray();
                    Iterator it = ((Collection) sFSDataWrapper.getObject()).iterator();
                    while (it.hasNext()) {
                        Native.nativeAddStringToCCArray(jNativeCCArray2, it.next().toString());
                    }
                    Native.nativeAddCCObjectToCCArray(jNativeCCArray, jNativeCCArray2);
                    continue;
                case 18:
                    long jNativeCCArray3 = Native.nativeCCArray();
                    Iterator it2 = ((Collection) sFSDataWrapper.getObject()).iterator();
                    while (it2.hasNext()) {
                        Native.nativeAddStringToCCArray(jNativeCCArray3, (String) it2.next());
                    }
                    Native.nativeAddCCObjectToCCArray(jNativeCCArray, jNativeCCArray3);
                    continue;
                case 19:
                    Log.d("Net sfsArrayToCCArray", " CLASS");
                    break;
            }
            Log.d("Net sfsArrayToCCArray", " NULL");
        }
        return jNativeCCArray;
    }

    /* JADX INFO: renamed from: org.hcg.IF.NetClient$4, reason: invalid class name */
    /* JADX INFO: compiled from: NetClientManager.java */
    static /* synthetic */ class AnonymousClass4 {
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
        long jNativeCCDictionary = Native.nativeCCDictionary();
        if (iSFSObject == null) {
            return jNativeCCDictionary;
        }
        for (Map.Entry<String, SFSDataWrapper> entry : iSFSObject) {
            String key = entry.getKey();
            SFSDataWrapper value = entry.getValue();
            switch (AnonymousClass4.$SwitchMap$com$smartfoxserver$v2$entities$data$SFSDataType[value.getTypeId().ordinal()]) {
                case 1:
                    Native.nativeAddStringToCCDictionary(jNativeCCDictionary, key, ((Boolean) value.getObject()).booleanValue() ? "1" : "0");
                    continue;
                case 2:
                case 5:
                case 6:
                case 7:
                    Native.nativeAddStringToCCDictionary(jNativeCCDictionary, key, value.getObject().toString());
                    continue;
                case 3:
                    NumberFormat numberFormat = NumberFormat.getInstance();
                    numberFormat.setGroupingUsed(false);
                    Native.nativeAddStringToCCDictionary(jNativeCCDictionary, key, numberFormat.format(value.getObject()));
                    continue;
                case 4:
                    Native.nativeAddStringToCCDictionary(jNativeCCDictionary, key, new BigDecimal(value.getObject().toString()).toPlainString());
                    continue;
                case 8:
                    Native.nativeAddStringToCCDictionary(jNativeCCDictionary, key, (String) value.getObject());
                    continue;
                case 9:
                    Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, sfsObjectToCCDictionary((ISFSObject) value.getObject()));
                    continue;
                case 10:
                    Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, sfsArrayToCCArray((ISFSArray) value.getObject()));
                    continue;
                case 11:
                case 13:
                case 14:
                case 15:
                case 16:
                case 17:
                    long jNativeCCArray = Native.nativeCCArray();
                    Iterator it = ((Collection) value.getObject()).iterator();
                    while (it.hasNext()) {
                        Native.nativeAddStringToCCArray(jNativeCCArray, it.next().toString());
                    }
                    Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, jNativeCCArray);
                    continue;
                case 12:
                    byte[] byteArray = iSFSObject.getByteArray(key);
                    Native.nativeAddByteArrayToCCDictionary(jNativeCCDictionary, key, byteArray, byteArray.length);
                    continue;
                case 18:
                    if (checkSplitKey(key)) {
                        key.replace("_COK_LARGE_SPLIT", "");
                        Native.nativeAddStringToCCDictionary(jNativeCCDictionary, key, getSplitStringBy(value));
                    } else {
                        long jNativeCCArray2 = Native.nativeCCArray();
                        Iterator it2 = ((Collection) value.getObject()).iterator();
                        while (it2.hasNext()) {
                            Native.nativeAddStringToCCArray(jNativeCCArray2, (String) it2.next());
                        }
                        Native.nativeAddCCObjectToCCDictionary(jNativeCCDictionary, key, jNativeCCArray2);
                        continue;
                    }
                    break;
                case 19:
                    Log.d("Net sfsArrayToCCArray", " CLASS");
                    break;
            }
            Log.d("Net sfsArrayToCCArray", " NULL");
        }
        return jNativeCCDictionary;
    }

    private static String getSplitStringBy(SFSDataWrapper sFSDataWrapper) {
        Iterator it = ((Collection) sFSDataWrapper.getObject()).iterator();
        String str = "";
        while (it.hasNext()) {
            str = str + ((String) it.next());
        }
        return str;
    }

    private static boolean checkSplitKey(String str) {
        if (str.lastIndexOf("_COK_LARGE_SPLIT") == -1) {
            return false;
        }
        str.replace("_COK_LARGE_SPLIT", "");
        return true;
    }

    private static void AppendNetMessageCensus(final String str, final int i, final boolean z) {
        Log.d("Net", "AppendNetMessageCensus" + isBeta);
        if (isBeta) {
            IF.getInstance().runOnGLThread(new Runnable() { // from class: org.hcg.IF.NetClient.3
                @Override // java.lang.Runnable
                public void run() {
                    try {
                        Log.d("Net", "nativeAppendNetMsgCensus");
                        Native.nativeAppendNetMsgCensus(str, i, z);
                    } catch (Exception unused) {
                        System.out.println("net.java: AppendNetMessageCensus");
                    }
                }
            });
        }
    }

    public boolean isConnected() {
        if (this.newConnection) {
            SmartFox smartFox = this.sfsClient;
            if (smartFox != null && smartFox.isConnected() && !this.sfsClient.isConnecting()) {
                return true;
            }
        } else {
            SmartFox smartFox2 = this.sfsClient;
            if (smartFox2 != null && smartFox2.isConnected()) {
                return true;
            }
        }
        return false;
    }

    public boolean connect(String str, int i, String str2) {
        this.mZone = str2;
        if (this.sfsClient == null) {
            this.sfsClient = new SmartFox(debug);
            addListener();
            this.newConnection = true;
            Log.d("Net", "COK Net Connect >>>>>> start sfsClient");
        }
        Log.d("Net", "COK Net Connect >>>>>> ip:" + str + ", zone:" + str2 + ", port:" + i);
        try {
            Class.forName("sfs2x.client.controllers.system.ResHandshake", true, Thread.currentThread().getContextClassLoader());
            SmartFox smartFox = this.sfsClient;
            if (smartFox == null) {
                return false;
            }
            smartFox.connect(str, i);
            return true;
        } catch (ClassNotFoundException unused) {
            Log.d("aowe", "reset class loader");
            Thread.currentThread().setContextClassLoader(this.sfsClient.getClass().getClassLoader());
            return false;
        }
    }

    private void stopConnecting() {
        SmartFox smartFox = this.sfsClient;
        if (smartFox == null || smartFox.getSocketEngine() == null || this.sfsClient.getSocketEngine().getSocket() == null) {
            return;
        }
        this.sfsClient.getSocketEngine().getSocket().disconnect();
    }

    public boolean disconnect() {
        Log.d("Net", "COK Net disconnect >>>>>> ".concat(this.sfsClient == null ? Constants.NULL_VERSION_ID : ""));
        SmartFox smartFox = this.sfsClient;
        if (smartFox == null) {
            return true;
        }
        smartFox.disconnect();
        releaseSfsClient();
        return true;
    }

    public boolean logout() {
        AppendNetMessageCensus("logout", 0, false);
        SmartFox smartFox = this.sfsClient;
        if (smartFox == null || !smartFox.isConnected() || this.sfsClient.getSocketEngine().getUseBlueBox()) {
            return false;
        }
        StringBuilder sb = new StringBuilder("COK Net logout2 >>>>>> ");
        sb.append(this.sfsClient);
        Log.d("Net", sb.toString() == null ? Constants.NULL_VERSION_ID : "");
        this.sfsClient.send(new LogoutRequest());
        return true;
    }

    public boolean login(ISFSObject iSFSObject, String str, String str2) {
        Log.d("Net", "COK Net login >>>>>> username:" + str + ", passwd:" + str2);
        AppendNetMessageCensus("login", iSFSObject.toBinary().length, false);
        iSFSObject.putUtfString("region", GameContext.getActivityInstance().getResources().getConfiguration().locale.getCountry());
        iSFSObject.putSFSObject(DeviceRequestsHelper.DEVICE_INFO_PARAM, DeviceUtil.getDeviceInfo(GameContext.getActivityInstance()));
        SmartFox smartFox = this.sfsClient;
        if (smartFox == null) {
            return false;
        }
        smartFox.send(new LoginRequest(str, str2, this.mZone, iSFSObject));
        return true;
    }

    public boolean send(String str, ISFSObject iSFSObject) {
        byte[] binary = iSFSObject.toBinary();
        if (isBeta) {
            AppendNetMessageCensus(str, binary.length, false);
        }
        if (this.sfsClient != null && binary != null) {
            try {
                byte[] bArrNativeData = Native.nativeData(binary, binary.length);
                SFSObject sFSObject = new SFSObject();
                sFSObject.putByteArray(NativeProtocol.WEB_DIALOG_PARAMS, bArrNativeData);
                this.sfsClient.send(new ExtensionRequest(str, sFSObject));
                return true;
            } catch (NullPointerException unused) {
                Log.d("Net", "COK Net Send >>>>>> NullPointerException");
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return false;
    }

    public boolean send1(String str, ISFSObject iSFSObject) {
        System.out.println("COK Net Send1:" + str);
        if (isBeta) {
            AppendNetMessageCensus(str, iSFSObject.toBinary().length, false);
        }
        SmartFox smartFox = this.sfsClient;
        if (smartFox != null) {
            try {
                smartFox.send(new ExtensionRequest(str, iSFSObject));
                return true;
            } catch (NullPointerException unused) {
                Log.d("Net", "COK Net Send >>>>>> NullPointerException");
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        return false;
    }

    public void joinRoom(String str) {
        SmartFox smartFox = this.sfsClient;
        if (smartFox != null) {
            smartFox.send(new JoinRoomRequest(str));
        }
    }

    public static ISFSObject getSFSObject() {
        return new SFSObject();
    }

    public static ISFSArray getSFSArray() {
        return new SFSArray();
    }

    public static Collection<Integer> getIntArray() {
        return new Vector();
    }

    public static void addToIntArray(Collection<Integer> collection, int i) {
        collection.add(Integer.valueOf(i));
    }

    public boolean setBlueBox(boolean z) {
        SmartFox smartFox = this.sfsClient;
        if (smartFox == null) {
            return false;
        }
        smartFox.setUseBlueBox(z);
        return true;
    }
}
