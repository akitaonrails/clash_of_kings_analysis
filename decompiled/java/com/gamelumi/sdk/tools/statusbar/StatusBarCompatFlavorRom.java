package com.gamelumi.sdk.tools.statusbar;

import android.os.Build;
import android.view.Window;
import android.view.WindowManager;
import java.lang.reflect.Field;

/* JADX INFO: loaded from: classes3.dex */
class StatusBarCompatFlavorRom {
    private static final ILightStatusBar IMPL;

    interface ILightStatusBar {
        void setLightStatusBar(Window window, boolean z);
    }

    StatusBarCompatFlavorRom() {
    }

    static {
        if (MIUILightStatusBarImpl.isMe()) {
            IMPL = new MIUILightStatusBarImpl();
        } else if (MeizuLightStatusBarImpl.isMe()) {
            IMPL = new MeizuLightStatusBarImpl();
        } else {
            IMPL = new ILightStatusBar() { // from class: com.gamelumi.sdk.tools.statusbar.StatusBarCompatFlavorRom.1
                @Override // com.gamelumi.sdk.tools.statusbar.StatusBarCompatFlavorRom.ILightStatusBar
                public void setLightStatusBar(Window window, boolean z) {
                }
            };
        }
    }

    static void setLightStatusBar(Window window, boolean z) {
        IMPL.setLightStatusBar(window, z);
    }

    private static class MIUILightStatusBarImpl implements ILightStatusBar {
        private MIUILightStatusBarImpl() {
        }

        static boolean isMe() {
            return "Xiaomi".equals(Build.MANUFACTURER);
        }

        @Override // com.gamelumi.sdk.tools.statusbar.StatusBarCompatFlavorRom.ILightStatusBar
        public void setLightStatusBar(Window window, boolean z) {
            Class<?> cls = window.getClass();
            try {
                Class<?> cls2 = Class.forName("android.view.MiuiWindowManager$LayoutParams");
                int i = cls2.getField("EXTRA_FLAG_STATUS_BAR_DARK_MODE").getInt(cls2);
                Class<?> cls3 = Integer.TYPE;
                cls.getMethod("setExtraFlags", cls3, cls3).invoke(window, Integer.valueOf(z ? i : 0), Integer.valueOf(i));
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private static class MeizuLightStatusBarImpl implements ILightStatusBar {
        private MeizuLightStatusBarImpl() {
        }

        static boolean isMe() {
            try {
                return Build.class.getMethod("hasSmartBar", null) != null;
            } catch (NoSuchMethodException e) {
                e.printStackTrace();
                return false;
            }
        }

        @Override // com.gamelumi.sdk.tools.statusbar.StatusBarCompatFlavorRom.ILightStatusBar
        public void setLightStatusBar(Window window, boolean z) {
            WindowManager.LayoutParams attributes = window.getAttributes();
            try {
                Field declaredField = WindowManager.LayoutParams.class.getDeclaredField("MEIZU_FLAG_DARK_STATUS_BAR_ICON");
                Field declaredField2 = WindowManager.LayoutParams.class.getDeclaredField("meizuFlags");
                declaredField.setAccessible(true);
                declaredField2.setAccessible(true);
                int i = declaredField.getInt(null);
                int i2 = declaredField2.getInt(attributes);
                declaredField2.setInt(attributes, z ? i2 | i : (~i) & i2);
                window.setAttributes(attributes);
                declaredField.setAccessible(false);
                declaredField2.setAccessible(false);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
