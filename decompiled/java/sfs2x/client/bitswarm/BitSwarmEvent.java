package sfs2x.client.bitswarm;

import java.util.Map;
import sfs2x.client.core.BaseEvent;

/* JADX INFO: loaded from: classes7.dex */
public class BitSwarmEvent extends BaseEvent {
    public static final String CONNECT = "connect";
    public static final String DATA_ERROR = "dataError";
    public static final String DISCONNECT = "disconnect";
    public static final String IO_ERROR = "ioError";
    public static final String RECONNECTION_TRY = "reconnectionTry";
    public static final String SECURITY_ERROR = "securityError";

    public BitSwarmEvent(String str) {
        super(str, null);
    }

    public BitSwarmEvent(String str, Map<String, Object> map) {
        super(str, map);
    }
}
