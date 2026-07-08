package com.clash.of.utils;

/* JADX INFO: loaded from: classes.dex */
public class BiUtils {
    public static boolean isModuleLoaded(ModuleName moduleName) {
        if (moduleName == ModuleName.APPMETRICA) {
            try {
                Class.forName("com.elex.amsdk.AMHelper");
                return true;
            } catch (ClassNotFoundException unused) {
                return false;
            }
        }
        if (moduleName == ModuleName.APPSFLYER) {
            try {
                Class.forName("com.elex.afsdk.AFHelper");
                return true;
            } catch (ClassNotFoundException unused2) {
            }
        }
        return false;
    }
}
