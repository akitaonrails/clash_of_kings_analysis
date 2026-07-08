package com.fasterxml.jackson.databind.jsonFormatVisitors;

import com.facebook.internal.AnalyticsEvents;
import com.facebook.share.internal.ShareConstants;
import org.jboss.netty.handler.codec.rtsp.RtspHeaders;

/* JADX INFO: loaded from: classes3.dex */
public enum JsonValueFormat {
    DATE_TIME { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.1
        @Override // java.lang.Enum
        public String toString() {
            return "date-time";
        }
    },
    DATE { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.2
        @Override // java.lang.Enum
        public String toString() {
            return "date";
        }
    },
    TIME { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.3
        @Override // java.lang.Enum
        public String toString() {
            return RtspHeaders.Values.TIME;
        }
    },
    UTC_MILLISEC { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.4
        @Override // java.lang.Enum
        public String toString() {
            return "utc-millisec";
        }
    },
    REGEX { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.5
        @Override // java.lang.Enum
        public String toString() {
            return "regex";
        }
    },
    COLOR { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.6
        @Override // java.lang.Enum
        public String toString() {
            return "color";
        }
    },
    STYLE { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.7
        @Override // java.lang.Enum
        public String toString() {
            return AnalyticsEvents.PARAMETER_LIKE_VIEW_STYLE;
        }
    },
    PHONE { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.8
        @Override // java.lang.Enum
        public String toString() {
            return "phone";
        }
    },
    URI { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.9
        @Override // java.lang.Enum
        public String toString() {
            return ShareConstants.MEDIA_URI;
        }
    },
    EMAIL { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.10
        @Override // java.lang.Enum
        public String toString() {
            return "email";
        }
    },
    IP_ADDRESS { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.11
        @Override // java.lang.Enum
        public String toString() {
            return "ip-address";
        }
    },
    IPV6 { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.12
        @Override // java.lang.Enum
        public String toString() {
            return "ipv6";
        }
    },
    HOST_NAME { // from class: com.fasterxml.jackson.databind.jsonFormatVisitors.JsonValueFormat.13
        @Override // java.lang.Enum
        public String toString() {
            return "host-name";
        }
    }
}
