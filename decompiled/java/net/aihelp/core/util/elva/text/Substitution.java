package net.aihelp.core.util.elva.text;

import java.util.List;

/* JADX INFO: loaded from: classes6.dex */
public class Substitution {
    private String find;
    private FindReplaceOperation operation;
    private String replace;
    private Tokenizer tokenizer;

    private interface FindReplaceOperation {
        boolean matches(int i, List<String> list);

        int replacement(int i, List<String> list);
    }

    private class FindReplaceFragment implements FindReplaceOperation {
        private final List<String> fragment;
        private final List<String> replacement;

        FindReplaceFragment(List<String> list) {
            this.replacement = Substitution.this.tokenizer.tokenize(Substitution.this.replace);
            this.fragment = list;
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public boolean matches(int i, List<String> list) {
            int size = this.fragment.size() + i;
            int i2 = 0;
            while (i < size) {
                if (!list.get(i).equalsIgnoreCase(this.fragment.get(i2))) {
                    return false;
                }
                i2++;
                i++;
            }
            return true;
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public int replacement(int i, List<String> list) {
            int size = this.fragment.size();
            for (int i2 = 0; i2 < size; i2++) {
                list.remove(i);
            }
            list.addAll(i, this.replacement);
            return this.replacement.size();
        }
    }

    private class FindReplacePrefix implements FindReplaceOperation {
        private String TOKEN;
        private String token;

        private FindReplacePrefix() {
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public boolean matches(int i, List<String> list) {
            String str = list.get(i);
            this.token = str;
            String upperCase = str.toUpperCase();
            this.TOKEN = upperCase;
            return upperCase.indexOf(Substitution.this.find) == 0;
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public int replacement(int i, List<String> list) {
            int length = Substitution.this.find.length();
            List<String> list2 = Substitution.this.tokenizer.tokenize(Substitution.this.replace + this.token.substring(length));
            list.remove(i);
            list.addAll(i, list2);
            return list2.size();
        }
    }

    private class FindReplaceSuffix implements FindReplaceOperation {
        private String TOKEN;
        private String token;

        private FindReplaceSuffix() {
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public boolean matches(int i, List<String> list) {
            String str = list.get(i);
            this.token = str;
            String upperCase = str.toUpperCase();
            this.TOKEN = upperCase;
            return upperCase.endsWith(Substitution.this.find);
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public int replacement(int i, List<String> list) {
            int iLastIndexOf = this.TOKEN.lastIndexOf(Substitution.this.find);
            List<String> list2 = Substitution.this.tokenizer.tokenize(this.token.substring(0, iLastIndexOf) + Substitution.this.replace);
            list.remove(i);
            list.addAll(i, list2);
            return list2.size();
        }
    }

    private class FindReplaceWord implements FindReplaceOperation {
        private final List<String> replacement;

        private FindReplaceWord() {
            this.replacement = Substitution.this.tokenizer.tokenize(Substitution.this.replace);
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public boolean matches(int i, List<String> list) {
            return Substitution.this.find.equalsIgnoreCase(list.get(i));
        }

        @Override // net.aihelp.core.util.elva.text.Substitution.FindReplaceOperation
        public int replacement(int i, List<String> list) {
            list.remove(i);
            list.addAll(i, this.replacement);
            return this.replacement.size();
        }
    }

    public Substitution() {
    }

    public Substitution(String str, String str2, Tokenizer tokenizer) {
        setFind(str);
        setReplace(str2);
        setTokenizer(tokenizer);
    }

    private void afterSetProperty() {
        Tokenizer tokenizer;
        String str = this.find;
        if (str == null || (tokenizer = this.tokenizer) == null || this.replace == null) {
            return;
        }
        List<String> list = tokenizer.tokenize(str);
        if (list.size() > 1) {
            this.operation = new FindReplaceFragment(list);
        } else {
            if (this.find.charAt(0) != ' ') {
                this.operation = new FindReplaceSuffix();
            } else {
                String str2 = this.find;
                if (str2.charAt(str2.length() - 1) != ' ') {
                    this.operation = new FindReplacePrefix();
                } else {
                    this.operation = new FindReplaceWord();
                }
            }
        }
        this.find = this.find.toUpperCase().trim();
    }

    public void substitute(List<String> list) {
        if (this.operation == null) {
            throw new NullPointerException("Substitution state incomplete\nFind: " + this.find + "\nReplace: " + this.replace + "\nTokenizer: " + this.tokenizer);
        }
        int iReplacement = 0;
        while (iReplacement < list.size()) {
            iReplacement = this.operation.matches(iReplacement, list) ? iReplacement + this.operation.replacement(iReplacement, list) : iReplacement + 1;
        }
    }

    public int substitute(int i, List<String> list) {
        FindReplaceOperation findReplaceOperation = this.operation;
        if (findReplaceOperation != null) {
            return findReplaceOperation.matches(i, list) ? i + this.operation.replacement(i, list) : i;
        }
        throw new NullPointerException("Substitution state incomplete\nFind: " + this.find + "\nReplace: " + this.replace + "\nTokenizer: " + this.tokenizer);
    }

    public String getFind() {
        return this.find;
    }

    public void setFind(String str) {
        this.find = str;
        afterSetProperty();
    }

    public String getReplace() {
        return this.replace;
    }

    public void setReplace(String str) {
        this.replace = str;
        afterSetProperty();
    }

    public Tokenizer getTokenizer() {
        return this.tokenizer;
    }

    public void setTokenizer(Tokenizer tokenizer) {
        this.tokenizer = tokenizer;
        afterSetProperty();
    }
}
