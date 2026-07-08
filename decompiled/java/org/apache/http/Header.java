package org.apache.http;

/* JADX INFO: loaded from: classes7.dex */
public interface Header {
    HeaderElement[] getElements() throws ParseException;

    String getName();

    String getValue();
}
