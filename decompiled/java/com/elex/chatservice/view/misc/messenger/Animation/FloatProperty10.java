package com.elex.chatservice.view.misc.messenger.Animation;

/* JADX INFO: loaded from: classes3.dex */
public abstract class FloatProperty10<T> extends Property<T, Float> {
    public abstract void setValue(T t, float f);

    public FloatProperty10(String str) {
        super(Float.class, str);
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
    public final void set(T t, Float f) {
        setValue(t, f.floatValue());
    }
}
