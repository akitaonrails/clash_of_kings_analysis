package org.jdom.input;

import org.jdom.Verifier;

/* JADX INFO: loaded from: classes7.dex */
class TextBuffer {
    private static final String CVS_ID = "@(#) $RCSfile: TextBuffer.java,v $ $Revision: 1.10 $ $Date: 2007/11/10 05:29:00 $ $Name: jdom_1_1 $";
    private char[] array = new char[4096];
    private int arraySize = 0;
    private String prefixString;

    TextBuffer() {
    }

    void append(char[] cArr, int i, int i2) {
        if (this.prefixString == null) {
            this.prefixString = new String(cArr, i, i2);
            return;
        }
        ensureCapacity(this.arraySize + i2);
        System.arraycopy(cArr, i, this.array, this.arraySize, i2);
        this.arraySize += i2;
    }

    int size() {
        String str = this.prefixString;
        if (str == null) {
            return 0;
        }
        return str.length() + this.arraySize;
    }

    void clear() {
        this.arraySize = 0;
        this.prefixString = null;
    }

    boolean isAllWhitespace() {
        String str = this.prefixString;
        if (str != null && str.length() != 0) {
            int length = this.prefixString.length();
            for (int i = 0; i < length; i++) {
                if (!Verifier.isXMLWhitespace(this.prefixString.charAt(i))) {
                    return false;
                }
            }
            for (int i2 = 0; i2 < this.arraySize; i2++) {
                if (!Verifier.isXMLWhitespace(this.array[i2])) {
                    return false;
                }
            }
        }
        return true;
    }

    public String toString() {
        String str = this.prefixString;
        if (str == null) {
            return "";
        }
        return this.arraySize == 0 ? str : new StringBuffer(str.length() + this.arraySize).append(this.prefixString).append(this.array, 0, this.arraySize).toString();
    }

    private void ensureCapacity(int i) {
        char[] cArr = this.array;
        int length = cArr.length;
        if (i > length) {
            int i2 = length;
            while (i > i2) {
                i2 += length / 2;
            }
            char[] cArr2 = new char[i2];
            this.array = cArr2;
            System.arraycopy(cArr, 0, cArr2, 0, this.arraySize);
        }
    }
}
