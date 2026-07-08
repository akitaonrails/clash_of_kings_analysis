package org.hcg.IF.permission;

import android.app.Activity;
import android.os.Build;
import android.view.View;
import androidx.core.app.ActivityCompat;
import com.elex.chatservice.model.LanguageManager;
import com.elex.chatservice.util.LogUtil;
import com.elex.chatservice.util.SharePreferenceUtil;
import java.util.Arrays;
import java.util.List;
import org.apache.commons.lang3.StringUtils;

/* JADX INFO: loaded from: classes7.dex */
public class PermissionSupervisor {
    private static final String LANG_EXPLAIN_LORD_PORTRAIT = "2100018";
    private static final String LANG_EXPLAIN_READ_PHONE_STATE = "9711195";
    private static final String LANG_EXPLAIN_READ_WRITE_STORAGE = "2100013";
    private static final String LANG_INFO_LORD_PORTRAIT = "2100017";
    private static final String LANG_INFO_READ_PHONE_STATE = "9711194";
    private static final String LANG_INFO_READ_WRITE_STORAGE = "132133";
    private static final String LANG_MANUAL_LORD_PORTRAIT = "2100019";
    private static final String LANG_MANUAL_READ_PHONE_STATE = "9711196";
    private static final String LANG_MANUAL_READ_WRITE_STORAGE = "132497";
    private static final String[] PERMISSIONS_LORD_PORTRAIT = {"android.permission.CAMERA", "android.permission.WRITE_EXTERNAL_STORAGE"};
    private static final String[] PERMISSIONS_READ_PHONE_STATE = {"android.permission.READ_PHONE_STATE", "android.permission.READ_EXTERNAL_STORAGE", "android.permission.WRITE_EXTERNAL_STORAGE"};
    private static final String[] PERMISSIONS_READ_WRITE_STORAGE = {"android.permission.READ_EXTERNAL_STORAGE", "android.permission.WRITE_EXTERNAL_STORAGE"};
    private static final String REQUESTED_SP_KEY_LORD_PORTRAIT = "PERMISSIONS_LORD_PORTRAIT_REQUESTED";
    private static final String REQUESTED_SP_KEY_READ_PHONE_STATE = "PERMISSIONS_READ_PHONE_STATE_REQUESTED";
    private static final String REQUESTED_SP_KEY_READ_WRITE_STORAGE = "PERMISSIONS_READ_WRITE_STORAGE_REQUESTED";
    private static final int REQUEST_CODE_LORD_PORTRAIT = 4103;
    private static final int REQUEST_CODE_READ_PHONE_STATE = 4103;
    private static final int REQUEST_CODE_READ_WRITE_STORAGE = 4103;
    private static PermissionSupervisor instance;
    private Activity mainActivity = null;
    private PermissionBase permissionBase = null;

    public static PermissionSupervisor getInstance() {
        if (instance == null) {
            instance = new PermissionSupervisor();
        }
        return instance;
    }

    public abstract class PermissionBase {
        protected Activity dialogParent;
        protected String langExplain;
        protected String langInfo;
        protected String langManual;
        protected String[] permissions;
        protected int requestCode;
        protected String requestedSharePreferenceKey;
        protected boolean couldCancel = true;
        protected PermissionRequestListener listener = null;

        public PermissionBase() {
        }

        protected boolean shouldShowRequestPermissionRationale() {
            for (String str : this.permissions) {
                if (ActivityCompat.shouldShowRequestPermissionRationale(PermissionSupervisor.this.mainActivity, str)) {
                    return true;
                }
            }
            return false;
        }

        protected void showInfoDialog() {
            PermissionHelper.showPermissionDialog(this.dialogParent, LanguageManager.getLangByKey(this.langInfo), this.langInfo, true, null, this.couldCancel, false);
        }

        protected void showExplainDialog() {
            PermissionHelper.showPermissionDialog(this.dialogParent, LanguageManager.getLangByKey(this.langExplain), this.langExplain, true, new View.OnClickListener() { // from class: org.hcg.IF.permission.PermissionSupervisor.PermissionBase.1
                @Override // android.view.View.OnClickListener
                public void onClick(View view) {
                    PermissionBase.this.onRequestOver();
                }
            }, this.couldCancel, false);
        }

        protected void showManualDialog() {
            PermissionHelper.showPermissionDialog(this.dialogParent, LanguageManager.getLangByKey(this.langManual), this.langManual, false, null, this.couldCancel, false);
        }

        protected void showManualDialogAndJump(View.OnClickListener onClickListener) {
            PermissionHelper.showPermissionDialog(this.dialogParent, LanguageManager.getLangByKey(this.langManual), this.langManual, false, onClickListener, true, true);
        }

