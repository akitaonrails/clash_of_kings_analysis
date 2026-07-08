package net.sf.json.groovy;

import groovy.lang.Closure;
import groovy.lang.GroovyObject;
import groovy.lang.MetaClass;
import groovy.lang.Reference;
import org.codehaus.groovy.runtime.GeneratedClosure;
import org.codehaus.groovy.runtime.ScriptBytecodeAdapter;
import org.codehaus.groovy.runtime.typehandling.DefaultTypeTransformation;

/* JADX INFO: compiled from: GJson.groovy */
/* JADX INFO: loaded from: classes6.dex */
public class GJson implements GroovyObject {
    public static Long __timeStamp;
    public static Long __timeStamp__239_neverHappen1247350110597;
    static /* synthetic */ Class class$0;
    static /* synthetic */ Class class$groovy$lang$ExpandoMetaClass;
    static /* synthetic */ Class class$groovy$lang$MetaClass;
    static /* synthetic */ Class class$java$lang$Boolean;
    static /* synthetic */ Class class$java$lang$String;
    static /* synthetic */ Class class$java$util$ArrayList;
    static /* synthetic */ Class class$java$util$Collection;
    static /* synthetic */ Class class$java$util$HashSet;
    static /* synthetic */ Class class$java$util$Map;
    static /* synthetic */ Class class$net$sf$json$JSONObject;
    static /* synthetic */ Class class$org$codehaus$groovy$runtime$ScriptBytecodeAdapter;
    transient MetaClass metaClass;

    static {
        if (class$0 == null) {
            class$0 = class$("net.sf.json.groovy.GJson");
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        __timeStamp = new Long(1247350110597L);
        __timeStamp__239_neverHappen1247350110597 = new Long(0L);
    }

    public GJson() {
        Class clsClass$ = class$0;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.groovy.GJson");
            class$0 = clsClass$;
        }
        Class clsClass$2 = class$groovy$lang$MetaClass;
        if (clsClass$2 == null) {
            clsClass$2 = class$("groovy.lang.MetaClass");
            class$groovy$lang$MetaClass = clsClass$2;
        }
        Class clsClass$3 = class$org$codehaus$groovy$runtime$ScriptBytecodeAdapter;
        if (clsClass$3 == null) {
            clsClass$3 = class$("org.codehaus.groovy.runtime.ScriptBytecodeAdapter");
            class$org$codehaus$groovy$runtime$ScriptBytecodeAdapter = clsClass$3;
        }
        this.metaClass = (MetaClass) ScriptBytecodeAdapter.castToType((MetaClass) ScriptBytecodeAdapter.castToType(ScriptBytecodeAdapter.invokeStaticMethodN(clsClass$, clsClass$3, "initMetaClass", new Object[]{this}), clsClass$2), clsClass$2);
    }

    static /* synthetic */ Class class$(String str) {
        try {
            return Class.forName(str);
        } catch (ClassNotFoundException e) {
            throw new NoClassDefFoundError(e.getMessage());
        }
    }

