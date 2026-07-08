package com.elex.chatservice.model;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class NearByUserInfo implements Comparable<NearByUserInfo> {
    private double distance;
    private List<ColorFragment> freshNewsColorFragmentList;
    private String freshNewsText;
    private long lastLoginTime;
    private int likeNum;
    private String uid;

    public int getLikeNum() {
        return this.likeNum;
    }

    public void setLikeNum(int i) {
        this.likeNum = i;
    }

    public NearByUserInfo(String str, double d, long j) {
        this.uid = str;
        this.distance = d;
        this.lastLoginTime = j;
    }

    public NearByUserInfo(String str, double d, long j, int i) {
        this(str, d, j);
        this.likeNum = i;
    }

    public String getFreshNewsText() {
        return this.freshNewsText;
    }

    public void setFreshNewsText(String str) {
        this.freshNewsText = str;
    }

    public List<ColorFragment> getFreshNewsColorFragmentList() {
        return this.freshNewsColorFragmentList;
    }

    public void setFreshNewsColorFragmentList(List<ColorFragment> list) {
        this.freshNewsColorFragmentList = list;
    }

    public NearByUserInfo(String str, double d, long j, String str2, List<ColorFragment> list) {
        this.uid = str;
        this.distance = d;
        this.lastLoginTime = j;
        this.freshNewsText = str2;
        this.freshNewsColorFragmentList = list;
    }

    public NearByUserInfo(String str, double d, long j, String str2, List<ColorFragment> list, int i) {
        this(str, d, j, str2, list);
        this.likeNum = i;
    }

    public String getUid() {
        return this.uid;
    }

    public void setUid(String str) {
        this.uid = str;
    }

    public double getDistance() {
        return this.distance;
    }

    public void setDistance(double d) {
        this.distance = d;
    }

    public long getLastLoginTime() {
        return this.lastLoginTime;
    }

    public void setLastLoginTime(long j) {
        this.lastLoginTime = j;
    }

    @Override // java.lang.Comparable
    public int compareTo(NearByUserInfo nearByUserInfo) {
        int i = this.likeNum;
        int i2 = nearByUserInfo.likeNum;
        if (i > i2) {
            return -1;
        }
        if (i < i2) {
            return 1;
        }
        double d = this.distance;
        double d2 = nearByUserInfo.distance;
        if (d > d2) {
            return 1;
        }
        return d < d2 ? -1 : 0;
    }
}
