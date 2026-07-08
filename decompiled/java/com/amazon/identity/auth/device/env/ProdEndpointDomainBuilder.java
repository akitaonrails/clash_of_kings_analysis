package com.amazon.identity.auth.device.env;

import android.content.Context;
import com.amazon.identity.auth.device.api.authorization.Region;
import com.amazon.identity.auth.device.authorization.Service;
import com.amazon.identity.auth.device.authorization.Stage;
import com.amazon.identity.auth.device.dataobject.AppInfo;

/* JADX INFO: loaded from: classes.dex */
public class ProdEndpointDomainBuilder extends AbstractEndpointDomainBuilder {
    static {
        addEndpoint(Service.AUTHORIZATION, Stage.PROD, false, Region.NA, "https://na.account.amazon.com");
        addEndpoint(Service.AUTHORIZATION, Stage.PROD, false, Region.EU, "https://eu.account.amazon.com");
        addEndpoint(Service.AUTHORIZATION, Stage.PROD, false, Region.FE, "https://apac.account.amazon.com");
        addEndpoint(Service.PANDA, Stage.PROD, true, Region.NA, "https://api.sandbox.amazon.com");
        addEndpoint(Service.PANDA, Stage.PROD, true, Region.EU, "https://api.sandbox.amazon.co.uk");
        addEndpoint(Service.PANDA, Stage.PROD, true, Region.FE, "https://api-sandbox.amazon.co.jp");
        addEndpoint(Service.PANDA, Stage.PROD, false, Region.NA, "https://api.amazon.com");
        addEndpoint(Service.PANDA, Stage.PROD, false, Region.EU, "https://api.amazon.co.uk");
        addEndpoint(Service.PANDA, Stage.PROD, false, Region.FE, "https://api.amazon.co.jp");
    }

    ProdEndpointDomainBuilder(Context context, AppInfo appInfo) {
        super(context, appInfo);
        this.stage = Stage.PROD;
    }
}
