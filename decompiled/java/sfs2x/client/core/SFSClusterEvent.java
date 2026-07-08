package sfs2x.client.core;

import java.util.Map;

/* JADX INFO: loaded from: classes7.dex */
public class SFSClusterEvent extends BaseEvent {
    public static final String CONNECTION_REQUIRED = "connectionRequired";
    public static final String LOAD_BALANCER_ERROR = "loadBalancerError";

    public SFSClusterEvent(String str, Map<String, Object> map) {
        super(str, map);
    }

    public SFSClusterEvent(String str) {
        super(str, null);
    }
}
