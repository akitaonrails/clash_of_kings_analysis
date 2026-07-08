package com.sobot.web.model;

import java.io.Serializable;

/* JADX INFO: loaded from: classes5.dex */
public class SobotWebConfig implements Serializable {
    public boolean isShowNav = true;
    public int navBgColor = -15108398;
    public int navTextColor = -1;
    public boolean isShowBottomBar = true;
    public int bottomBarBgColor = -657931;
    public int bottomBarTextColor = -13421773;

    public SobotWebConfig setShowNav(boolean z) {
        this.isShowNav = z;
        return this;
    }

    public SobotWebConfig setNavBgColor(int i) {
        this.navBgColor = i;
        return this;
    }

    public SobotWebConfig setNavTextColor(int i) {
        this.navTextColor = i;
        return this;
    }

    public SobotWebConfig setShowBottomBar(boolean z) {
        this.isShowBottomBar = z;
        return this;
    }

    public SobotWebConfig setBottomBarBgColor(int i) {
        this.bottomBarBgColor = i;
        return this;
    }

    public SobotWebConfig setBottomBarTextColor(int i) {
        this.bottomBarTextColor = i;
        return this;
    }
}
