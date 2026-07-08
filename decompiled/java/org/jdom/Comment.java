package org.jdom;

import org.apache.http.cookie.ClientCookie;
import org.jdom.output.XMLOutputter;

/* JADX INFO: loaded from: classes7.dex */
public class Comment extends Content {
    private static final String CVS_ID = "@(#) $RCSfile: Comment.java,v $ $Revision: 1.33 $ $Date: 2007/11/10 05:28:58 $ $Name: jdom_1_1 $";
    protected String text;

    protected Comment() {
    }

    public Comment(String str) {
        setText(str);
    }

    @Override // org.jdom.Content
    public String getValue() {
        return this.text;
    }

    public String getText() {
        return this.text;
    }

    public Comment setText(String str) {
        String strCheckCommentData = Verifier.checkCommentData(str);
        if (strCheckCommentData != null) {
            throw new IllegalDataException(str, ClientCookie.COMMENT_ATTR, strCheckCommentData);
        }
        this.text = str;
        return this;
    }

    public String toString() {
        return new StringBuffer("[Comment: ").append(new XMLOutputter().outputString(this)).append("]").toString();
    }
}
