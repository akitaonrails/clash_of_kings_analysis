package net.aihelp.data.model.cs.storyline;

/* JADX INFO: loaded from: classes6.dex */
public class BotBillEntity {
    private boolean isChecked = false;
    private String originJson;

    public BotBillEntity(String str) {
        this.originJson = str;
    }

    public boolean isChecked() {
        return this.isChecked;
    }

    public void setChecked(boolean z) {
        this.isChecked = z;
    }

    public String getOriginJson() {
        return this.originJson;
    }

    public void setOriginJson(String str) {
        this.originJson = str;
    }
}