        protected void actualGetPermissions() {
            SharePreferenceUtil.setPreferenceBoolean(PermissionSupervisor.this.mainActivity.getApplicationContext(), this.requestedSharePreferenceKey, true);
            ActivityCompat.requestPermissions(this.dialogParent, this.permissions, this.requestCode);
        }

        public void onRequestOver() {
            PermissionSupervisor.this.permissionBase = null;
        }

        public void onRequestDenied() {
            PermissionRequestListener permissionRequestListener = this.listener;
            if (permissionRequestListener != null) {
                permissionRequestListener.onRequestDenied();
            }
        }

        public void onRequestDeniedAndNeverAskAgain() {
            PermissionSupervisor.this.permissionBase = null;
            PermissionRequestListener permissionRequestListener = this.listener;
            if (permissionRequestListener != null) {
                permissionRequestListener.onRequestDeniedAndNeverAskAgain();
            }
        }

        public void onRequestSucess() {
            PermissionSupervisor.this.permissionBase = null;
            PermissionRequestListener permissionRequestListener = this.listener;
            if (permissionRequestListener != null) {
                permissionRequestListener.onRequestSucess();
            }
        }

        public boolean getCouldCancel() {
            return this.couldCancel;
        }
    }

    public void setMainActivity(Activity activity) {
        this.mainActivity = activity;
    }

    public void requestPermission(PermissionBase permissionBase, boolean z) {
        if (this.permissionBase != null) {
            LogUtil.trackMessage("permissionBase is not null in requestPermission()");
        }
        this.permissionBase = permissionBase;
        if (permissionBase.dialogParent == null) {
            LogUtil.trackMessage("dialogParent is null in requestPermission()");
            return;
        }
        if (this.permissionBase.shouldShowRequestPermissionRationale()) {
            this.permissionBase.showInfoDialog();
            return;
        }
        if (!SharePreferenceUtil.getSharePreferenceBoolean(this.mainActivity.getApplicationContext(), this.permissionBase.requestedSharePreferenceKey, false)) {
            this.permissionBase.showInfoDialog();
        } else {
            if (this.permissionBase.getCouldCancel()) {
                if (z) {
                    this.permissionBase.showManualDialog();
                }
                this.permissionBase.onRequestOver();
                return;
            }
            this.permissionBase.showManualDialogAndJump(new View.OnClickListener() { // from class: org.hcg.IF.permission.PermissionSupervisor$$ExternalSyntheticLambda1
                @Override // android.view.View.OnClickListener
                public final void onClick(View view) {
                    this.f$0.m2556xcf9daf86(view);
                }
            });
        }
    }

    /* JADX INFO: renamed from: lambda$requestPermission$0$org-hcg-IF-permission-PermissionSupervisor, reason: not valid java name */
    /* synthetic */ void m2556xcf9daf86(View view) {
        this.permissionBase.onRequestDeniedAndNeverAskAgain();
    }

    public void onInfoDialogConfirm(String str) {
        PermissionBase permissionBase;
        if (StringUtils.isEmpty(str) || (permissionBase = this.permissionBase) == null) {
            return;
        }
        if (str.equals(permissionBase.langInfo) || str.equals(this.permissionBase.langExplain)) {
            this.permissionBase.actualGetPermissions();
        }
    }

    public void onRequestPermissionsResult(int i, String[] strArr, int[] iArr) {
        PermissionBase permissionBase = this.permissionBase;
        if (permissionBase == null) {
            LogUtil.trackMessage("permissionBase is null in onRequestPermissionsResult()");
            return;
        }
        try {
            if (i == permissionBase.requestCode) {
                if (iArr.length > 0 && iArr[0] == 0) {
                    this.permissionBase.onRequestSucess();
                    return;
                }
                if (!this.permissionBase.shouldShowRequestPermissionRationale()) {
                    PermissionBase permissionBase2 = this.permissionBase;
                    if (permissionBase2 != null) {
                        if (permissionBase2.getCouldCancel()) {
                            this.permissionBase.showManualDialog();
                            this.permissionBase.onRequestOver();
                        } else {
                            this.permissionBase.showManualDialogAndJump(new View.OnClickListener() { // from class: org.hcg.IF.permission.PermissionSupervisor$$ExternalSyntheticLambda0
                                @Override // android.view.View.OnClickListener
                                public final void onClick(View view) {
                                    this.f$0.m2555x3de29138(view);
                                }
                            });
                        }
                        this.permissionBase.onRequestDeniedAndNeverAskAgain();
                        return;
                    }
                    LogUtil.trackMessage("permissionBase is null in onRequestPermissionsResult() shouldShowRequestPermissionRationale");
                    return;
                }
                this.permissionBase.onRequestDenied();
                this.permissionBase.showExplainDialog();
            }
        } catch (Exception unused) {
        }
    }

