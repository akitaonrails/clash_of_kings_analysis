package org.jdom;

import com.amazonaws.services.s3.model.InstructionFileId;

/* JADX INFO: loaded from: classes7.dex */
public class IllegalTargetException extends IllegalArgumentException {
    private static final String CVS_ID = "@(#) $RCSfile: IllegalTargetException.java,v $ $Revision: 1.15 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";

    IllegalTargetException(String str, String str2) {
        super(new StringBuffer("The target \"").append(str).append("\" is not legal for JDOM/XML Processing Instructions: ").append(str2).append(InstructionFileId.DOT).toString());
    }

    public IllegalTargetException(String str) {
        super(str);
    }
}
