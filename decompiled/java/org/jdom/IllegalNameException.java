package org.jdom;

import com.amazonaws.services.s3.model.InstructionFileId;

/* JADX INFO: loaded from: classes7.dex */
public class IllegalNameException extends IllegalArgumentException {
    private static final String CVS_ID = "@(#) $RCSfile: IllegalNameException.java,v $ $Revision: 1.14 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";

    IllegalNameException(String str, String str2, String str3) {
        super(new StringBuffer("The name \"").append(str).append("\" is not legal for JDOM/XML ").append(str2).append("s: ").append(str3).append(InstructionFileId.DOT).toString());
    }

    IllegalNameException(String str, String str2) {
        super(new StringBuffer("The name \"").append(str).append("\" is not legal for JDOM/XML ").append(str2).append("s.").toString());
    }

    public IllegalNameException(String str) {
        super(str);
    }
}