    /* JADX INFO: renamed from: lambda$onRequestPermissionsResult$1$org-hcg-IF-permission-PermissionSupervisor, reason: not valid java name */
    /* synthetic */ void m2555x3de29138(View view) {
        this.permissionBase.onRequestDeniedAndNeverAskAgain();
    }

    public boolean isPermissionsAvaiable(String[] strArr) {
        if (this.mainActivity == null) {
            return true;
        }
        List listAsList = Arrays.asList(strArr);
        if (Build.VERSION.SDK_INT >= 33 && !listAsList.contains("android.permission.READ_PHONE_STATE")) {
            return true;
        }
        for (String str : strArr) {
            if (((!"android.permission.READ_EXTERNAL_STORAGE".equals(str) && !"android.permission.WRITE_EXTERNAL_STORAGE".equals(str)) || Build.VERSION.SDK_INT < 33) && ActivityCompat.checkSelfPermission(this.mainActivity, str) != 0) {
                return false;
            }
        }
        return true;
    }

    public class LordPortraitPermission extends PermissionBase {
        public LordPortraitPermission(Activity activity, PermissionRequestListener permissionRequestListener) {
            super();
            this.requestCode = 4103;
            this.permissions = PermissionSupervisor.PERMISSIONS_LORD_PORTRAIT;
            this.requestedSharePreferenceKey = PermissionSupervisor.REQUESTED_SP_KEY_LORD_PORTRAIT;
            this.langInfo = "2100017";
            this.langExplain = "2100018";
            this.langManual = "2100019";
            this.dialogParent = activity;
            this.listener = permissionRequestListener;
        }

        @Override // org.hcg.IF.permission.PermissionSupervisor.PermissionBase
        public void onRequestSucess() {
            super.onRequestSucess();
        }
    }

    public boolean checkLordPortraitPermissions(Activity activity, PermissionRequestListener permissionRequestListener) {
        new LordPortraitPermission(activity, permissionRequestListener).onRequestSucess();
        return true;
    }

    public class ReadPhoneStatePermission extends PermissionBase {
        public ReadPhoneStatePermission(Activity activity, PermissionRequestListener permissionRequestListener) {
            super();
            this.requestCode = 4103;
            this.permissions = PermissionSupervisor.PERMISSIONS_READ_PHONE_STATE;
            this.requestedSharePreferenceKey = PermissionSupervisor.REQUESTED_SP_KEY_READ_PHONE_STATE;
            this.langInfo = PermissionSupervisor.LANG_INFO_READ_PHONE_STATE;
            this.langExplain = PermissionSupervisor.LANG_EXPLAIN_READ_PHONE_STATE;
            this.langManual = PermissionSupervisor.LANG_MANUAL_READ_PHONE_STATE;
            this.dialogParent = activity;
            this.listener = permissionRequestListener;
            this.couldCancel = false;
        }
    }

    public boolean checkReadPhoneStatePermissions(Activity activity, PermissionRequestListener permissionRequestListener) {
        if (isPermissionsAvaiable(PERMISSIONS_READ_PHONE_STATE)) {
            return true;
        }
        requestPermission(new ReadPhoneStatePermission(activity, permissionRequestListener), true);
        return false;
    }

    public class ReadWriteStoragePermission extends PermissionBase {
        public ReadWriteStoragePermission(Activity activity, PermissionRequestListener permissionRequestListener) {
            super();
            this.requestCode = 4103;
            this.permissions = PermissionSupervisor.PERMISSIONS_READ_WRITE_STORAGE;
            this.requestedSharePreferenceKey = PermissionSupervisor.REQUESTED_SP_KEY_READ_WRITE_STORAGE;
            this.langInfo = "132133";
            this.langExplain = "2100013";
            this.langManual = "132497";
            this.dialogParent = activity;
            this.listener = permissionRequestListener;
            this.couldCancel = false;
        }
    }

    public boolean checkReadWriteStoragePermissions(Activity activity, PermissionRequestListener permissionRequestListener) {
        if (isPermissionsAvaiable(PERMISSIONS_READ_WRITE_STORAGE)) {
            return true;
        }
        ReadWriteStoragePermission readWriteStoragePermission = new ReadWriteStoragePermission(activity, permissionRequestListener);
        readWriteStoragePermission.couldCancel = false;
        requestPermission(readWriteStoragePermission, true);
        return false;
    }
}
