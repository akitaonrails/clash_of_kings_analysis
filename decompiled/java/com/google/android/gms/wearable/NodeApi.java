package com.google.android.gms.wearable;

import com.google.android.gms.common.api.GoogleApiClient;
import com.google.android.gms.common.api.PendingResult;
import com.google.android.gms.common.api.Result;
import java.util.List;

/* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
/* JADX INFO: loaded from: classes5.dex */
@Deprecated
public interface NodeApi {

    /* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
    @Deprecated
    public interface GetConnectedNodesResult extends Result {
        List<Node> getNodes();
    }

    /* JADX INFO: compiled from: com.google.android.gms:play-services-wearable@@18.0.0 */
    @Deprecated
    public interface GetLocalNodeResult extends Result {
        Node getNode();
    }

    PendingResult<GetConnectedNodesResult> getConnectedNodes(GoogleApiClient googleApiClient);

    PendingResult<GetLocalNodeResult> getLocalNode(GoogleApiClient googleApiClient);
}
