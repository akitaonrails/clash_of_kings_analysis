package com.appcoins.sdk.billing.models;

/* JADX INFO: loaded from: classes.dex */
public class WalletGenerationModel {
    private final boolean error;
    private final String ewt;
    private final String signature;
    private final String walletAddress;

    public WalletGenerationModel(String walletAddress, String signature, String ewt, boolean error) {
        this.walletAddress = walletAddress;
        this.signature = signature;
        this.ewt = ewt;
        this.error = error;
    }

    private WalletGenerationModel() {
        this.walletAddress = "";
        this.signature = "";
        this.ewt = "";
        this.error = true;
    }

    public static WalletGenerationModel createErrorWalletGenerationModel() {
        return new WalletGenerationModel();
    }

    public String getWalletAddress() {
        return this.walletAddress;
    }

    public String getSignature() {
        return this.signature;
    }

    public String getEwt() {
        return this.ewt;
    }

    public boolean hasError() {
        return this.error;
    }
}
