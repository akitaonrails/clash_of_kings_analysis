package org.jboss.netty.handler.codec.http;

import com.amazon.identity.auth.map.device.token.MAPCookie;
import com.google.android.gms.location.places.Place;
import com.smartfoxserver.v2.protocol.serialization.DefaultObjectDumpFormatter;
import java.util.Date;
import java.util.Iterator;
import java.util.Set;
import java.util.TreeSet;
import kotlin.text.Typography;
import net.sf.json.util.JSONUtils;

/* JADX INFO: loaded from: classes7.dex */
public class CookieEncoder {
    private final Set<Cookie> cookies = new TreeSet();
    private final boolean server;

    public CookieEncoder(boolean z) {
        this.server = z;
    }

    public void addCookie(String str, String str2) {
        this.cookies.add(new DefaultCookie(str, str2));
    }

    public void addCookie(Cookie cookie) {
        this.cookies.add(cookie);
    }

    public String encode() {
        String strEncodeClientSide;
        if (this.server) {
            strEncodeClientSide = encodeServerSide();
        } else {
            strEncodeClientSide = encodeClientSide();
        }
        this.cookies.clear();
        return strEncodeClientSide;
    }

    private String encodeServerSide() {
        StringBuilder sb = new StringBuilder();
        for (Cookie cookie : this.cookies) {
            add(sb, cookie.getName(), cookie.getValue());
            if (cookie.getMaxAge() >= 0) {
                if (cookie.getVersion() == 0) {
                    addUnquoted(sb, "Expires", new CookieDateFormat().format(new Date(System.currentTimeMillis() + (((long) cookie.getMaxAge()) * 1000))));
                } else {
                    add(sb, "Max-Age", cookie.getMaxAge());
                }
            }
            if (cookie.getPath() != null) {
                if (cookie.getVersion() > 0) {
                    add(sb, MAPCookie.KEY_PATH, cookie.getPath());
                } else {
                    addUnquoted(sb, MAPCookie.KEY_PATH, cookie.getPath());
                }
            }
            if (cookie.getDomain() != null) {
                if (cookie.getVersion() > 0) {
                    add(sb, MAPCookie.KEY_DOMAIN, cookie.getDomain());
                } else {
                    addUnquoted(sb, MAPCookie.KEY_DOMAIN, cookie.getDomain());
                }
            }
            if (cookie.isSecure()) {
                sb.append(MAPCookie.KEY_SECURE);
                sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
            }
            if (cookie.isHttpOnly()) {
                sb.append("HTTPOnly");
                sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
            }
            if (cookie.getVersion() >= 1) {
                if (cookie.getComment() != null) {
                    add(sb, MAPCookie.KEY_COMMENT, cookie.getComment());
                }
                add(sb, "Version", 1);
                if (cookie.getCommentUrl() != null) {
                    addQuoted(sb, "CommentURL", cookie.getCommentUrl());
                }
                if (!cookie.getPorts().isEmpty()) {
                    sb.append("Port");
                    sb.append('=');
                    sb.append(Typography.quote);
                    Iterator<Integer> it = cookie.getPorts().iterator();
                    while (it.hasNext()) {
                        sb.append(it.next().intValue());
                        sb.append(',');
                    }
                    sb.setCharAt(sb.length() - 1, Typography.quote);
                    sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
                }
                if (cookie.isDiscard()) {
                    sb.append("Discard");
                    sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
                }
            }
        }
        sb.setLength(sb.length() - 1);
        return sb.toString();
    }

    private String encodeClientSide() {
        StringBuilder sb = new StringBuilder();
        for (Cookie cookie : this.cookies) {
            if (cookie.getVersion() >= 1) {
                add(sb, "$Version", 1);
            }
            add(sb, cookie.getName(), cookie.getValue());
            if (cookie.getPath() != null) {
                add(sb, "$Path", cookie.getPath());
            }
            if (cookie.getDomain() != null) {
                add(sb, "$Domain", cookie.getDomain());
            }
            if (cookie.getVersion() >= 1 && !cookie.getPorts().isEmpty()) {
                sb.append('$');
                sb.append("Port");
                sb.append('=');
                sb.append(Typography.quote);
                Iterator<Integer> it = cookie.getPorts().iterator();
                while (it.hasNext()) {
                    sb.append(it.next().intValue());
                    sb.append(',');
                }
                sb.setCharAt(sb.length() - 1, Typography.quote);
                sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
            }
        }
        sb.setLength(sb.length() - 1);
        return sb.toString();
    }

    private static void add(StringBuilder sb, String str, String str2) {
        if (str2 == null) {
            addQuoted(sb, str, "");
            return;
        }
        for (int i = 0; i < str2.length(); i++) {
            char cCharAt = str2.charAt(i);
            if (cCharAt != '\t' && cCharAt != ' ' && cCharAt != '\"' && cCharAt != ',' && cCharAt != '/' && cCharAt != '{' && cCharAt != '}' && cCharAt != '(' && cCharAt != ')') {
                switch (cCharAt) {
                    case ':':
                    case ';':
                    case '<':
                    case '=':
                    case Place.TYPE_MOSQUE /* 62 */:
                    case '?':
                    case '@':
                        break;
                    default:
                        switch (cCharAt) {
                            case Place.TYPE_TAXI_STAND /* 91 */:
                            case Place.TYPE_TRAIN_STATION /* 92 */:
                            case Place.TYPE_TRAVEL_AGENCY /* 93 */:
                                break;
                            default:
                                break;
                        }
                        break;
                }
            }
            addQuoted(sb, str, str2);
            return;
        }
        addUnquoted(sb, str, str2);
    }

    private static void addUnquoted(StringBuilder sb, String str, String str2) {
        sb.append(str);
        sb.append('=');
        sb.append(str2);
        sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
    }

    private static void addQuoted(StringBuilder sb, String str, String str2) {
        if (str2 == null) {
            str2 = "";
        }
        sb.append(str);
        sb.append('=');
        sb.append(Typography.quote);
        sb.append(str2.replace("\\", "\\\\").replace(JSONUtils.DOUBLE_QUOTE, "\\\""));
        sb.append(Typography.quote);
        sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
    }

    private static void add(StringBuilder sb, String str, int i) {
        sb.append(str);
        sb.append('=');
        sb.append(i);
        sb.append(DefaultObjectDumpFormatter.TOKEN_DIVIDER);
    }
}
