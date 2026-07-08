package com.elex.timeline.manager;

import android.content.Context;
import com.amazonaws.auth.CognitoCachingCredentialsProvider;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferListener;
import com.amazonaws.mobileconnectors.s3.transferutility.TransferUtility;
import com.amazonaws.regions.Regions;
import com.amazonaws.services.s3.AmazonS3Client;
import java.io.File;

/* JADX INFO: loaded from: classes3.dex */
public class AwsManager {
    public static final String COGNITO_POOL_ID = "us-east-1:6230e174-850c-45c8-9e26-67ba0622cdf3";
    private static AwsManager mInstance;
    private static CognitoCachingCredentialsProvider sCredProvider;
    private static AmazonS3Client sS3Client;
    private static TransferUtility sTransferUtility;
    private Context context;
    private TransferUtility transferUtility;

    public static AwsManager getInstance(Context context) {
        if (mInstance == null) {
            synchronized (AwsManager.class) {
                if (mInstance == null) {
                    mInstance = new AwsManager(context);
                }
            }
        }
        return mInstance;
    }

    private AwsManager(Context context) {
        this.transferUtility = null;
        this.context = context;
        this.transferUtility = getTransferUtility(context);
    }

    public static TransferUtility getTransferUtility(Context context) {
        if (sTransferUtility == null) {
            sTransferUtility = new TransferUtility(getS3Client(context.getApplicationContext()), context.getApplicationContext());
        }
        return sTransferUtility;
    }

    public static AmazonS3Client getS3Client(Context context) {
        if (sS3Client == null) {
            sS3Client = new AmazonS3Client(getCredProvider(context.getApplicationContext()));
        }
        return sS3Client;
    }

    public void uploadImage(int i, File file, String str, TransferListener transferListener) {
        TransferUtility transferUtility = this.transferUtility;
        if (transferUtility != null) {
            if (i == 0) {
                transferUtility.upload(getBucketName(), str, file).setTransferListener(transferListener);
            } else if (i == 1) {
                transferUtility.upload(getBucketName(), str, file).setTransferListener(transferListener);
            } else if (i == 2) {
                transferUtility.upload(getBucketName(), str, file).setTransferListener(transferListener);
            }
        }
    }

    private static CognitoCachingCredentialsProvider getCredProvider(Context context) {
        if (sCredProvider == null) {
            sCredProvider = new CognitoCachingCredentialsProvider(context.getApplicationContext(), "us-east-1:6230e174-850c-45c8-9e26-67ba0622cdf3", Regions.US_EAST_1);
        }
        return sCredProvider;
    }

    public String getBucketName() {
        if (this.context.getPackageName().contains("inner")) {
            return "forum111111";
        }
        return "forum100001";
    }
}
