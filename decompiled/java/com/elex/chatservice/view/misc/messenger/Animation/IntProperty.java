package com.elex.chatservice.view.misc.messenger.Animation;

/* JADX INFO: loaded from: classes3.dex */
public abstract class IntProperty<T> extends Property<T, Integer> {
    public abstract void setValue(T t, int i);

    public IntProperty(String str) {
        super(Integer.class, str);
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
    public final void set(T t, Integer num) {
        setValue(t, num.intValue());
    }
}
