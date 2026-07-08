package com.amazonaws.services.s3.model.transform;

import com.amazonaws.services.s3.internal.ServerSideEncryptionResult;

/* JADX INFO: Access modifiers changed from: package-private */
/* JADX INFO: loaded from: classes.dex */
public abstract class AbstractSSEHandler extends AbstractHandler implements ServerSideEncryptionResult {
    protected abstract ServerSideEncryptionResult sseResult();

    AbstractSSEHandler() {
    }

    @Override // com.amazonaws.services.s3.internal.ServerSideEncryptionResult
    public final String getSSEAlgorithm() {
        ServerSideEncryptionResult serverSideEncryptionResultSseResult = sseResult();
        if (serverSideEncryptionResultSseResult == null) {
            return null;
        }
        return serverSideEncryptionResultSseResult.getSSEAlgorithm();
    }

    @Override // com.amazonaws.services.s3.internal.ServerSideEncryptionResult
    public final void setSSEAlgorithm(String str) {
        ServerSideEncryptionResult serverSideEncryptionResultSseResult = sseResult();
        if (serverSideEncryptionResultSseResult != null) {
            serverSideEncryptionResultSseResult.setSSEAlgorithm(str);
        }
    }

    @Override // com.amazonaws.services.s3.internal.ServerSideEncryptionResult
    public final String getSSECustomerAlgorithm() {
        ServerSideEncryptionResult serverSideEncryptionResultSseResult = sseResult();
        if (serverSideEncryptionResultSseResult == null) {
            return null;
        }
        return serverSideEncryptionResultSseResult.getSSECustomerAlgorithm();
    }

    @Override // com.amazonaws.services.s3.internal.ServerSideEncryptionResult
    public final void setSSECustomerAlgorithm(String str) {
        ServerSideEncryptionResult serverSideEncryptionResultSseResult = sseResult();
        if (serverSideEncryptionResultSseResult != null) {
            serverSideEncryptionResultSseResult.setSSECustomerAlgorithm(str);
        }
    }

    @Override // com.amazonaws.services.s3.internal.ServerSideEncryptionResult
    public final String getSSECustomerKeyMd5() {
        ServerSideEncryptionResult serverSideEncryptionResultSseResult = sseResult();
        if (serverSideEncryptionResultSseResult == null) {
            return null;
        }
        return serverSideEncryptionResultSseResult.getSSECustomerKeyMd5();
    }

    @Override // com.amazonaws.services.s3.internal.ServerSideEncryptionResult
    public final void setSSECustomerKeyMd5(String str) {
        ServerSideEncryptionResult serverSideEncryptionResultSseResult = sseResult();
        if (serverSideEncryptionResultSseResult != null) {
            serverSideEncryptionResultSseResult.setSSECustomerKeyMd5(str);
        }
    }
}
