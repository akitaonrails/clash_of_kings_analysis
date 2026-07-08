package com.parse;

import bolts.Task;
import com.parse.ParseQuery;
import java.util.List;

/* JADX INFO: loaded from: classes5.dex */
class OfflineQueryController extends AbstractQueryController {
    private final ParseQueryController networkController;
    private final OfflineStore offlineStore;

    public OfflineQueryController(OfflineStore offlineStore, ParseQueryController parseQueryController) {
        this.offlineStore = offlineStore;
        this.networkController = parseQueryController;
    }

    @Override // com.parse.ParseQueryController
    public <T extends ParseObject> Task<List<T>> findAsync(ParseQuery.State<T> state, ParseUser parseUser, Task<Void> task) {
        if (state.isFromLocalDatastore()) {
            return this.offlineStore.findFromPinAsync(state.pinName(), state, parseUser);
        }
        return this.networkController.findAsync(state, parseUser, task);
    }

    @Override // com.parse.ParseQueryController
    public <T extends ParseObject> Task<Integer> countAsync(ParseQuery.State<T> state, ParseUser parseUser, Task<Void> task) {
        if (state.isFromLocalDatastore()) {
            return this.offlineStore.countFromPinAsync(state.pinName(), state, parseUser);
        }
        return this.networkController.countAsync(state, parseUser, task);
    }
}
