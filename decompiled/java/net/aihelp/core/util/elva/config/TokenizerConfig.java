package net.aihelp.core.util.elva.config;

import net.aihelp.core.util.elva.text.Tokenizer;

/* JADX INFO: loaded from: classes6.dex */
public interface TokenizerConfig {
    Tokenizer newInstance();

    String[] splitters();
}
