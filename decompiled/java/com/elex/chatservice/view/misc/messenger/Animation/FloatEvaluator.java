package com.elex.chatservice.view.misc.messenger.Animation;

/* JADX INFO: loaded from: classes3.dex */
public class FloatEvaluator implements TypeEvaluator<Number> {
    @Override // com.elex.chatservice.view.misc.messenger.Animation.TypeEvaluator
    public Float evaluate(float f, Number number, Number number2) {
        float fFloatValue = number.floatValue();
        return Float.valueOf(fFloatValue + (f * (number2.floatValue() - fFloatValue)));
    }
}
