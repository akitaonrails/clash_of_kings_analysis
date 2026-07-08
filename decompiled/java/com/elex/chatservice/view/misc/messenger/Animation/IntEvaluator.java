package com.elex.chatservice.view.misc.messenger.Animation;

/* JADX INFO: loaded from: classes3.dex */
public class IntEvaluator implements TypeEvaluator<Integer> {
    @Override // com.elex.chatservice.view.misc.messenger.Animation.TypeEvaluator
    public Integer evaluate(float f, Integer num, Integer num2) {
        return Integer.valueOf((int) (num.intValue() + (f * (num2.intValue() - r3))));
    }
}
