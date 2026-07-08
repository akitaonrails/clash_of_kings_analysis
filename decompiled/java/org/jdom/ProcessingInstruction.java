package org.jdom;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import kotlin.text.Typography;
import org.jdom.output.XMLOutputter;

/* JADX INFO: loaded from: classes7.dex */
public class ProcessingInstruction extends Content {
    private static final String CVS_ID = "@(#) $RCSfile: ProcessingInstruction.java,v $ $Revision: 1.47 $ $Date: 2007/11/10 05:28:59 $ $Name: jdom_1_1 $";
    protected Map mapData;
    protected String rawData;
    protected String target;

    protected ProcessingInstruction() {
    }

    public ProcessingInstruction(String str, Map map) {
        setTarget(str);
        setData(map);
    }

    public ProcessingInstruction(String str, String str2) {
        setTarget(str);
        setData(str2);
    }

    public ProcessingInstruction setTarget(String str) {
        String strCheckProcessingInstructionTarget = Verifier.checkProcessingInstructionTarget(str);
        if (strCheckProcessingInstructionTarget != null) {
            throw new IllegalTargetException(str, strCheckProcessingInstructionTarget);
        }
        this.target = str;
        return this;
    }

    @Override // org.jdom.Content
    public String getValue() {
        return this.rawData;
    }

    public String getTarget() {
        return this.target;
    }

    public String getData() {
        return this.rawData;
    }

    public List getPseudoAttributeNames() {
        Set setEntrySet = this.mapData.entrySet();
        ArrayList arrayList = new ArrayList();
        Iterator it = setEntrySet.iterator();
        while (it.hasNext()) {
            String string = it.next().toString();
            arrayList.add(string.substring(0, string.indexOf("=")));
        }
        return arrayList;
    }

    public ProcessingInstruction setData(String str) {
        String strCheckProcessingInstructionData = Verifier.checkProcessingInstructionData(str);
        if (strCheckProcessingInstructionData != null) {
            throw new IllegalDataException(str, strCheckProcessingInstructionData);
        }
        this.rawData = str;
        this.mapData = parseData(str);
        return this;
    }

    public ProcessingInstruction setData(Map map) {
        String string = toString(map);
        String strCheckProcessingInstructionData = Verifier.checkProcessingInstructionData(string);
        if (strCheckProcessingInstructionData != null) {
            throw new IllegalDataException(string, strCheckProcessingInstructionData);
        }
        this.rawData = string;
        this.mapData = map;
        return this;
    }

    public String getPseudoAttributeValue(String str) {
        return (String) this.mapData.get(str);
    }

    public ProcessingInstruction setPseudoAttribute(String str, String str2) {
        String strCheckProcessingInstructionData = Verifier.checkProcessingInstructionData(str);
        if (strCheckProcessingInstructionData != null) {
            throw new IllegalDataException(str, strCheckProcessingInstructionData);
        }
        String strCheckProcessingInstructionData2 = Verifier.checkProcessingInstructionData(str2);
        if (strCheckProcessingInstructionData2 != null) {
            throw new IllegalDataException(str2, strCheckProcessingInstructionData2);
        }
        this.mapData.put(str, str2);
        this.rawData = toString(this.mapData);
        return this;
    }

    public boolean removePseudoAttribute(String str) {
        if (this.mapData.remove(str) == null) {
            return false;
        }
        this.rawData = toString(this.mapData);
        return true;
    }

    private String toString(Map map) {
        StringBuffer stringBuffer = new StringBuffer();
        for (String str : map.keySet()) {
            stringBuffer.append(str).append("=\"").append((String) map.get(str)).append("\" ");
        }
        if (stringBuffer.length() > 0) {
            stringBuffer.setLength(stringBuffer.length() - 1);
        }
        return stringBuffer.toString();
    }

    /* JADX WARN: Code restructure failed: missing block: B:22:0x0068, code lost:
    
        r10 = r10.substring(r5);
     */
    /* JADX WARN: Code restructure failed: missing block: B:23:0x0070, code lost:
    
        if (r2.length() <= 0) goto L32;
     */
    /* JADX WARN: Code restructure failed: missing block: B:24:0x0072, code lost:
    
        if (r1 == null) goto L33;
     */
    /* JADX WARN: Code restructure failed: missing block: B:25:0x0074, code lost:
    
        r0.put(r2, r1);
     */
    /*
        Code decompiled incorrectly, please refer to instructions dump.
        To view partially-correct add '--show-bad-code' argument
    */
    private java.util.Map parseData(java.lang.String r10) {
        /*
            r9 = this;
            java.util.HashMap r0 = new java.util.HashMap
            r0.<init>()
            java.lang.String r10 = r10.trim()
        L9:
            java.lang.String r1 = r10.trim()
            java.lang.String r2 = ""
            boolean r1 = r1.equals(r2)
            if (r1 != 0) goto L78
            r1 = 0
            char r3 = r10.charAt(r1)
            r4 = 1
            r5 = 1
            r6 = 0
        L1d:
            int r7 = r10.length()
            if (r5 >= r7) goto L67
            char r7 = r10.charAt(r5)
            r8 = 61
            if (r7 != r8) goto L56
            java.lang.String r2 = r10.substring(r6, r5)
            java.lang.String r2 = r2.trim()
            int r3 = r5 + 1
            java.lang.String r3 = r10.substring(r3)
            int[] r3 = extractQuotedString(r3)
            if (r3 != 0) goto L45
            java.util.HashMap r10 = new java.util.HashMap
            r10.<init>()
            return r10
        L45:
            r1 = r3[r1]
            int r1 = r1 + r5
            int r1 = r1 + r4
            r6 = r3[r4]
            int r6 = r6 + r5
            int r6 = r6 + r4
            java.lang.String r1 = r10.substring(r1, r6)
            r3 = r3[r4]
            int r3 = r3 + r4
            int r5 = r5 + r3
            goto L68
        L56:
            boolean r3 = java.lang.Character.isWhitespace(r3)
            if (r3 == 0) goto L63
            boolean r3 = java.lang.Character.isWhitespace(r7)
            if (r3 != 0) goto L63
            r6 = r5
        L63:
            int r5 = r5 + 1
            r3 = r7
            goto L1d
        L67:
            r1 = r2
        L68:
            java.lang.String r10 = r10.substring(r5)
            int r3 = r2.length()
            if (r3 <= 0) goto L9
            if (r1 == 0) goto L9
            r0.put(r2, r1)
            goto L9
        L78:
            return r0
        */
        throw new UnsupportedOperationException("Method not decompiled: org.jdom.ProcessingInstruction.parseData(java.lang.String):java.util.Map");
    }

    private static int[] extractQuotedString(String str) {
        boolean z = false;
        int i = 0;
        char c = Typography.quote;
        for (int i2 = 0; i2 < str.length(); i2++) {
            char cCharAt = str.charAt(i2);
            if (cCharAt == '\"' || cCharAt == '\'') {
                if (!z) {
                    i = i2 + 1;
                    c = cCharAt;
                    z = true;
                } else if (c == cCharAt) {
                    return new int[]{i, i2};
                }
            }
        }
        return null;
    }

    public String toString() {
        return new StringBuffer("[ProcessingInstruction: ").append(new XMLOutputter().outputString(this)).append("]").toString();
    }

    @Override // org.jdom.Content, org.jdom.Parent
    public Object clone() {
        ProcessingInstruction processingInstruction = (ProcessingInstruction) super.clone();
        if (this.mapData != null) {
            processingInstruction.mapData = parseData(this.rawData);
        }
        return processingInstruction;
    }
}
