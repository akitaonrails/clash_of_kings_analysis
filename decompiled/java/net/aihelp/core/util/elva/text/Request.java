package net.aihelp.core.util.elva.text;

import java.util.Arrays;

/* JADX INFO: loaded from: classes6.dex */
public class Request {
    private String original;
    private Sentence[] sentences;

    public Request() {
    }

    public Request(String str) {
        this.original = str;
    }

    public Request(String str, Sentence... sentenceArr) {
        this.original = str;
        this.sentences = sentenceArr;
    }

    public boolean empty() {
        Sentence[] sentenceArr = this.sentences;
        return sentenceArr == null || sentenceArr.length == 0;
    }

    public boolean equals(Object obj) {
        if (obj == null || !(obj instanceof Request)) {
            return false;
        }
        Request request = (Request) obj;
        return this.original.equals(request.original) && Arrays.equals(this.sentences, request.sentences);
    }

    public Sentence lastSentence(int i) {
        Sentence[] sentenceArr = this.sentences;
        return sentenceArr[sentenceArr.length - (i + 1)];
    }

    public String toString() {
        return this.original;
    }

    public String trimOriginal() {
        return this.original.trim();
    }

    public String getOriginal() {
        return this.original;
    }

    public void setOriginal(String str) {
        this.original = str;
    }

    public Sentence[] getSentences() {
        return this.sentences;
    }

    public Sentence getSentences(int i) {
        return this.sentences[i];
    }

    public void setSentences(Sentence[] sentenceArr) {
        this.sentences = sentenceArr;
    }
}
