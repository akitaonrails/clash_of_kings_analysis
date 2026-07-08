package com.google.android.gms.internal.gtm;

import com.alibaba.fastjson.asm.Opcodes;
import com.google.android.gms.location.places.Place;
import com.parse.ParseException;
import com.vk.api.sdk.exceptions.VKApiCodes;

/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzaps implements zzbfh {
    FLAG_ANY(0),
    FLAG_IN_LOCAL_LANGUAGE(1),
    FLAG_PREFERRED(2),
    FLAG_OFFICIAL(3),
    FLAG_OBSCURE(4),
    FLAG_ON_SIGNS(5),
    FLAG_EXIT_NAME_NUMBER(81),
    FLAG_EXIT_NAME(1297),
    FLAG_INTERCHANGE_NAME(20753),
    FLAG_EXIT_NUMBER(1298),
    FLAG_INTERCHANGE_NUMBER(20769),
    FLAG_TRANSIT_HEADSIGN(82),
    FLAG_CONNECTS_DIRECTLY(83),
    FLAG_CONNECTS_INDIRECTLY(84),
    FLAG_INTERSECTION_NAME(85),
    FLAG_VANITY(6),
    FLAG_ROUTE_NUMBER(7),
    FLAG_COUNTRY_CODE_2(VKApiCodes.CODE_INVALID_PHOTO_FORMAT),
    FLAG_ABBREVIATED(9),
    FLAG_ID(10),
    FLAG_DESIGNATED_MARKET_AREA_ID(Opcodes.IF_ICMPLT),
    FLAG_IATA_ID(Opcodes.IF_ICMPGT),
    FLAG_ICAO_ID(Opcodes.IF_ICMPLE),
    FLAG_ISO_3166_2(Opcodes.IF_ACMPEQ),
    FLAG_COUNTRY_SPECIFIC_ID(Opcodes.IF_ACMPNE),
    FLAG_LANGUAGE_CODE(Opcodes.GOTO),
    FLAG_TIMEZONE_ID(Opcodes.JSR),
    FLAG_PHONE_NUMBER_PREFIX(Opcodes.RET),
    FLAG_PHONE_NUMBER_AREA_CODE(2705),
    FLAG_TRANSLITERATED(11),
    FLAG_NOT_ON_SIGNS(12),
    FLAG_NOT_IN_LOCAL_LANGUAGE(ParseException.INVALID_SESSION_TOKEN),
    FLAG_ROUNDABOUT_ROUTE(211),
    FLAG_NEVER_DISPLAY(VKApiCodes.CODE_ERROR_WALL_ACCESS_REPLIES),
    FLAG_BICYCLE_ROUTE(213),
    FLAG_MACHINE_GENERATED(215),
    FLAG_SUSPICIOUS(216);

    private static final zzbfi zzL = new zzbfi() { // from class: com.google.android.gms.internal.gtm.zzapq
        @Override // com.google.android.gms.internal.gtm.zzbfi
        public final /* synthetic */ zzbfh zza(int i) {
            return zzaps.zzb(i);
        }
    };
    private final int zzN;

    zzaps(int i) {
        this.zzN = i;
    }

    public static zzaps zzb(int i) {
        if (i == 129) {
            return FLAG_COUNTRY_CODE_2;
        }
        if (i == 161) {
            return FLAG_DESIGNATED_MARKET_AREA_ID;
        }
        if (i == 209) {
            return FLAG_NOT_IN_LOCAL_LANGUAGE;
        }
        if (i == 2705) {
            return FLAG_PHONE_NUMBER_AREA_CODE;
        }
        if (i == 20753) {
            return FLAG_INTERCHANGE_NAME;
        }
        if (i == 20769) {
            return FLAG_INTERCHANGE_NUMBER;
        }
        if (i == 215) {
            return FLAG_MACHINE_GENERATED;
        }
        if (i == 216) {
            return FLAG_SUSPICIOUS;
        }
        if (i == 1297) {
            return FLAG_EXIT_NAME;
        }
        if (i == 1298) {
            return FLAG_EXIT_NUMBER;
        }
        switch (i) {
            case 0:
                return FLAG_ANY;
            case 1:
                return FLAG_IN_LOCAL_LANGUAGE;
            case 2:
                return FLAG_PREFERRED;
            case 3:
                return FLAG_OFFICIAL;
            case 4:
                return FLAG_OBSCURE;
            case 5:
                return FLAG_ON_SIGNS;
            case 6:
                return FLAG_VANITY;
            case 7:
                return FLAG_ROUTE_NUMBER;
            default:
                switch (i) {
                    case 9:
                        return FLAG_ABBREVIATED;
                    case 10:
                        return FLAG_ID;
                    case 11:
                        return FLAG_TRANSLITERATED;
                    case 12:
                        return FLAG_NOT_ON_SIGNS;
                    default:
                        switch (i) {
                            case Place.TYPE_RV_PARK /* 81 */:
                                return FLAG_EXIT_NAME_NUMBER;
                            case Place.TYPE_SCHOOL /* 82 */:
                                return FLAG_TRANSIT_HEADSIGN;
                            case Place.TYPE_SHOE_STORE /* 83 */:
                                return FLAG_CONNECTS_DIRECTLY;
                            case Place.TYPE_SHOPPING_MALL /* 84 */:
                                return FLAG_CONNECTS_INDIRECTLY;
                            case Place.TYPE_SPA /* 85 */:
                                return FLAG_INTERSECTION_NAME;
                            default:
                                switch (i) {
                                    case Opcodes.IF_ICMPGT /* 163 */:
                                        return FLAG_IATA_ID;
                                    case Opcodes.IF_ICMPLE /* 164 */:
                                        return FLAG_ICAO_ID;
                                    case Opcodes.IF_ACMPEQ /* 165 */:
                                        return FLAG_ISO_3166_2;
                                    case Opcodes.IF_ACMPNE /* 166 */:
                                        return FLAG_COUNTRY_SPECIFIC_ID;
                                    case Opcodes.GOTO /* 167 */:
                                        return FLAG_LANGUAGE_CODE;
                                    case Opcodes.JSR /* 168 */:
                                        return FLAG_TIMEZONE_ID;
                                    case Opcodes.RET /* 169 */:
                                        return FLAG_PHONE_NUMBER_PREFIX;
                                    default:
                                        switch (i) {
                                            case 211:
                                                return FLAG_ROUNDABOUT_ROUTE;
                                            case VKApiCodes.CODE_ERROR_WALL_ACCESS_REPLIES /* 212 */:
                                                return FLAG_NEVER_DISPLAY;
                                            case 213:
                                                return FLAG_BICYCLE_ROUTE;
                                            default:
                                                return null;
                                        }
                                }
                        }
                }
        }
    }

    public static zzbfj zzc() {
        return zzapr.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return Integer.toString(this.zzN);
    }

    @Override // com.google.android.gms.internal.gtm.zzbfh
    public final int zza() {
        return this.zzN;
    }
}
