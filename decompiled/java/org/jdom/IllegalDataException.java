package org.jdom;

import com.amazonaws.services.s3.model.InstructionFileId;

/* JADX INFO: loaded from: classes7.dex */
public class IllegalDataException extends IllegalArgumentException {
    private static final String CVS_ID = "@(#) $RCSfile: IllegalDataException.java,v $ $Revision: 1.14 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";

    IllegalDataException(String str, String str2, String str3) {
        super(new StringBuffer("The data \"").append(str).append("\" is not legal for a JDOM ").append(str2).append(": ").append(str3).append(InstructionFileId.DOT).toString());
    }

    IllegalDataException(String str, String str2) {
        super(new StringBuffer("The data \"").append(str).append("\" is not legal for a JDOM ").append(str2).append(InstructionFileId.DOT).toString());
    }

    public IllegalDataException(String str) {
        super(str);
    }
}
