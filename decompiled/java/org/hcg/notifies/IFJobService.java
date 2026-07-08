package org.hcg.notifies;

import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.Context;
import android.util.Log;

/* JADX INFO: loaded from: classes7.dex */
public class IFJobService extends JobService {
    @Override // android.app.job.JobService
    public boolean onStopJob(JobParameters jobParameters) {
        return false;
    }

    @Override // android.app.job.JobService
    public boolean onStartJob(JobParameters jobParameters) {
        try {
            Context applicationContext = getApplicationContext();
            LocalNotificationManager localNotificationManager = new LocalNotificationManager(applicationContext);
            Log.d("COK_JOB", "context=" + applicationContext + ", this=" + this);
            localNotificationManager.fireNotificationNew2(applicationContext, jobParameters);
            return false;
        } catch (Exception unused) {
            Log.e("IFJobService", "Exception in NotificationService onStartJob");
            return false;
        }
    }

    @Override // android.app.Service
    public void onDestroy() {
        ((JobScheduler) getSystemService("jobscheduler")).cancelAll();
        super.onDestroy();
    }
}
