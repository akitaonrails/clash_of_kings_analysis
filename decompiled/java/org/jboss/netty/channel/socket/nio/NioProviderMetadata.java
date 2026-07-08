package org.jboss.netty.channel.socket.nio;

import java.io.IOException;
import java.nio.channels.SelectionKey;
import java.nio.channels.Selector;
import java.nio.channels.spi.SelectorProvider;
import java.util.Iterator;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.jboss.netty.logging.InternalLogger;
import org.jboss.netty.logging.InternalLoggerFactory;
import org.jboss.netty.util.internal.SystemPropertyUtil;

/* JADX INFO: loaded from: classes7.dex */
class NioProviderMetadata {
    static final int CONSTRAINT_LEVEL;
    private static final String CONSTRAINT_LEVEL_PROPERTY = "org.jboss.netty.channel.socket.nio.constraintLevel";
    private static final String OLD_CONSTRAINT_LEVEL_PROPERTY = "java.nio.channels.spi.constraintLevel";
    static final InternalLogger logger;

    static {
        InternalLogger internalLoggerFactory = InternalLoggerFactory.getInstance((Class<?>) NioProviderMetadata.class);
        logger = internalLoggerFactory;
        int iDetectConstraintLevelFromSystemProperties = -1;
        int i = SystemPropertyUtil.get(CONSTRAINT_LEVEL_PROPERTY, -1);
        if (i < 0 || i > 2) {
            i = SystemPropertyUtil.get(OLD_CONSTRAINT_LEVEL_PROPERTY, -1);
            if (i >= 0 && i <= 2) {
                internalLoggerFactory.warn("System property 'java.nio.channels.spi.constraintLevel' has been deprecated.  Use 'org.jboss.netty.channel.socket.nio.constraintLevel' instead.");
                iDetectConstraintLevelFromSystemProperties = i;
            }
        } else {
            iDetectConstraintLevelFromSystemProperties = i;
        }
        if (iDetectConstraintLevelFromSystemProperties >= 0) {
            internalLoggerFactory.debug("Setting the NIO constraint level to: " + iDetectConstraintLevelFromSystemProperties);
        }
        if (iDetectConstraintLevelFromSystemProperties < 0) {
            iDetectConstraintLevelFromSystemProperties = detectConstraintLevelFromSystemProperties();
            if (iDetectConstraintLevelFromSystemProperties < 0) {
                internalLoggerFactory.debug("Couldn't determine the NIO constraint level from the system properties; using the safest level (2)");
                iDetectConstraintLevelFromSystemProperties = 2;
            } else if (iDetectConstraintLevelFromSystemProperties != 0) {
                internalLoggerFactory.info("Using the autodetected NIO constraint level: " + iDetectConstraintLevelFromSystemProperties + " (Use better NIO provider for better performance)");
            } else {
                internalLoggerFactory.debug("Using the autodetected NIO constraint level: " + iDetectConstraintLevelFromSystemProperties);
            }
        }
        CONSTRAINT_LEVEL = iDetectConstraintLevelFromSystemProperties;
        if (iDetectConstraintLevelFromSystemProperties < 0 || iDetectConstraintLevelFromSystemProperties > 2) {
            throw new Error("Unexpected NIO constraint level: " + iDetectConstraintLevelFromSystemProperties + ", please report this error.");
        }
    }

