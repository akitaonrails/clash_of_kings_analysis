package com.parse;

import bolts.Continuation;
import bolts.Task;
import org.json.JSONObject;

/* JADX INFO: loaded from: classes5.dex */
class ParseConfigController {
    private ParseCurrentConfigController currentConfigController;
    private final ParseHttpClient restClient;

    public ParseConfigController(ParseHttpClient parseHttpClient, ParseCurrentConfigController parseCurrentConfigController) {
        this.restClient = parseHttpClient;
        this.currentConfigController = parseCurrentConfigController;
    }

    ParseCurrentConfigController getCurrentConfigController() {
        return this.currentConfigController;
    }

    public Task<ParseConfig> getAsync(String str) {
        ParseRESTConfigCommand parseRESTConfigCommandFetchConfigCommand = ParseRESTConfigCommand.fetchConfigCommand(str);
        parseRESTConfigCommandFetchConfigCommand.enableRetrying();
        return parseRESTConfigCommandFetchConfigCommand.executeAsync(this.restClient).onSuccessTask(new Continuation<JSONObject, Task<ParseConfig>>() { // from class: com.parse.ParseConfigController.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public Task<ParseConfig> then(Task<JSONObject> task) throws Exception {
                final ParseConfig parseConfig = new ParseConfig(task.getResult(), ParseDecoder.get());
                return ParseConfigController.this.currentConfigController.setCurrentConfigAsync(parseConfig).continueWith(new Continuation<Void, ParseConfig>() { // from class: com.parse.ParseConfigController.1.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public ParseConfig then(Task<Void> task2) throws Exception {
                        return parseConfig;
                    }
                });
            }
        });
    }
}
