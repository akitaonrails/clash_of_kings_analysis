package org.jdom;

/* JADX INFO: loaded from: classes7.dex */
public class CDATA extends Text {
    private static final String CVS_ID = "@(#) $RCSfile: CDATA.java,v $ $Revision: 1.32 $ $Date: 2007/11/10 05:28:58 $ $Name: jdom_1_1 $";

    protected CDATA() {
    }

    public CDATA(String str) {
        setText(str);
    }

    @Override // org.jdom.Text
    public Text setText(String str) {
        if (str == null || "".equals(str)) {
            this.value = "";
            return this;
        }
        String strCheckCDATASection = Verifier.checkCDATASection(str);
        if (strCheckCDATASection != null) {
            throw new IllegalDataException(str, "CDATA section", strCheckCDATASection);
        }
        this.value = str;
        return this;
    }

    @Override // org.jdom.Text
    public void append(String str) {
        if (str == null || "".equals(str)) {
            return;
        }
        String string = this.value == "" ? str : new StringBuffer().append(this.value).append(str).toString();
        String strCheckCDATASection = Verifier.checkCDATASection(string);
        if (strCheckCDATASection != null) {
            throw new IllegalDataException(str, "CDATA section", strCheckCDATASection);
        }
        this.value = string;
    }

    @Override // org.jdom.Text
    public void append(Text text) {
        if (text == null) {
            return;
        }
        append(text.getText());
    }

    @Override // org.jdom.Text
    public String toString() {
        return new StringBuffer(64).append("[CDATA: ").append(getText()).append("]").toString();
    }
}
