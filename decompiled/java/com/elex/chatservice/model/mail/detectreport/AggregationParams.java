package com.elex.chatservice.model.mail.detectreport;

import java.util.List;

/* JADX INFO: loaded from: classes3.dex */
public class AggregationParams {
    private int bLevel;
    private List<AggregationUserParams> members;
    private AggregationUserParams originator;
    private int total;

    public int getbLevel() {
        return this.bLevel;
    }

    public void setbLevel(int i) {
        this.bLevel = i;
    }

    public int getTotal() {
        return this.total;
    }

    public void setTotal(int i) {
        this.total = i;
    }

    public AggregationUserParams getOriginator() {
        return this.originator;
    }

    public void setOriginator(AggregationUserParams aggregationUserParams) {
        this.originator = aggregationUserParams;
    }

    public List<AggregationUserParams> getMembers() {
        return this.members;
    }

    public void setMembers(List<AggregationUserParams> list) {
        this.members = list;
    }
}
