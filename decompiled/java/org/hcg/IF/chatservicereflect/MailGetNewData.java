package org.hcg.IF.chatservicereflect;

import com.elex.chatservice.model.mail.MailData;
import java.util.List;

/* JADX INFO: loaded from: classes7.dex */
public class MailGetNewData {
    private String errorCode;
    private String firstSeqId;
    private String id;
    private String lastSeqId;
    private String lastUid;
    private boolean more;
    private List<MailData> msg;

    public String getFirstSeqId() {
        return this.firstSeqId;
    }

    public void setFirstSeqId(String str) {
        this.firstSeqId = str;
    }

    public String getId() {
        return this.id;
    }

    public void setId(String str) {
        this.id = str;
    }

    public String getLastSeqId() {
        return this.lastSeqId;
    }

    public void setLastSeqId(String str) {
        this.lastSeqId = str;
    }

    public String getErrorCode() {
        return this.errorCode;
    }

    public void setErrorCode(String str) {
        this.errorCode = str;
    }

    public boolean isMore() {
        return this.more;
    }

    public void setMore(boolean z) {
        this.more = z;
    }

    public String getLastUid() {
        return this.lastUid;
    }

    public void setLastUid(String str) {
        this.lastUid = str;
    }

    public List<MailData> getMsg() {
        return this.msg;
    }

    public void setMsg(List<MailData> list) {
        this.msg = list;
    }

    public String toString() {
        return "errorCode:" + this.errorCode + "   more:" + this.more + "   lastUid:" + this.lastUid + "  msg:" + this.msg;
    }
}
