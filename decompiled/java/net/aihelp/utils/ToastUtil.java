package net.aihelp.utils;

import android.R;
import android.app.Activity;
import android.content.Context;
import android.graphics.Color;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;
import android.widget.Toast;
import java.util.WeakHashMap;
import net.aihelp.common.Const;
import net.aihelp.config.AIHelpContext;
import net.aihelp.ui.widget.snackbar.Snackbar;

/* JADX INFO: loaded from: classes6.dex */
public enum ToastUtil {
    INSTANCE;

    private Snackbar snackbar;
    private Toast toast;
    private final WeakHashMap<View, Snackbar> viewToSnackBarMapping = new WeakHashMap<>();

    ToastUtil() {
    }

    public void makeRawToast(Context context, String str, boolean z) {
        try {
            Toast toast = this.toast;
            if (toast != null) {
                toast.setText(str);
            } else {
                this.toast = Toast.makeText(context.getApplicationContext(), str, 0);
            }
            if (z) {
                if (Const.IS_SDK_SHOWING) {
                    this.toast.show();
                    return;
                }
                return;
            }
            this.toast.show();
        } catch (Exception unused) {
        }
    }

    public void makeRawToast(Context context, String str) {
        makeRawToast(context, str, true);
    }

    public void makeText(Context context, String str, boolean z, boolean z2) {
        try {
            View viewInflate = LayoutInflater.from(context).inflate(ResResolver.getLayoutId("aihelp_toast_center_view"), (ViewGroup) null);
            TextView textView = (TextView) viewInflate.findViewById(ResResolver.getViewId("aihelp_toast_txt"));
            textView.setText(str);
            if (this.toast != null) {
                textView.setText(str);
            } else {
                this.toast = Toast.makeText(context.getApplicationContext(), str, z ? 1 : 0);
            }
            this.toast.setView(viewInflate);
            this.toast.setGravity(17, 0, 0);
            if (z2) {
                if (Const.IS_SDK_SHOWING) {
                    this.toast.show();
                    return;
                }
                return;
            }
            this.toast.show();
        } catch (Exception unused) {
        }
    }

    public void makeText(Context context, String str, boolean z) {
        makeText(context, str, z, true);
    }

    public void showSnackBar(View view, String str, boolean z) {
        if (str != null) {
            try {
                if (str.length() != 0) {
                    int i = 0;
                    if (view != null) {
                        if (!z) {
                            i = -1;
                        }
                        Snackbar snackbarMake = Snackbar.make(view, str, i);
                        this.snackbar = snackbarMake;
                        snackbarMake.show();
                        this.viewToSnackBarMapping.put(view, this.snackbar);
                    } else {
                        makeText(AIHelpContext.getInstance().getContext(), str, false);
                    }
                }
            } catch (Exception unused) {
            }
        }
    }

    public void hideSnackBar(View view) {
        if (view != null) {
            try {
                Snackbar snackbar = this.viewToSnackBarMapping.get(view);
                if (snackbar != null && snackbar.isShown()) {
                    snackbar.dismiss();
                }
                this.viewToSnackBarMapping.remove(view);
            } catch (Exception unused) {
            }
        }
    }

    public void showSnackBar(Activity activity, String str, boolean z) {
        try {
            Snackbar snackbar = this.snackbar;
            if ((snackbar != null && snackbar.isShown()) || str == null || str.length() == 0) {
                return;
            }
            Snackbar snackbarMake = Snackbar.make(activity.getWindow().getDecorView().findViewById(R.id.content), str, z ? 0 : -1);
            View view = snackbarMake.getView();
            view.setBackgroundColor(-1);
            ((TextView) view.findViewById(ResResolver.getViewId("snackbar_text"))).setTextColor(Color.parseColor("#5C7EFF"));
            snackbarMake.setActionTextColor(Color.parseColor("#5C7EFF"));
            snackbarMake.show();
        } catch (Exception unused) {
        }
    }

    public void showSnackBar(Activity activity, String str, String str2, View.OnClickListener onClickListener) {
        if (str != null) {
            try {
                if (str.length() != 0) {
                    Snackbar action = Snackbar.make(activity.getWindow().getDecorView().findViewById(R.id.content), str, 0).setAction(str2, onClickListener);
                    this.snackbar = action;
                    View view = action.getView();
                    view.setBackgroundColor(Color.parseColor("#EFF1F6"));
                    ((TextView) view.findViewById(ResResolver.getViewId("snackbar_text"))).setTextColor(Color.parseColor("#5C7EFF"));
                    this.snackbar.setActionTextColor(Color.parseColor("#5C7EFF"));
                    this.snackbar.show();
                }
            } catch (Exception unused) {
            }
        }
    }

    public void showRawSnackBar(Activity activity, String str, int i) {
        if (str != null) {
            try {
                if (str.length() != 0) {
                    if (activity != null) {
                        Snackbar.make(activity.getWindow().getDecorView().findViewById(R.id.content), str, i).show();
                    } else {
                        makeText(AIHelpContext.getInstance().getContext(), str, false);
                    }
                }
            } catch (Exception unused) {
            }
        }
    }

    public void showRawSnackBar(Activity activity, String str, String str2, int i, View.OnClickListener onClickListener) {
        if (str != null) {
            try {
                if (str.length() != 0) {
                    if (activity != null) {
                        Snackbar action = Snackbar.make(activity.getWindow().getDecorView().findViewById(R.id.content), str, i).setAction(str2, onClickListener);
                        if (action.getView().findViewById(ResResolver.getViewId("snackbar_text")) instanceof TextView) {
                            ((TextView) action.getView().findViewById(ResResolver.getViewId("snackbar_text"))).setMaxLines(4);
                        }
                        if (action.getView().findViewById(ResResolver.getViewId("snackbar_action")) instanceof TextView) {
                            ((TextView) action.getView().findViewById(ResResolver.getViewId("snackbar_action"))).setTextColor(Color.parseColor("#5C7EFF"));
                        }
                        action.show();
                        return;
                    }
                    makeText(AIHelpContext.getInstance().getContext(), str, false);
                }
            } catch (Exception unused) {
            }
        }
    }
}
