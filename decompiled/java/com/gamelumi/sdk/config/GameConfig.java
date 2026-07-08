package com.gamelumi.sdk.config;

/* JADX INFO: loaded from: classes3.dex */
public class GameConfig {
    String appKey;
    private String appSecret;
    public boolean authorizedEnabled;
    public boolean debug;
    public String orientation;

    private GameConfig() {
        this.authorizedEnabled = true;
    }

    public static final class Builder {
        private String appKey;
        private String appSecret;
        private boolean authorizedEnabled;
        private boolean debug;
        private String orientation;

        public Builder setAppKey(String str) {
            this.appKey = str;
            return this;
        }

        public Builder setAppSecret(String str) {
            this.appSecret = str;
            return this;
        }

        public Builder setOrientation(String str) {
            this.orientation = str;
            return this;
        }

        public Builder setDebug(boolean z) {
            this.debug = z;
            return this;
        }

        public Builder authorizedEnabled(boolean z) {
            this.authorizedEnabled = z;
            return this;
        }

        public GameConfig build() {
            GameConfig gameConfig = new GameConfig();
            gameConfig.appKey = this.appKey;
            gameConfig.appSecret = this.appSecret;
            gameConfig.debug = this.debug;
            gameConfig.orientation = this.orientation;
            gameConfig.authorizedEnabled = this.authorizedEnabled;
            return gameConfig;
        }
    }
}