    public MetaClass getMetaClass() {
        Class clsClass$ = class$0;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.groovy.GJson");
            class$0 = clsClass$;
        }
        Class clsClass$2 = class$groovy$lang$MetaClass;
        if (clsClass$2 == null) {
            clsClass$2 = class$("groovy.lang.MetaClass");
            class$groovy$lang$MetaClass = clsClass$2;
        }
        if (ScriptBytecodeAdapter.compareEqual(this.metaClass, (Object) null)) {
            Class clsClass$3 = class$org$codehaus$groovy$runtime$ScriptBytecodeAdapter;
            if (clsClass$3 == null) {
                clsClass$3 = class$("org.codehaus.groovy.runtime.ScriptBytecodeAdapter");
                class$org$codehaus$groovy$runtime$ScriptBytecodeAdapter = clsClass$3;
            }
            this.metaClass = (MetaClass) ScriptBytecodeAdapter.castToType((MetaClass) ScriptBytecodeAdapter.castToType(ScriptBytecodeAdapter.invokeStaticMethodN(clsClass$, clsClass$3, "initMetaClass", new Object[]{this}), clsClass$2), clsClass$2);
        }
        return (MetaClass) ScriptBytecodeAdapter.castToType(this.metaClass, clsClass$2);
    }

    public Object getProperty(String str) {
        if (class$0 == null) {
            class$0 = class$("net.sf.json.groovy.GJson");
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        return getMetaClass().getProperty(this, str);
    }

    public Object invokeMethod(String str, Object obj) {
        if (class$0 == null) {
            class$0 = class$("net.sf.json.groovy.GJson");
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        return getMetaClass().invokeMethod(this, str, obj);
    }

    public void setMetaClass(MetaClass metaClass) {
        if (class$0 == null) {
            class$0 = class$("net.sf.json.groovy.GJson");
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        this.metaClass = metaClass;
    }

    public void setProperty(String str, Object obj) {
        if (class$0 == null) {
            class$0 = class$("net.sf.json.groovy.GJson");
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        getMetaClass().setProperty(this, str, obj);
    }

    Object super$1$clone() {
        return super.clone();
    }

    boolean super$1$equals(Object obj) {
        return super.equals(obj);
    }

    void super$1$finalize() throws Throwable {
        super.finalize();
    }

    Class super$1$getClass() {
        return super.getClass();
    }

    int super$1$hashCode() {
        return super.hashCode();
    }

    void super$1$notify() {
        super.notify();
    }

    void super$1$notifyAll() {
        super.notifyAll();
    }

    String super$1$toString() {
        return super.toString();
    }

    void super$1$wait() throws InterruptedException {
        super.wait();
    }

    void super$1$wait(long j) throws InterruptedException {
        super.wait(j);
    }

    void super$1$wait(long j, int i) throws InterruptedException {
        super.wait(j, i);
    }

    boolean this$2$enhanceCollection() {
        return enhanceCollection();
    }

    boolean this$2$enhanceJSONObject() {
        return enhanceJSONObject();
    }

    boolean this$2$enhanceMap() {
        return enhanceMap();
    }

    boolean this$2$enhanceString() {
        return enhanceString();
    }

    public static void enhanceClasses() {
        Class clsClass$ = class$0;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.groovy.GJson");
            class$0 = clsClass$;
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        if (DefaultTypeTransformation.booleanUnbox((DefaultTypeTransformation.booleanUnbox((!DefaultTypeTransformation.booleanUnbox((!DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeStaticMethod0(clsClass$, clsClass$, "enhanceString")) && !DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeStaticMethod0(clsClass$, clsClass$, "enhanceCollection"))) ? Boolean.FALSE : Boolean.TRUE) && !DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeStaticMethod0(clsClass$, clsClass$, "enhanceMap"))) ? Boolean.FALSE : Boolean.TRUE) || DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeStaticMethod0(clsClass$, clsClass$, "enhanceJSONObject"))) ? Boolean.TRUE : Boolean.FALSE)) {
            Class clsClass$2 = class$groovy$lang$ExpandoMetaClass;
            if (clsClass$2 == null) {
                clsClass$2 = class$("groovy.lang.ExpandoMetaClass");
                class$groovy$lang$ExpandoMetaClass = clsClass$2;
            }
            ScriptBytecodeAdapter.invokeMethod0(clsClass$, clsClass$2, "enableGlobally");
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceString_closure1 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceString_closure1");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceString_closure1");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Class clsClass$ = class$net$sf$json$groovy$GJson;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$;
            }
            return ScriptBytecodeAdapter.compareEqual(ScriptBytecodeAdapter.getProperty(clsClass$, obj, "name"), "isJsonEnhanced") ? Boolean.TRUE : Boolean.FALSE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceString_closure1(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceString_closure1");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }

    private static boolean enhanceString() {
        Class clsClass$ = class$0;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.groovy.GJson");
            class$0 = clsClass$;
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        Class clsClass$2 = class$java$lang$String;
        if (clsClass$2 == null) {
            clsClass$2 = class$("java.lang.String");
            class$java$lang$String = clsClass$2;
        }
        if (!DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeMethodN(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$2, "metaClass"), "methods"), "find", new Object[]{new _enhanceString_closure1(clsClass$, clsClass$)}))) {
            Class clsClass$3 = class$java$lang$String;
            if (clsClass$3 == null) {
                clsClass$3 = class$("java.lang.String");
                class$java$lang$String = clsClass$3;
            }
            _enhanceString_closure2 _enhancestring_closure2 = new _enhanceString_closure2(clsClass$, clsClass$, new Reference(ScriptBytecodeAdapter.getMethodPointer(ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$3, "metaClass"), "asType")));
            Class clsClass$4 = class$java$lang$String;
            if (clsClass$4 == null) {
                clsClass$4 = class$("java.lang.String");
                class$java$lang$String = clsClass$4;
            }
            ScriptBytecodeAdapter.setProperty(_enhancestring_closure2, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$4, "metaClass"), "asType");
            _enhanceString_closure3 _enhancestring_closure3 = new _enhanceString_closure3(clsClass$, clsClass$);
            Class clsClass$5 = class$java$lang$String;
            if (clsClass$5 == null) {
                clsClass$5 = class$("java.lang.String");
                class$java$lang$String = clsClass$5;
            }
            ScriptBytecodeAdapter.setProperty(_enhancestring_closure3, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$5, "metaClass"), "isJsonEnhanced");
            Boolean bool = Boolean.TRUE;
            Class clsClass$6 = class$java$lang$Boolean;
            if (clsClass$6 == null) {
                clsClass$6 = class$("java.lang.Boolean");
                class$java$lang$Boolean = clsClass$6;
            }
            return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool, clsClass$6));
        }
        Boolean bool2 = Boolean.FALSE;
        Class clsClass$7 = class$java$lang$Boolean;
        if (clsClass$7 == null) {
            clsClass$7 = class$("java.lang.Boolean");
            class$java$lang$Boolean = clsClass$7;
        }
        return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool2, clsClass$7));
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceString_closure2 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$JSON;
        static /* synthetic */ Class class$net$sf$json$JSONArray;
        static /* synthetic */ Class class$net$sf$json$JSONFunction;
        static /* synthetic */ Class class$net$sf$json$JSONObject;
        static /* synthetic */ Class class$net$sf$json$JSONSerializer;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;
        private Reference asType;

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceString_closure2(Object obj, Object obj2, Reference reference) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceString_closure2");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            this.asType = reference;
        }

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object call(Class cls) {
            Reference reference = new Reference(cls);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceString_closure2");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{reference.get()});
        }

        public Object getAsType() {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceString_closure2");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return this.asType.get();
        }

        public Object doCall(Class cls) {
            Reference reference = new Reference(cls);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceString_closure2");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Object obj = reference.get();
            Class clsClass$2 = class$net$sf$json$JSON;
            if (clsClass$2 == null) {
                clsClass$2 = class$("net.sf.json.JSON");
                class$net$sf$json$JSON = clsClass$2;
            }
            if (ScriptBytecodeAdapter.isCase(obj, clsClass$2)) {
                Class clsClass$3 = class$net$sf$json$groovy$GJson;
                if (clsClass$3 == null) {
                    clsClass$3 = class$("net.sf.json.groovy.GJson");
                    class$net$sf$json$groovy$GJson = clsClass$3;
                }
                Class clsClass$4 = class$net$sf$json$JSONSerializer;
                if (clsClass$4 == null) {
                    clsClass$4 = class$("net.sf.json.JSONSerializer");
                    class$net$sf$json$JSONSerializer = clsClass$4;
                }
                return ScriptBytecodeAdapter.invokeMethodN(clsClass$3, clsClass$4, "toJSON", new Object[]{ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate")});
            }
            Class clsClass$5 = class$net$sf$json$JSONArray;
            if (clsClass$5 == null) {
                clsClass$5 = class$("net.sf.json.JSONArray");
                class$net$sf$json$JSONArray = clsClass$5;
            }
            if (ScriptBytecodeAdapter.isCase(obj, clsClass$5)) {
                Class clsClass$6 = class$net$sf$json$groovy$GJson;
                if (clsClass$6 == null) {
                    clsClass$6 = class$("net.sf.json.groovy.GJson");
                    class$net$sf$json$groovy$GJson = clsClass$6;
                }
                Class clsClass$7 = class$net$sf$json$JSONArray;
                if (clsClass$7 == null) {
                    clsClass$7 = class$("net.sf.json.JSONArray");
                    class$net$sf$json$JSONArray = clsClass$7;
                }
                return ScriptBytecodeAdapter.invokeMethodN(clsClass$6, clsClass$7, "fromObject", new Object[]{ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate")});
            }
            Class clsClass$8 = class$net$sf$json$JSONObject;
            if (clsClass$8 == null) {
                clsClass$8 = class$("net.sf.json.JSONObject");
                class$net$sf$json$JSONObject = clsClass$8;
            }
            if (ScriptBytecodeAdapter.isCase(obj, clsClass$8)) {
                Class clsClass$9 = class$net$sf$json$groovy$GJson;
                if (clsClass$9 == null) {
                    clsClass$9 = class$("net.sf.json.groovy.GJson");
                    class$net$sf$json$groovy$GJson = clsClass$9;
                }
                Class clsClass$10 = class$net$sf$json$JSONObject;
                if (clsClass$10 == null) {
                    clsClass$10 = class$("net.sf.json.JSONObject");
                    class$net$sf$json$JSONObject = clsClass$10;
                }
                return ScriptBytecodeAdapter.invokeMethodN(clsClass$9, clsClass$10, "fromObject", new Object[]{ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate")});
            }
            Class clsClass$11 = class$net$sf$json$JSONFunction;
            if (clsClass$11 == null) {
                clsClass$11 = class$("net.sf.json.JSONFunction");
                class$net$sf$json$JSONFunction = clsClass$11;
            }
            if (!ScriptBytecodeAdapter.isCase(obj, clsClass$11)) {
                return ScriptBytecodeAdapter.invokeClosure(this.asType.get(), new Object[]{reference.get()});
            }
            Class clsClass$12 = class$net$sf$json$groovy$GJson;
            if (clsClass$12 == null) {
                clsClass$12 = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$12;
            }
            Class clsClass$13 = class$net$sf$json$JSONFunction;
            if (clsClass$13 == null) {
                clsClass$13 = class$("net.sf.json.JSONFunction");
                class$net$sf$json$JSONFunction = clsClass$13;
            }
            return ScriptBytecodeAdapter.invokeMethodN(clsClass$12, clsClass$13, "parse", new Object[]{ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate")});
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceString_closure3 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceString_closure3");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceString_closure3");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return Boolean.TRUE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceString_closure3(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceString_closure3");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceCollection_closure4 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure4");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure4");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Class clsClass$ = class$net$sf$json$groovy$GJson;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$;
            }
            return ScriptBytecodeAdapter.compareEqual(ScriptBytecodeAdapter.getProperty(clsClass$, obj, "name"), "isJsonEnhanced") ? Boolean.TRUE : Boolean.FALSE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceCollection_closure4(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure4");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }

    private static boolean enhanceCollection() {
        Class clsClass$ = class$0;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.groovy.GJson");
            class$0 = clsClass$;
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        Class clsClass$2 = class$java$util$Collection;
        if (clsClass$2 == null) {
            clsClass$2 = class$("java.util.Collection");
            class$java$util$Collection = clsClass$2;
        }
        if (!DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeMethodN(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$2, "metaClass"), "methods"), "find", new Object[]{new _enhanceCollection_closure4(clsClass$, clsClass$)}))) {
            Class clsClass$3 = class$java$util$Collection;
            if (clsClass$3 == null) {
                clsClass$3 = class$("java.util.Collection");
                class$java$util$Collection = clsClass$3;
            }
            _enhanceCollection_closure5 _enhancecollection_closure5 = new _enhanceCollection_closure5(clsClass$, clsClass$, new Reference(ScriptBytecodeAdapter.getMethodPointer(ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$3, "metaClass"), "asType")));
            Class clsClass$4 = class$java$util$ArrayList;
            if (clsClass$4 == null) {
                clsClass$4 = class$("java.util.ArrayList");
                class$java$util$ArrayList = clsClass$4;
            }
            ScriptBytecodeAdapter.setProperty(_enhancecollection_closure5, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$4, "metaClass"), "asType");
            Class clsClass$5 = class$java$util$HashSet;
            if (clsClass$5 == null) {
                clsClass$5 = class$("java.util.HashSet");
                class$java$util$HashSet = clsClass$5;
            }
            ScriptBytecodeAdapter.setProperty(_enhancecollection_closure5, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$5, "metaClass"), "asType");
            _enhanceCollection_closure6 _enhancecollection_closure6 = new _enhanceCollection_closure6(clsClass$, clsClass$);
            Class clsClass$6 = class$java$util$Collection;
            if (clsClass$6 == null) {
                clsClass$6 = class$("java.util.Collection");
                class$java$util$Collection = clsClass$6;
            }
            ScriptBytecodeAdapter.setProperty(_enhancecollection_closure6, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$6, "metaClass"), "isJsonEnhanced");
            Boolean bool = Boolean.TRUE;
            Class clsClass$7 = class$java$lang$Boolean;
            if (clsClass$7 == null) {
                clsClass$7 = class$("java.lang.Boolean");
                class$java$lang$Boolean = clsClass$7;
            }
            return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool, clsClass$7));
        }
        Boolean bool2 = Boolean.FALSE;
        Class clsClass$8 = class$java$lang$Boolean;
        if (clsClass$8 == null) {
            clsClass$8 = class$("java.lang.Boolean");
            class$java$lang$Boolean = clsClass$8;
        }
        return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool2, clsClass$8));
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceCollection_closure5 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$JSONArray;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;
        private Reference asType;

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceCollection_closure5(Object obj, Object obj2, Reference reference) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure5");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            this.asType = reference;
        }

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object call(Class cls) {
            Reference reference = new Reference(cls);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure5");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{reference.get()});
        }

        public Object getAsType() {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure5");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return this.asType.get();
        }

        public Object doCall(Class cls) {
            Reference reference = new Reference(cls);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure5");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Object obj = reference.get();
            Class clsClass$2 = class$net$sf$json$JSONArray;
            if (clsClass$2 == null) {
                clsClass$2 = class$("net.sf.json.JSONArray");
                class$net$sf$json$JSONArray = clsClass$2;
            }
            if (!ScriptBytecodeAdapter.isCase(obj, clsClass$2)) {
                return ScriptBytecodeAdapter.invokeClosure(this.asType.get(), new Object[]{reference.get()});
            }
            Class clsClass$3 = class$net$sf$json$groovy$GJson;
            if (clsClass$3 == null) {
                clsClass$3 = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$3;
            }
            Class clsClass$4 = class$net$sf$json$JSONArray;
            if (clsClass$4 == null) {
                clsClass$4 = class$("net.sf.json.JSONArray");
                class$net$sf$json$JSONArray = clsClass$4;
            }
            return ScriptBytecodeAdapter.invokeMethodN(clsClass$3, clsClass$4, "fromObject", new Object[]{ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate")});
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceCollection_closure6 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure6");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure6");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return Boolean.TRUE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceCollection_closure6(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceCollection_closure6");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceMap_closure7 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceMap_closure7");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceMap_closure7");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Class clsClass$ = class$net$sf$json$groovy$GJson;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$;
            }
            return ScriptBytecodeAdapter.compareEqual(ScriptBytecodeAdapter.getProperty(clsClass$, obj, "name"), "isJsonEnhanced") ? Boolean.TRUE : Boolean.FALSE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceMap_closure7(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceMap_closure7");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }

    private static boolean enhanceMap() {
        Class clsClass$ = class$0;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.groovy.GJson");
            class$0 = clsClass$;
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        Class clsClass$2 = class$java$util$Map;
        if (clsClass$2 == null) {
            clsClass$2 = class$("java.util.Map");
            class$java$util$Map = clsClass$2;
        }
        if (!DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeMethodN(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$2, "metaClass"), "methods"), "find", new Object[]{new _enhanceMap_closure7(clsClass$, clsClass$)}))) {
            Class clsClass$3 = class$java$util$Map;
            if (clsClass$3 == null) {
                clsClass$3 = class$("java.util.Map");
                class$java$util$Map = clsClass$3;
            }
            _enhanceMap_closure8 _enhancemap_closure8 = new _enhanceMap_closure8(clsClass$, clsClass$, new Reference(ScriptBytecodeAdapter.getMethodPointer(ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$3, "metaClass"), "asType")));
            Class clsClass$4 = class$java$util$Map;
            if (clsClass$4 == null) {
                clsClass$4 = class$("java.util.Map");
                class$java$util$Map = clsClass$4;
            }
            ScriptBytecodeAdapter.setProperty(_enhancemap_closure8, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$4, "metaClass"), "asType");
            _enhanceMap_closure9 _enhancemap_closure9 = new _enhanceMap_closure9(clsClass$, clsClass$);
            Class clsClass$5 = class$java$util$Map;
            if (clsClass$5 == null) {
                clsClass$5 = class$("java.util.Map");
                class$java$util$Map = clsClass$5;
            }
            ScriptBytecodeAdapter.setProperty(_enhancemap_closure9, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$5, "metaClass"), "isJsonEnhanced");
            Boolean bool = Boolean.TRUE;
            Class clsClass$6 = class$java$lang$Boolean;
            if (clsClass$6 == null) {
                clsClass$6 = class$("java.lang.Boolean");
                class$java$lang$Boolean = clsClass$6;
            }
            return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool, clsClass$6));
        }
        Boolean bool2 = Boolean.FALSE;
        Class clsClass$7 = class$java$lang$Boolean;
        if (clsClass$7 == null) {
            clsClass$7 = class$("java.lang.Boolean");
            class$java$lang$Boolean = clsClass$7;
        }
        return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool2, clsClass$7));
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceMap_closure8 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$JSONObject;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;
        private Reference asType;

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceMap_closure8(Object obj, Object obj2, Reference reference) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceMap_closure8");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            this.asType = reference;
        }

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object call(Class cls) {
            Reference reference = new Reference(cls);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceMap_closure8");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{reference.get()});
        }

        public Object getAsType() {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceMap_closure8");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return this.asType.get();
        }

        public Object doCall(Class cls) {
            Reference reference = new Reference(cls);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceMap_closure8");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Object obj = reference.get();
            Class clsClass$2 = class$net$sf$json$JSONObject;
            if (clsClass$2 == null) {
                clsClass$2 = class$("net.sf.json.JSONObject");
                class$net$sf$json$JSONObject = clsClass$2;
            }
            if (!ScriptBytecodeAdapter.isCase(obj, clsClass$2)) {
                return ScriptBytecodeAdapter.invokeClosure(this.asType.get(), new Object[]{reference.get()});
            }
            Class clsClass$3 = class$net$sf$json$groovy$GJson;
            if (clsClass$3 == null) {
                clsClass$3 = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$3;
            }
            Class clsClass$4 = class$net$sf$json$JSONObject;
            if (clsClass$4 == null) {
                clsClass$4 = class$("net.sf.json.JSONObject");
                class$net$sf$json$JSONObject = clsClass$4;
            }
            return ScriptBytecodeAdapter.invokeMethodN(clsClass$3, clsClass$4, "fromObject", new Object[]{ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate")});
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceMap_closure9 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceMap_closure9");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceMap_closure9");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return Boolean.TRUE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceMap_closure9(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceMap_closure9");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceJSONObject_closure10 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure10");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure10");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Class clsClass$ = class$net$sf$json$groovy$GJson;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$;
            }
            return ScriptBytecodeAdapter.compareEqual(ScriptBytecodeAdapter.getProperty(clsClass$, obj, "name"), "isJsonEnhanced") ? Boolean.TRUE : Boolean.FALSE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceJSONObject_closure10(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure10");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceJSONObject_closure11 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceJSONObject_closure11(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure11");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }

        /* JADX WARN: Removed duplicated region for block: B:22:0x0076  */
        /*
            Code decompiled incorrectly, please refer to instructions dump.
            To view partially-correct add '--show-bad-code' argument
        */
        public java.lang.Object doCall(java.lang.Object r12) {
            /*
                Method dump skipped, instruction units count: 281
                To view this dump add '--comments-level debug' option
            */
            throw new UnsupportedOperationException("Method not decompiled: net.sf.json.groovy.GJson._enhanceJSONObject_closure11.doCall(java.lang.Object):java.lang.Object");
        }
    }

    private static boolean enhanceJSONObject() {
        Class clsClass$ = class$0;
        if (clsClass$ == null) {
            clsClass$ = class$("net.sf.json.groovy.GJson");
            class$0 = clsClass$;
        }
        if (class$groovy$lang$MetaClass == null) {
            class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
        }
        Class clsClass$2 = class$net$sf$json$JSONObject;
        if (clsClass$2 == null) {
            clsClass$2 = class$("net.sf.json.JSONObject");
            class$net$sf$json$JSONObject = clsClass$2;
        }
        if (!DefaultTypeTransformation.booleanUnbox(ScriptBytecodeAdapter.invokeMethodN(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$2, "metaClass"), "methods"), "find", new Object[]{new _enhanceJSONObject_closure10(clsClass$, clsClass$)}))) {
            _enhanceJSONObject_closure11 _enhancejsonobject_closure11 = new _enhanceJSONObject_closure11(clsClass$, clsClass$);
            Class clsClass$3 = class$net$sf$json$JSONObject;
            if (clsClass$3 == null) {
                clsClass$3 = class$("net.sf.json.JSONObject");
                class$net$sf$json$JSONObject = clsClass$3;
            }
            ScriptBytecodeAdapter.setProperty(_enhancejsonobject_closure11, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$3, "metaClass"), "leftShift");
            _enhanceJSONObject_closure12 _enhancejsonobject_closure12 = new _enhanceJSONObject_closure12(clsClass$, clsClass$);
            Class clsClass$4 = class$net$sf$json$JSONObject;
            if (clsClass$4 == null) {
                clsClass$4 = class$("net.sf.json.JSONObject");
                class$net$sf$json$JSONObject = clsClass$4;
            }
            ScriptBytecodeAdapter.setProperty(_enhancejsonobject_closure12, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$4, "metaClass"), "get");
            _enhanceJSONObject_closure13 _enhancejsonobject_closure13 = new _enhanceJSONObject_closure13(clsClass$, clsClass$);
            Class clsClass$5 = class$net$sf$json$JSONObject;
            if (clsClass$5 == null) {
                clsClass$5 = class$("net.sf.json.JSONObject");
                class$net$sf$json$JSONObject = clsClass$5;
            }
            ScriptBytecodeAdapter.setProperty(_enhancejsonobject_closure13, clsClass$, ScriptBytecodeAdapter.getProperty(clsClass$, clsClass$5, "metaClass"), "isJsonEnhanced");
            Boolean bool = Boolean.TRUE;
            Class clsClass$6 = class$java$lang$Boolean;
            if (clsClass$6 == null) {
                clsClass$6 = class$("java.lang.Boolean");
                class$java$lang$Boolean = clsClass$6;
            }
            return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool, clsClass$6));
        }
        Boolean bool2 = Boolean.FALSE;
        Class clsClass$7 = class$java$lang$Boolean;
        if (clsClass$7 == null) {
            clsClass$7 = class$("java.lang.Boolean");
            class$java$lang$Boolean = clsClass$7;
        }
        return DefaultTypeTransformation.booleanUnbox((Boolean) ScriptBytecodeAdapter.castToType(bool2, clsClass$7));
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceJSONObject_closure12 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;
        static /* synthetic */ Class class$net$sf$json$groovy$GJson;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object call(String str, Object obj) {
            Reference reference = new Reference(str);
            Reference reference2 = new Reference(obj);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure12");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{reference.get(), reference2.get()});
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceJSONObject_closure12(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure12");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }

        public Object doCall(String str, Object obj) {
            Reference reference = new Reference(str);
            Reference reference2 = new Reference(obj);
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure12");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            Class clsClass$2 = class$net$sf$json$groovy$GJson;
            if (clsClass$2 == null) {
                clsClass$2 = class$("net.sf.json.groovy.GJson");
                class$net$sf$json$groovy$GJson = clsClass$2;
            }
            Reference reference3 = new Reference(ScriptBytecodeAdapter.invokeMethodN(clsClass$2, ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate"), "opt", new Object[]{reference.get()}));
            if (!DefaultTypeTransformation.booleanUnbox(reference3.get())) {
                Class clsClass$3 = class$net$sf$json$groovy$GJson;
                if (clsClass$3 == null) {
                    clsClass$3 = class$("net.sf.json.groovy.GJson");
                    class$net$sf$json$groovy$GJson = clsClass$3;
                }
                ScriptBytecodeAdapter.invokeMethodN(clsClass$3, ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate"), "element", new Object[]{reference.get(), reference2.get()});
                Class clsClass$4 = class$net$sf$json$groovy$GJson;
                if (clsClass$4 == null) {
                    clsClass$4 = class$("net.sf.json.groovy.GJson");
                    class$net$sf$json$groovy$GJson = clsClass$4;
                }
                reference3.set(ScriptBytecodeAdapter.invokeMethodN(clsClass$4, ScriptBytecodeAdapter.getProperty(clsClass$, this, "delegate"), "get", new Object[]{reference.get()}));
            }
            return reference3.get();
        }
    }

    /* JADX INFO: compiled from: GJson.groovy */
    class _enhanceJSONObject_closure13 extends Closure implements GeneratedClosure {
        static /* synthetic */ Class class$0;
        static /* synthetic */ Class class$groovy$lang$MetaClass;

        static /* synthetic */ Class class$(String str) {
            try {
                return Class.forName(str);
            } catch (ClassNotFoundException e) {
                throw new NoClassDefFoundError(e.getMessage());
            }
        }

        public Object doCall() {
            Class clsClass$ = class$0;
            if (clsClass$ == null) {
                clsClass$ = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure13");
                class$0 = clsClass$;
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return ScriptBytecodeAdapter.invokeMethodOnCurrentN(clsClass$, this, "doCall", new Object[]{null});
        }

        public Object doCall(Object obj) {
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure13");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
            return Boolean.TRUE;
        }

        /* JADX WARN: 'super' call moved to the top of the method (can break code semantics) */
        public _enhanceJSONObject_closure13(Object obj, Object obj2) {
            super(obj, obj2);
            if (class$0 == null) {
                class$0 = class$("net.sf.json.groovy.GJson$_enhanceJSONObject_closure13");
            }
            if (class$groovy$lang$MetaClass == null) {
                class$groovy$lang$MetaClass = class$("groovy.lang.MetaClass");
            }
        }
    }
}
