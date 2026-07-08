package org.slf4j.impl;

import org.slf4j.helpers.NOPMDCAdapter;
import org.slf4j.spi.MDCAdapter;

/* JADX INFO: loaded from: classes7.dex */
public class StaticMDCBinder {
    public static final StaticMDCBinder SINGLETON = new StaticMDCBinder();
    static /* synthetic */ Class class$org$slf4j$helpers$NOPMDCAdapter;

    private StaticMDCBinder() {
    }

    public MDCAdapter getMDCA() {
        return new NOPMDCAdapter();
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }

    public String getMDCAdapterClassStr() {
        Class clsClass$ = class$org$slf4j$helpers$NOPMDCAdapter;
        if (clsClass$ == null) {
            clsClass$ = class$("org.slf4j.helpers.NOPMDCAdapter");
            class$org$slf4j$helpers$NOPMDCAdapter = clsClass$;
        }
        return clsClass$.getName();
    }
}
