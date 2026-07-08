package org.jdom;

/* JADX INFO: loaded from: classes7.dex */
public class DataConversionException extends JDOMException {
    private static final String CVS_ID = "@(#) $RCSfile: DataConversionException.java,v $ $Revision: 1.14 $ $Date: 2007/11/10 05:28:58 $ $Name: jdom_1_1 $";

    public DataConversionException(String str, String str2) {
        super(new StringBuffer("The XML construct ").append(str).append(" could not be converted to a ").append(str2).toString());
    }
}
