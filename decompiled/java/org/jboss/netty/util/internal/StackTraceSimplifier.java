package org.jboss.netty.util.internal;

import java.util.ArrayList;
import java.util.regex.Pattern;
import org.jboss.netty.util.DebugUtil;

/* JADX INFO: loaded from: classes7.dex */
public class StackTraceSimplifier {
    private static final boolean SIMPLIFY_STACK_TRACE = !DebugUtil.isDebugEnabled();
    private static final Pattern EXCLUDED_STACK_TRACE = Pattern.compile("^org\\.jboss\\.netty\\.(util\\.(ThreadRenamingRunnable)|channel\\.(SimpleChannel(Upstream|Downstream)?Handler|(Default|Static)ChannelPipeline.*))$");

    public static void simplify(Throwable th) {
        if (SIMPLIFY_STACK_TRACE) {
            if (th.getCause() != null) {
                simplify(th.getCause());
            }
            StackTraceElement[] stackTrace = th.getStackTrace();
            if (stackTrace == null || stackTrace.length == 0 || EXCLUDED_STACK_TRACE.matcher(stackTrace[0].getClassName()).matches()) {
                return;
            }
            ArrayList arrayList = new ArrayList(stackTrace.length);
            arrayList.add(stackTrace[0]);
            for (int i = 1; i < stackTrace.length; i++) {
                if (!EXCLUDED_STACK_TRACE.matcher(stackTrace[i].getClassName()).matches()) {
                    arrayList.add(stackTrace[i]);
                }
            }
            th.setStackTrace((StackTraceElement[]) arrayList.toArray(new StackTraceElement[arrayList.size()]));
        }
    }
}