    private static int detectConstraintLevelFromSystemProperties() {
        String name;
        String str = SystemPropertyUtil.get("java.specification.version");
        String str2 = SystemPropertyUtil.get("java.vm.info", "");
        String str3 = SystemPropertyUtil.get("os.name");
        String str4 = SystemPropertyUtil.get("java.vm.vendor");
        try {
            name = SelectorProvider.provider().getClass().getName();
        } catch (Exception unused) {
            name = null;
        }
        if (str != null && str3 != null && str4 != null && name != null) {
            String lowerCase = str3.toLowerCase();
            String lowerCase2 = str4.toLowerCase();
            if (lowerCase2.indexOf("sun") >= 0) {
                if (lowerCase.indexOf("linux") >= 0) {
                    if (name.equals("sun.nio.ch.EPollSelectorProvider") || name.equals("sun.nio.ch.PollSelectorProvider")) {
                        return 0;
                    }
                } else if (lowerCase.indexOf("windows") >= 0) {
                    if (name.equals("sun.nio.ch.WindowsSelectorProvider")) {
                        return 0;
                    }
                } else if ((lowerCase.indexOf("sun") >= 0 || lowerCase.indexOf("solaris") >= 0) && name.equals("sun.nio.ch.DevPollSelectorProvider")) {
                    return 0;
                }
            } else if (lowerCase2.indexOf("apple") >= 0) {
                if (lowerCase.indexOf("mac") >= 0 && lowerCase.indexOf("os") >= 0 && name.equals("sun.nio.ch.KQueueSelectorProvider")) {
                    return 0;
                }
            } else if (lowerCase2.indexOf("ibm") >= 0) {
                if (lowerCase.indexOf("linux") >= 0 || lowerCase.indexOf("aix") >= 0) {
                    if (str.equals("1.5") || str.matches("^1\\.5\\D.*$")) {
                        if (name.equals("sun.nio.ch.PollSelectorProvider")) {
                            return 1;
                        }
                    } else if (str.equals("1.6") || str.matches("^1\\.6\\D.*$")) {
                        Matcher matcher = Pattern.compile("(?:^|[^0-9])([2-9][0-9]{3}(?:0[1-9]|1[0-2])(?:0[1-9]|[12][0-9]|3[01]))(?:$|[^0-9])").matcher(str2);
                        if (matcher.find()) {
                            if (Long.parseLong(matcher.group(1)) < 20081105) {
                                return 2;
                            }
                            if (name.equals("sun.nio.ch.EPollSelectorProvider")) {
                                return 0;
                            }
                            if (name.equals("sun.nio.ch.PollSelectorProvider")) {
                                return 1;
                            }
                        }
                    }
                }
            } else if (lowerCase2.indexOf("bea") >= 0 || lowerCase2.indexOf("oracle") >= 0) {
                if (lowerCase.indexOf("linux") >= 0) {
                    if (name.equals("sun.nio.ch.EPollSelectorProvider") || name.equals("sun.nio.ch.PollSelectorProvider")) {
                        return 0;
                    }
                } else if (lowerCase.indexOf("windows") >= 0 && name.equals("sun.nio.ch.WindowsSelectorProvider")) {
                    return 0;
                }
            } else if (lowerCase2.indexOf("apache") >= 0 && name.equals("org.apache.harmony.nio.internal.SelectorProviderImpl")) {
                return 1;
            }
        }
        return -1;
    }

    private static final class ConstraintLevelAutodetector {
        ConstraintLevelAutodetector() {
        }

        /* JADX WARN: Code restructure failed: missing block: B:20:0x0068, code lost:
        
            if (r9 >= r10) goto L169;
         */
        /* JADX WARN: Code restructure failed: missing block: B:22:0x006c, code lost:
        
            if (r8.selecting != false) goto L142;
         */
        /* JADX WARN: Code restructure failed: missing block: B:23:0x006e, code lost:
        
            java.lang.Thread.yield();
         */
        /* JADX WARN: Code restructure failed: missing block: B:25:0x0072, code lost:
        
            java.lang.Thread.sleep(50);
         */
        /* JADX WARN: Code restructure failed: missing block: B:40:0x00a6, code lost:
        
            r9 = 1;
         */
        /*
            Code decompiled incorrectly, please refer to instructions dump.
            To view partially-correct add '--show-bad-code' argument
        */
        int autodetect() {
            /*
                Method dump skipped, instruction units count: 381
                To view this dump add '--comments-level debug' option
            */
            throw new UnsupportedOperationException("Method not decompiled: org.jboss.netty.channel.socket.nio.NioProviderMetadata.ConstraintLevelAutodetector.autodetect():int");
        }
    }

    private static final class SelectorLoop implements Runnable {
        volatile boolean done;
        volatile boolean selecting;
        final Selector selector = Selector.open();

        SelectorLoop() throws IOException {
        }

        @Override // java.lang.Runnable
        public void run() {
            while (!this.done) {
                synchronized (this) {
                }
                try {
                    this.selecting = true;
                    try {
                        this.selector.select(1000L);
                        this.selecting = false;
                        Set<SelectionKey> setSelectedKeys = this.selector.selectedKeys();
                        Iterator<SelectionKey> it = setSelectedKeys.iterator();
                        while (it.hasNext()) {
                            it.next().interestOps(0);
                        }
                        setSelectedKeys.clear();
                    } catch (Throwable th) {
                        this.selecting = false;
                        throw th;
                    }
                } catch (IOException e) {
                    NioProviderMetadata.logger.warn("Failed to wait for a temporary selector.", e);
                }
            }
        }
    }

    public static void main(String[] strArr) throws Exception {
        for (Map.Entry entry : System.getProperties().entrySet()) {
            System.out.println(entry.getKey() + ": " + entry.getValue());
        }
        System.out.println();
        System.out.println("Hard-coded Constraint Level: " + CONSTRAINT_LEVEL);
        System.out.println("Auto-detected Constraint Level: " + new ConstraintLevelAutodetector().autodetect());
    }

    private NioProviderMetadata() {
    }
}
