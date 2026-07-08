package com.navercorp.volleyextensions.volleyer;

import com.android.volley.RequestQueue;
import com.navercorp.volleyextensions.volleyer.builder.DeleteBuilder;
import com.navercorp.volleyextensions.volleyer.builder.GetBuilder;
import com.navercorp.volleyextensions.volleyer.builder.PostBuilder;
import com.navercorp.volleyextensions.volleyer.builder.PutBuilder;
import com.navercorp.volleyextensions.volleyer.factory.DefaultVolleyerConfigurationFactory;
import com.navercorp.volleyextensions.volleyer.util.Assert;
import com.navercorp.volleyextensions.volleyer.util.VolleyerLog;
import java.util.Map;
import java.util.WeakHashMap;

/* JADX INFO: loaded from: classes5.dex */
public class Volleyer {
    private static volatile Volleyer defaultVolleyer = new DummyVolleyer();
    private static final Map<RequestQueue, Volleyer> volleyers = new WeakHashMap();
    private volatile VolleyerConfiguration configuration = DefaultVolleyerConfigurationFactory.create();
    private final RequestQueue requestQueue;

    Volleyer(RequestQueue requestQueue) {
        this.requestQueue = requestQueue;
    }

    public static Volleyer volleyer() {
        logErrorIfDefaultNotSet();
        return defaultVolleyer;
    }

    private static void logErrorIfDefaultNotSet() {
        if (isDefaultVolleyerDummy()) {
            VolleyerLog.error("Default volleyer is not set. You have to set the default volleyer as first like this code. : \nvolleyer(requestQueue).settings().setAsDefault().done(); ", new Object[0]);
        }
    }

    private static boolean isDefaultVolleyerDummy() {
        return DummyVolleyer.class == defaultVolleyer.getClass();
    }

    public static synchronized Volleyer volleyer(RequestQueue requestQueue) {
        Assert.notNull(requestQueue, "RequestQueue");
        Map<RequestQueue, Volleyer> map = volleyers;
        Volleyer volleyer = map.get(requestQueue);
        if (volleyer != null) {
            return volleyer;
        }
        Volleyer volleyer2 = new Volleyer(requestQueue);
        map.put(requestQueue, volleyer2);
        return volleyer2;
    }

    public GetBuilder get(String str) {
        return new GetBuilder(this.requestQueue, this.configuration, str);
    }

    public PostBuilder post(String str) {
        return new PostBuilder(this.requestQueue, this.configuration, str);
    }

    public PutBuilder put(String str) {
        return new PutBuilder(this.requestQueue, this.configuration, str);
    }

    public DeleteBuilder delete(String str) {
        return new DeleteBuilder(this.requestQueue, this.configuration, str);
    }

    public Settings settings() {
        return new Settings();
    }

    public class Settings {
        private VolleyerConfiguration configuration;
        private boolean isDefaultVolleyer;

        private Settings() {
            this.isDefaultVolleyer = false;
        }

        public Settings setConfiguration(VolleyerConfiguration volleyerConfiguration) {
            Assert.notNull(volleyerConfiguration, "VolleyerConfiguration");
            this.configuration = volleyerConfiguration;
            return this;
        }

        public Settings setAsDefault() {
            this.isDefaultVolleyer = true;
            return this;
        }

        public void done() {
            setConfigurationToVolleyerIfNotNull();
            setDefaultVolleyerIfTrue();
        }

        private void setConfigurationToVolleyerIfNotNull() {
            VolleyerConfiguration volleyerConfiguration = this.configuration;
            if (volleyerConfiguration == null) {
                return;
            }
            Volleyer.this.configuration = volleyerConfiguration;
        }

        private void setDefaultVolleyerIfTrue() {
            if (this.isDefaultVolleyer) {
                Volleyer unused = Volleyer.defaultVolleyer = Volleyer.this;
            }
        }
    }
}
