package com.appcoins.communication.requester;

import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Parcelable;
import com.appcoins.communication.MessageProcessorActivity;

/* JADX INFO: loaded from: classes.dex */
class MessageRequesterSender {
    private final Context context;
    private final String requesterActivityUri;
    private final String targetPackage;
    private final String targetUri;

    MessageRequesterSender(Context context, String targetPackage, String targetUri, String requesterActivityUri) {
        this.context = context;
        this.targetPackage = targetPackage;
        this.targetUri = targetUri;
        this.requesterActivityUri = requesterActivityUri;
    }

    public void sendMessage(long requestCode, int methodId, Parcelable arguments) {
        Intent intent = new Intent("android.intent.action.VIEW", Uri.parse(this.targetUri));
        intent.putExtra(MessageProcessorActivity.REQUESTER_ACTIVITY_URI, this.requesterActivityUri);
        intent.putExtra(MessageProcessorActivity.MESSAGE_ID, requestCode);
        intent.putExtra(MessageProcessorActivity.REQUESTER_PACKAGE_NAME, this.context.getPackageName());
        intent.putExtra(MessageProcessorActivity.METHOD_ID, methodId);
        intent.putExtra(MessageProcessorActivity.ARGUMENTS, arguments);
        intent.setFlags(276824064);
        intent.setPackage(this.targetPackage);
        this.context.startActivity(intent);
    }
}
