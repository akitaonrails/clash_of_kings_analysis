package com.elex.chatservice.view.misc.messenger.Animation;

import android.view.View;
import com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator;
import java.util.HashMap;

/* JADX INFO: loaded from: classes3.dex */
public final class ObjectAnimator10 extends ValueAnimator {
    private static final HashMap<String, Property> PROXY_PROPERTIES;
    private boolean mAutoCancel = false;
    private Property mProperty;
    private String mPropertyName;
    private Object mTarget;

    static {
        HashMap<String, Property> map = new HashMap<>();
        PROXY_PROPERTIES = map;
        FloatProperty10<View> floatProperty10 = new FloatProperty10<View>("alpha") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.1
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setAlpha(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getAlpha());
            }
        };
        FloatProperty10<View> floatProperty102 = new FloatProperty10<View>("pivotX") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.2
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setPivotX(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getPivotX());
            }
        };
        FloatProperty10<View> floatProperty103 = new FloatProperty10<View>("pivotY") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.3
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setPivotY(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getPivotY());
            }
        };
        FloatProperty10<View> floatProperty104 = new FloatProperty10<View>("translationX") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.4
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setTranslationX(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getTranslationX());
            }
        };
        FloatProperty10<View> floatProperty105 = new FloatProperty10<View>("translationY") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.5
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setTranslationY(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getTranslationY());
            }
        };
        FloatProperty10<View> floatProperty106 = new FloatProperty10<View>("rotation") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.6
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setRotation(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getRotation());
            }
        };
        FloatProperty10<View> floatProperty107 = new FloatProperty10<View>("rotationX") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.7
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setRotationX(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getRotationX());
            }
        };
        FloatProperty10<View> floatProperty108 = new FloatProperty10<View>("rotationY") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.8
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setRotationY(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getRotationY());
            }
        };
        FloatProperty10<View> floatProperty109 = new FloatProperty10<View>("scaleX") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.9
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setScaleX(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getScaleX());
            }
        };
        FloatProperty10<View> floatProperty1010 = new FloatProperty10<View>("scaleY") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.10
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setScaleY(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getScaleY());
            }
        };
        IntProperty<View> intProperty = new IntProperty<View>("scrollX") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.11
            @Override // com.elex.chatservice.view.misc.messenger.Animation.IntProperty
            public void setValue(View view, int i) {
                View10.wrap(view).setScrollX(i);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Integer get(View view) {
                return Integer.valueOf(View10.wrap(view).getScrollX());
            }
        };
        IntProperty<View> intProperty2 = new IntProperty<View>("scrollY") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.12
            @Override // com.elex.chatservice.view.misc.messenger.Animation.IntProperty
            public void setValue(View view, int i) {
                View10.wrap(view).setScrollY(i);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Integer get(View view) {
                return Integer.valueOf(View10.wrap(view).getScrollY());
            }
        };
        FloatProperty10<View> floatProperty1011 = new FloatProperty10<View>("x") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.13
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setX(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getX());
            }
        };
        FloatProperty10<View> floatProperty1012 = new FloatProperty10<View>("y") { // from class: com.elex.chatservice.view.misc.messenger.Animation.ObjectAnimator10.14
            @Override // com.elex.chatservice.view.misc.messenger.Animation.FloatProperty10
            public void setValue(View view, float f) {
                View10.wrap(view).setY(f);
            }

            @Override // com.elex.chatservice.view.misc.messenger.Animation.Property
            public Float get(View view) {
                return Float.valueOf(View10.wrap(view).getY());
            }
        };
        map.put("alpha", floatProperty10);
        map.put("pivotX", floatProperty102);
        map.put("pivotY", floatProperty103);
        map.put("translationX", floatProperty104);
        map.put("translationY", floatProperty105);
        map.put("rotation", floatProperty106);
        map.put("rotationX", floatProperty107);
        map.put("rotationY", floatProperty108);
        map.put("scaleX", floatProperty109);
        map.put("scaleY", floatProperty1010);
        map.put("scrollX", intProperty);
        map.put("scrollY", intProperty2);
        map.put("x", floatProperty1011);
        map.put("y", floatProperty1012);
    }

    public void setPropertyName(String str) {
        if (this.mValues != null) {
            PropertyValuesHolder propertyValuesHolder = this.mValues[0];
            String propertyName = propertyValuesHolder.getPropertyName();
            propertyValuesHolder.setPropertyName(str);
            this.mValuesMap.remove(propertyName);
            this.mValuesMap.put(str, propertyValuesHolder);
        }
        this.mPropertyName = str;
        this.mInitialized = false;
    }

    public void setProperty(Property property) {
        if (this.mValues != null) {
            PropertyValuesHolder propertyValuesHolder = this.mValues[0];
            String propertyName = propertyValuesHolder.getPropertyName();
            propertyValuesHolder.setProperty(property);
            this.mValuesMap.remove(propertyName);
            this.mValuesMap.put(this.mPropertyName, propertyValuesHolder);
        }
        if (this.mProperty != null) {
            this.mPropertyName = property.getName();
        }
        this.mProperty = property;
        this.mInitialized = false;
    }

    public String getPropertyName() {
        String str = this.mPropertyName;
        if (str != null) {
            return str;
        }
        Property property = this.mProperty;
        if (property != null) {
            return property.getName();
        }
        String str2 = null;
        if (this.mValues != null && this.mValues.length > 0) {
            for (int i = 0; i < this.mValues.length; i++) {
                str2 = (i == 0 ? "" : str2 + ",") + this.mValues[i].getPropertyName();
            }
        }
        return str2;
    }

    public ObjectAnimator10() {
    }

    private ObjectAnimator10(Object obj, String str) {
        this.mTarget = obj;
        setPropertyName(str);
    }

    private <T> ObjectAnimator10(T t, Property<T, ?> property) {
        this.mTarget = t;
        setProperty(property);
    }

    public static ObjectAnimator10 ofInt(Object obj, String str, int... iArr) {
        ObjectAnimator10 objectAnimator10 = new ObjectAnimator10(obj, str);
        objectAnimator10.setIntValues(iArr);
        return objectAnimator10;
    }

    public static <T> ObjectAnimator10 ofInt(T t, Property<T, Integer> property, int... iArr) {
        ObjectAnimator10 objectAnimator10 = new ObjectAnimator10(t, property);
        objectAnimator10.setIntValues(iArr);
        return objectAnimator10;
    }

    public static ObjectAnimator10 ofFloat(Object obj, String str, float... fArr) {
        ObjectAnimator10 objectAnimator10 = new ObjectAnimator10(obj, str);
        objectAnimator10.setFloatValues(fArr);
        return objectAnimator10;
    }

    public static <T> ObjectAnimator10 ofFloat(T t, Property<T, Float> property, float... fArr) {
        ObjectAnimator10 objectAnimator10 = new ObjectAnimator10(t, property);
        objectAnimator10.setFloatValues(fArr);
        return objectAnimator10;
    }

    public static ObjectAnimator10 ofObject(Object obj, String str, TypeEvaluator typeEvaluator, Object... objArr) {
        ObjectAnimator10 objectAnimator10 = new ObjectAnimator10(obj, str);
        objectAnimator10.setObjectValues(objArr);
        objectAnimator10.setEvaluator(typeEvaluator);
        return objectAnimator10;
    }

    public static <T, V> ObjectAnimator10 ofObject(T t, Property<T, V> property, TypeEvaluator<V> typeEvaluator, V... vArr) {
        ObjectAnimator10 objectAnimator10 = new ObjectAnimator10(t, property);
        objectAnimator10.setObjectValues(vArr);
        objectAnimator10.setEvaluator(typeEvaluator);
        return objectAnimator10;
    }

    public static ObjectAnimator10 ofPropertyValuesHolder(Object obj, PropertyValuesHolder... propertyValuesHolderArr) {
        ObjectAnimator10 objectAnimator10 = new ObjectAnimator10();
        objectAnimator10.mTarget = obj;
        objectAnimator10.setValues(propertyValuesHolderArr);
        return objectAnimator10;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator
    public void setIntValues(int... iArr) {
        if (this.mValues == null || this.mValues.length == 0) {
            Property property = this.mProperty;
            if (property != null) {
                setValues(PropertyValuesHolder.ofInt((Property<?, Integer>) property, iArr));
                return;
            } else {
                setValues(PropertyValuesHolder.ofInt(this.mPropertyName, iArr));
                return;
            }
        }
        super.setIntValues(iArr);
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator
    public void setFloatValues(float... fArr) {
        if (this.mValues == null || this.mValues.length == 0) {
            Property property = this.mProperty;
            if (property != null) {
                setValues(PropertyValuesHolder.ofFloat((Property<?, Float>) property, fArr));
                return;
            } else {
                setValues(PropertyValuesHolder.ofFloat(this.mPropertyName, fArr));
                return;
            }
        }
        super.setFloatValues(fArr);
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator
    public void setObjectValues(Object... objArr) {
        if (this.mValues == null || this.mValues.length == 0) {
            Property property = this.mProperty;
            if (property != null) {
                setValues(PropertyValuesHolder.ofObject(property, (TypeEvaluator) null, objArr));
                return;
            } else {
                setValues(PropertyValuesHolder.ofObject(this.mPropertyName, (TypeEvaluator) null, objArr));
                return;
            }
        }
        super.setObjectValues(objArr);
    }

    public void setAutoCancel(boolean z) {
        this.mAutoCancel = z;
    }

    private boolean hasSameTargetAndProperties(Animator10 animator10) {
        if (animator10 instanceof ObjectAnimator10) {
            ObjectAnimator10 objectAnimator10 = (ObjectAnimator10) animator10;
            PropertyValuesHolder[] values = objectAnimator10.getValues();
            if (objectAnimator10.getTarget() == this.mTarget && this.mValues.length == values.length) {
                for (int i = 0; i < this.mValues.length; i++) {
                    PropertyValuesHolder propertyValuesHolder = this.mValues[i];
                    PropertyValuesHolder propertyValuesHolder2 = values[i];
                    if (propertyValuesHolder.getPropertyName() == null || !propertyValuesHolder.getPropertyName().equals(propertyValuesHolder2.getPropertyName())) {
                        return false;
                    }
                }
                return true;
            }
        }
        return false;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator, com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void start() {
        ValueAnimator.AnimationHandler animationHandler = sAnimationHandler.get();
        if (animationHandler != null) {
            for (int size = animationHandler.mAnimations.size() - 1; size >= 0; size--) {
                if (animationHandler.mAnimations.get(size) instanceof ObjectAnimator10) {
                    ObjectAnimator10 objectAnimator10 = (ObjectAnimator10) animationHandler.mAnimations.get(size);
                    if (objectAnimator10.mAutoCancel && hasSameTargetAndProperties(objectAnimator10)) {
                        objectAnimator10.cancel();
                    }
                }
            }
            for (int size2 = animationHandler.mPendingAnimations.size() - 1; size2 >= 0; size2--) {
                if (animationHandler.mPendingAnimations.get(size2) instanceof ObjectAnimator10) {
                    ObjectAnimator10 objectAnimator102 = (ObjectAnimator10) animationHandler.mPendingAnimations.get(size2);
                    if (objectAnimator102.mAutoCancel && hasSameTargetAndProperties(objectAnimator102)) {
                        objectAnimator102.cancel();
                    }
                }
            }
            for (int size3 = animationHandler.mDelayedAnims.size() - 1; size3 >= 0; size3--) {
                if (animationHandler.mDelayedAnims.get(size3) instanceof ObjectAnimator10) {
                    ObjectAnimator10 objectAnimator103 = (ObjectAnimator10) animationHandler.mDelayedAnims.get(size3);
                    if (objectAnimator103.mAutoCancel && hasSameTargetAndProperties(objectAnimator103)) {
                        objectAnimator103.cancel();
                    }
                }
            }
        }
        super.start();
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator
    void initAnimation() {
        if (this.mInitialized) {
            return;
        }
        if (this.mProperty == null && (this.mTarget instanceof View)) {
            HashMap<String, Property> map = PROXY_PROPERTIES;
            if (map.containsKey(this.mPropertyName)) {
                setProperty(map.get(this.mPropertyName));
            }
        }
        int length = this.mValues.length;
        for (PropertyValuesHolder propertyValuesHolder : this.mValues) {
            propertyValuesHolder.setupSetterAndGetter(this.mTarget);
        }
        super.initAnimation();
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator, com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public ObjectAnimator10 setDuration(long j) {
        super.setDuration(j);
        return this;
    }

    public Object getTarget() {
        return this.mTarget;
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setTarget(Object obj) {
        Object obj2 = this.mTarget;
        if (obj2 != obj) {
            this.mTarget = obj;
            if (obj2 == null || obj == null || obj2.getClass() != obj.getClass()) {
                this.mInitialized = false;
            }
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setupStartValues() {
        initAnimation();
        int length = this.mValues.length;
        for (PropertyValuesHolder propertyValuesHolder : this.mValues) {
            propertyValuesHolder.setupStartValue(this.mTarget);
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.Animator10
    public void setupEndValues() {
        initAnimation();
        int length = this.mValues.length;
        for (PropertyValuesHolder propertyValuesHolder : this.mValues) {
            propertyValuesHolder.setupEndValue(this.mTarget);
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator
    void animateValue(float f) {
        super.animateValue(f);
        int length = this.mValues.length;
        for (PropertyValuesHolder propertyValuesHolder : this.mValues) {
            propertyValuesHolder.setAnimatedValue(this.mTarget);
        }
    }

    @Override // com.elex.chatservice.view.misc.messenger.Animation.ValueAnimator, com.elex.chatservice.view.misc.messenger.Animation.Animator10
    /* JADX INFO: renamed from: clone */
    public ObjectAnimator10 mo321clone() {
        return (ObjectAnimator10) super.mo321clone();
    }
}
