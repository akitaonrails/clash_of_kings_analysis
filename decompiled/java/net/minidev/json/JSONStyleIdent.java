package net.minidev.json;

import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.io.IOException;

/* JADX INFO: loaded from: classes6.dex */
public class JSONStyleIdent extends JSONStyle {
    int deep;
    char identChar;
    String newline;

    @Override // net.minidev.json.JSONStyle
    public void arrayObjectEnd(Appendable appendable) throws IOException {
    }

    @Override // net.minidev.json.JSONStyle
    public void arrayfirstObject(Appendable appendable) throws IOException {
    }

    @Override // net.minidev.json.JSONStyle
    public void objectElmStop(Appendable appendable) throws IOException {
    }

    @Override // net.minidev.json.JSONStyle
    public void objectFirstStart(Appendable appendable) throws IOException {
    }

    public JSONStyleIdent(int i) {
        super(i);
        this.identChar = ' ';
        this.newline = "\n";
        this.deep = 0;
    }

    public JSONStyleIdent() {
        this.identChar = ' ';
        this.newline = "\n";
        this.deep = 0;
    }

    private void ident(Appendable appendable) throws IOException {
        appendable.append(this.newline);
        for (int i = 0; i < this.deep; i++) {
            appendable.append(this.identChar);
        }
    }

    @Override // net.minidev.json.JSONStyle
    public void objectStart(Appendable appendable) throws IOException {
        appendable.append(DefaultObjectDumpFormatter.TOKEN_INDENT_OPEN);
        this.deep++;
        ident(appendable);
    }

    @Override // net.minidev.json.JSONStyle
    public void objectStop(Appendable appendable) throws IOException {
        this.deep--;
        ident(appendable);
        appendable.append(DefaultObjectDumpFormatter.TOKEN_INDENT_CLOSE);
    }

    @Override // net.minidev.json.JSONStyle
    public void objectNext(Appendable appendable) throws IOException {
        appendable.append(',');
        ident(appendable);
    }

    @Override // net.minidev.json.JSONStyle
    public void objectEndOfKey(Appendable appendable) throws IOException {
        appendable.append(':');
    }

    @Override // net.minidev.json.JSONStyle
    public void arrayStart(Appendable appendable) throws IOException {
        appendable.append('[');
        this.deep++;
        ident(appendable);
    }

    @Override // net.minidev.json.JSONStyle
    public void arrayStop(Appendable appendable) throws IOException {
        this.deep--;
        ident(appendable);
        appendable.append(']');
    }

    @Override // net.minidev.json.JSONStyle
    public void arrayNextElm(Appendable appendable) throws IOException {
        appendable.append(',');
        ident(appendable);
    }
}
