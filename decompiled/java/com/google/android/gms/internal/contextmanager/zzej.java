package com.google.android.gms.internal.contextmanager;

import com.alibaba.fastjson.asm.Opcodes;
import com.elex.optc.log.Utils;
import com.google.android.gms.cast.MediaError;
import com.google.android.gms.games.GamesActivityResultCodes;
import com.google.android.gms.location.places.Place;
import com.parse.ParseException;
import com.vk.api.sdk.exceptions.VKApiCodes;
import kotlin.text.Typography;
import org.cocos2dx.lib.Cocos2dxHandler;

/* JADX INFO: compiled from: com.google.android.gms:play-services-awareness@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public enum zzej implements zzmh {
    UNKNOWN_CONTEXT_NAME(0),
    USER_LOCATION(1),
    USER_LOCATION_FAMILIARITY(2),
    USER_LOCATION_FORECAST(3),
    MAPS_VIEWPORT(4),
    MAPS_VIEWPORT_FAMILIARITY(5),
    DETECTED_ACTIVITY(6),
    SCREEN(7),
    POWER_CONNECTION(8),
    TRUST_SIGNAL(9),
    TRUST_DECISION(10),
    EXPERIMENTAL1_UPLOAD_RESTRICTED(11),
    EXPERIMENTAL2_UPLOAD_OK(12),
    EXPERIMENTAL3_UPLOAD_OK(13),
    SNAPPED_TO_ROAD_LOCATION(14),
    SEMANTIC_STATE(15),
    TRAVEL(16),
    WIFI_SCAN(17),
    PLACES(18),
    CALENDAR_EVENT(19),
    RUNNING_APPS(20),
    CONTENT_INTERESTS(21),
    CAST_EVENT(22),
    PLACE_INTERESTS(23),
    AUDIO_STATE(24),
    PHONE_LOCK(25),
    DETECTED_BEACON(26),
    NETWORK_STATE(27),
    RECENT_VISITS(28),
    SNAPPED_PLACES(29),
    SNAPPED_CITY(30),
    WEATHER(31),
    WANDER_STATE(32),
    PROVIDER_AFFINITIES(34),
    ROUTINES(35),
    DAY_ATTRIBUTES(36),
    PHONE_CALL(37),
    PROXIMITY_DISTANCE(38),
    INSTALLED_APPS(39),
    SHOPPING(40),
    PERSONAS(41),
    LANGUAGES(42),
    SUN_STATE(43),
    DEMOGRAPHICS(44),
    TIME_PROPERTY(45),
    DESTINATION_PREDICTION(46),
    PARKING_LOCATIONS(47),
    USER_VELOCITY(48),
    PERSONAL_INTELLIGENCE(49),
    QUERY_PIVOT(50),
    PROACTIVE_INTENTS(51),
    XGEO_HEADER(52),
    DISTILL_LOCATION_PROFILE(53),
    USER_EMBEDDING(54),
    WEATHER_INTERNAL(55),
    INTEREST_ENTITY_EMBEDDINGS(56),
    INDOOR_OUTDOOR(57),
    VASCO_TASK_SUGGESTIONS(58),
    DND_MODE(59),
    CURRENT_PLACES(60),
    AWARE_PROFILE(61),
    DEVICE_LOCALE(62),
    ACTIVITY_TIMELINE(63),
    MAPS_NAVIGATION_STATE(67),
    SEARCH_DEVICE(68),
    GEO_NOTIFICATION_SCORES(70),
    INTEREST_ENTITY_SIMILARITY(71),
    CONTENT_CONSUMPTION(73),
    SEMANTIC_LOCATION(74),
    LOCATION_CONTEXT(75),
    SEARCH_INPUT_METHOD(76),
    KE_PARAMS(77),
    PRODUCT_USER_STATE(78),
    ACTIVITY_TRANSPOSE(79),
    SEARCH_UGC_INTERESTS(80),
    ON_COMMUTE(81),
    USER_RELATION_TO_PLACES(82),
    DISCOVER_ACTIONS_PROFILE(84),
    RELATED_ACTIVITY(85),
    STATEFUL_ACTIVITY_RECOMMENDED(86),
    STATEFUL_ACTIVITY_RELATED(87),
    STATEFUL_ACTIVITY_RENDERABLE(88),
    STATEFUL_TASK_ACTIVE(89),
    STATEFUL_TASK_RELATED(90),
    STATEFUL_TASK(128),
    STATEFUL_TASK_ACTIVITY_CARD(130),
    STATEFUL_TASK_DISCOVER(131),
    STATEFUL_TASK_TASK_HUB(ParseException.DUPLICATE_VALUE),
    STATEFUL_TASK_PREMIUM_ASSISTANT(ParseException.SCRIPT_ERROR),
    STATEFUL_TASK_NOTIFICATIONS(ParseException.VALIDATION_ERROR),
    WIFI_CONNECTION_STATE(91),
    GEO_UGC_MOTIVATION(92),
    SEARCH_SUGGEST_STATE(93),
    GEO_MERCHANT_IDENTIFICATION_STATE(94),
    SHERLOCK_AFFINITY(95),
    USER_ACTIVITY_COUNTS(96),
    SHOPPING_PREFERENCE_PROFILE(97),
    GOG_CONTRIBUTOR_PROFILE(98),
    CROSSPATH_REPRESENTATIVE_ITEMS(99),
    ENTITY_HISTORY(100),
    DISCOVER_USER_ACTIONS_PROFILE(101),
    LOCAL_ADS_ENTITY_PREFERENCES(102),
    MERCHANT_CLICK_COUNTS(103),
    GOG_CAMEO_VIEWS(104),
    DAILY_SUN_COUNTS(105),
    ASSISTANT_RECIPE_USER_EMBEDDINGS(106),
    CORE_INTEREST_EMBEDDINGS(107),
    EVENT_USER_EMBEDDINGS(108),
    PODCAST_USER_EMBEDDINGS(109),
    LONG_TERM_INTEREST_EMBEDDINGS(MediaError.DetailedErrorCode.SOURCE_BUFFER_FAILURE),
    HORIZONTAL_USER_EMBEDDINGS(135),
    MONET_ONLINE_EMBEDDINGS(138),
    TVM_TIMELINE_SIGNALS_FEATURES(ParseException.INCORRECT_TYPE),
    DISCOVER_QUALIA_PROFILE(ParseException.INVALID_CHANNEL_NAME),
    NEWS_QUALIA_PROFILE(127),
    DISCOVER_MONET_EMBEDDINGS_FEATURES(VKApiCodes.CODE_INVALID_USER_IDENTIFIER),
    DISCOVER_MONET_PILOT_EMBEDDINGS_FEATURES(144),
    W2W_CLICKS(114),
    W2W_STATEFULNESS(Opcodes.IINC),
    RECOMEDIA_TVM_USER_EMBEDDINGS(ParseException.PUSH_MISCONFIGURED),
    RECOMEDIA_BOOKS_USER_EMBEDDINGS(136),
    UMP_IMPLICIT_WATCH(ParseException.OBJECT_TOO_LARGE),
    HOBBES_DEEP_TRENDS_IDLE_USER_EMBEDDINGS(117),
    HOBBES_DEEP_TRENDS_FABLE_USER_EMBEDDINGS(118),
    AGA_CHURN_PREVENTION_MODEL(ParseException.OPERATION_FORBIDDEN),
    USER_ACTIVITY_STORE_ON_EVERGREEN_CONTENT(ParseException.CACHE_MISS),
    VIEW_DEMOTION_AGGREGATES(ParseException.INVALID_EMAIL_ADDRESS),
    SHOPPING_PROPERTY_USER_TIMELINE(ParseException.INVALID_NESTED_KEY),
    GROWTH_FACTORS_OPA_CHURN_MODEL(ParseException.INVALID_FILE_NAME),
    LOCAL_ADS_CHAIN_ENTITY_PREFERENCES(ParseException.INVALID_ACL),
    QUALIA_ONLINE_PROFILE(126),
    BOOKS_TIMELINE_SIGNALS_FEATURES(VKApiCodes.CODE_INVALID_PHOTO_FORMAT),
    HANDBAG_PERSONALIZED_ENTITIES(133),
    LOCAL_ADS_HISTORICAL_ENTITY_PREFERENCES(134),
    DEEP_NOW_CONTEXT_FEATURES(139),
    HOTEL_HOBBES_USER_EMBEDDINGS(140),
    PETACAT_ONLINE_PROFILE(143),
    USER_LOCATION_FAMILIARITY_MODEL(10000),
    HOTWORD_SPEAKER_MODEL(10001),
    UDC_FOOTPRINTS_SETTINGS_MODEL(10002),
    SAFE_LOCATION_MODEL(GamesActivityResultCodes.RESULT_LICENSE_FAILED),
    PERSONALIZED_PLACES(GamesActivityResultCodes.RESULT_APP_MISCONFIGURED),
    ALIASED_PLACES(10005),
    CONTEXT_DELTA(GamesActivityResultCodes.RESULT_NETWORK_FAILURE),
    LOCALE_BASED_TIME_MODEL(10007),
    FENCE_FEEDBACK(10008),
    FENCE_STATE(10009),
    DOMAIN_INTERESTS(10011),
    LOCALLY_PRODUCED_BLOCK_START_MARKER(10999),
    UNSPECIFIED_LOCAL_CONTEXT0(11000),
    UNSPECIFIED_LOCAL_CONTEXT1(11001),
    UNSPECIFIED_LOCAL_CONTEXT2(11002),
    UNSPECIFIED_LOCAL_CONTEXT3(11003),
    UNSPECIFIED_LOCAL_CONTEXT4(11004),
    UNSPECIFIED_LOCAL_CONTEXT5(11005),
    UNSPECIFIED_LOCAL_CONTEXT6(11006),
    UNSPECIFIED_LOCAL_CONTEXT7(11007),
    UNSPECIFIED_LOCAL_CONTEXT8(11008),
    UNSPECIFIED_LOCAL_CONTEXT9(11009),
    BACKEND_PRODUCED_BLOCK_START_MARKER(11999),
    UNSPECIFIED_BACKEND_CONTEXT0(12000),
    UNSPECIFIED_BACKEND_CONTEXT1(12001),
    UNSPECIFIED_BACKEND_CONTEXT2(12002),
    UNSPECIFIED_BACKEND_CONTEXT3(12003),
    UNSPECIFIED_BACKEND_CONTEXT4(12004),
    UNSPECIFIED_BACKEND_CONTEXT5(12005),
    UNSPECIFIED_BACKEND_CONTEXT6(12006),
    UNSPECIFIED_BACKEND_CONTEXT7(12007),
    UNSPECIFIED_BACKEND_CONTEXT8(12008),
    UNSPECIFIED_BACKEND_CONTEXT9(12009),
    DUMMY_EXPERIMENTAL_AUTO_RW_MARKER(Cocos2dxHandler.HADNLER_RESET_FRONTIMAGE),
    DUMMY_EXPERIMENTAL_AUTO_RW_1(100000);

    private static final zzmi<zzej> zzcq = new zzmi<zzej>() { // from class: com.google.android.gms.internal.contextmanager.zzeh
    };
    private final int zzcs;

    zzej(int i) {
        this.zzcs = i;
    }

    public static zzej zzb(int i) {
        if (i == 67) {
            return MAPS_NAVIGATION_STATE;
        }
        if (i == 68) {
            return SEARCH_DEVICE;
        }
        if (i == 70) {
            return GEO_NOTIFICATION_SCORES;
        }
        if (i == 71) {
            return INTEREST_ENTITY_SIMILARITY;
        }
        switch (i) {
            case 0:
                return UNKNOWN_CONTEXT_NAME;
            case 1:
                return USER_LOCATION;
            case 2:
                return USER_LOCATION_FAMILIARITY;
            case 3:
                return USER_LOCATION_FORECAST;
            case 4:
                return MAPS_VIEWPORT;
            case 5:
                return MAPS_VIEWPORT_FAMILIARITY;
            case 6:
                return DETECTED_ACTIVITY;
            case 7:
                return SCREEN;
            case 8:
                return POWER_CONNECTION;
            case 9:
                return TRUST_SIGNAL;
            case 10:
                return TRUST_DECISION;
            case 11:
                return EXPERIMENTAL1_UPLOAD_RESTRICTED;
            case 12:
                return EXPERIMENTAL2_UPLOAD_OK;
            case 13:
                return EXPERIMENTAL3_UPLOAD_OK;
            case 14:
                return SNAPPED_TO_ROAD_LOCATION;
            case 15:
                return SEMANTIC_STATE;
            case 16:
                return TRAVEL;
            case 17:
                return WIFI_SCAN;
            case 18:
                return PLACES;
            case 19:
                return CALENDAR_EVENT;
            case 20:
                return RUNNING_APPS;
            case 21:
                return CONTENT_INTERESTS;
            case 22:
                return CAST_EVENT;
            case 23:
                return PLACE_INTERESTS;
            case 24:
                return AUDIO_STATE;
            case 25:
                return PHONE_LOCK;
            case 26:
                return DETECTED_BEACON;
            case 27:
                return NETWORK_STATE;
            case 28:
                return RECENT_VISITS;
            case 29:
                return SNAPPED_PLACES;
            case 30:
                return SNAPPED_CITY;
            case 31:
                return WEATHER;
            case 32:
                return WANDER_STATE;
            default:
                switch (i) {
                    case 34:
                        return PROVIDER_AFFINITIES;
                    case 35:
                        return ROUTINES;
                    case 36:
                        return DAY_ATTRIBUTES;
                    case 37:
                        return PHONE_CALL;
                    case 38:
                        return PROXIMITY_DISTANCE;
                    case 39:
                        return INSTALLED_APPS;
                    case 40:
                        return SHOPPING;
                    case 41:
                        return PERSONAS;
                    case 42:
                        return LANGUAGES;
                    case 43:
                        return SUN_STATE;
                    case 44:
                        return DEMOGRAPHICS;
                    case 45:
                        return TIME_PROPERTY;
                    case 46:
                        return DESTINATION_PREDICTION;
                    case 47:
                        return PARKING_LOCATIONS;
                    case 48:
                        return USER_VELOCITY;
                    case 49:
                        return PERSONAL_INTELLIGENCE;
                    case 50:
                        return QUERY_PIVOT;
                    case 51:
                        return PROACTIVE_INTENTS;
                    case 52:
                        return XGEO_HEADER;
                    case 53:
                        return DISTILL_LOCATION_PROFILE;
                    case 54:
                        return USER_EMBEDDING;
                    case 55:
                        return WEATHER_INTERNAL;
                    case 56:
                        return INTEREST_ENTITY_EMBEDDINGS;
                    case 57:
                        return INDOOR_OUTDOOR;
                    case 58:
                        return VASCO_TASK_SUGGESTIONS;
                    case 59:
                        return DND_MODE;
                    case 60:
                        return CURRENT_PLACES;
                    case 61:
                        return AWARE_PROFILE;
                    case Place.TYPE_MOSQUE /* 62 */:
                        return DEVICE_LOCALE;
                    case 63:
                        return ACTIVITY_TIMELINE;
                    default:
                        switch (i) {
                            case Place.TYPE_PHYSIOTHERAPIST /* 73 */:
                                return CONTENT_CONSUMPTION;
                            case Place.TYPE_PLACE_OF_WORSHIP /* 74 */:
                                return SEMANTIC_LOCATION;
                            case Place.TYPE_PLUMBER /* 75 */:
                                return LOCATION_CONTEXT;
                            case 76:
                                return SEARCH_INPUT_METHOD;
                            case Place.TYPE_POST_OFFICE /* 77 */:
                                return KE_PARAMS;
                            case Place.TYPE_REAL_ESTATE_AGENCY /* 78 */:
                                return PRODUCT_USER_STATE;
                            case Place.TYPE_RESTAURANT /* 79 */:
                                return ACTIVITY_TRANSPOSE;
                            case 80:
                                return SEARCH_UGC_INTERESTS;
                            case Place.TYPE_RV_PARK /* 81 */:
                                return ON_COMMUTE;
                            case Place.TYPE_SCHOOL /* 82 */:
                                return USER_RELATION_TO_PLACES;
                            default:
                                switch (i) {
                                    case Place.TYPE_SHOPPING_MALL /* 84 */:
                                        return DISCOVER_ACTIONS_PROFILE;
                                    case Place.TYPE_SPA /* 85 */:
                                        return RELATED_ACTIVITY;
                                    case 86:
                                        return STATEFUL_ACTIVITY_RECOMMENDED;
                                    case 87:
                                        return STATEFUL_ACTIVITY_RELATED;
                                    case 88:
                                        return STATEFUL_ACTIVITY_RENDERABLE;
                                    case 89:
                                        return STATEFUL_TASK_ACTIVE;
                                    case 90:
                                        return STATEFUL_TASK_RELATED;
                                    case Place.TYPE_TAXI_STAND /* 91 */:
                                        return WIFI_CONNECTION_STATE;
                                    case Place.TYPE_TRAIN_STATION /* 92 */:
                                        return GEO_UGC_MOTIVATION;
                                    case Place.TYPE_TRAVEL_AGENCY /* 93 */:
                                        return SEARCH_SUGGEST_STATE;
                                    case Place.TYPE_UNIVERSITY /* 94 */:
                                        return GEO_MERCHANT_IDENTIFICATION_STATE;
                                    case Place.TYPE_VETERINARY_CARE /* 95 */:
                                        return SHERLOCK_AFFINITY;
                                    case 96:
                                        return USER_ACTIVITY_COUNTS;
                                    case Opcodes.LADD /* 97 */:
                                        return SHOPPING_PREFERENCE_PROFILE;
                                    case 98:
                                        return GOG_CONTRIBUTOR_PROFILE;
                                    case Utils.NETWORK_OTHER /* 99 */:
                                        return CROSSPATH_REPRESENTATIVE_ITEMS;
                                    case 100:
                                        return ENTITY_HISTORY;
                                    case 101:
                                        return DISCOVER_USER_ACTIONS_PROFILE;
                                    case 102:
                                        return LOCAL_ADS_ENTITY_PREFERENCES;
                                    case 103:
                                        return MERCHANT_CLICK_COUNTS;
                                    case 104:
                                        return GOG_CAMEO_VIEWS;
                                    case 105:
                                        return DAILY_SUN_COUNTS;
                                    case 106:
                                        return ASSISTANT_RECIPE_USER_EMBEDDINGS;
                                    case 107:
                                        return CORE_INTEREST_EMBEDDINGS;
                                    case 108:
                                        return EVENT_USER_EMBEDDINGS;
                                    case 109:
                                        return PODCAST_USER_EMBEDDINGS;
                                    case MediaError.DetailedErrorCode.SOURCE_BUFFER_FAILURE /* 110 */:
                                        return LONG_TERM_INTEREST_EMBEDDINGS;
                                    case ParseException.INCORRECT_TYPE /* 111 */:
                                        return TVM_TIMELINE_SIGNALS_FEATURES;
                                    case ParseException.INVALID_CHANNEL_NAME /* 112 */:
                                        return DISCOVER_QUALIA_PROFILE;
                                    case VKApiCodes.CODE_INVALID_USER_IDENTIFIER /* 113 */:
                                        return DISCOVER_MONET_EMBEDDINGS_FEATURES;
                                    case 114:
                                        return W2W_CLICKS;
                                    case ParseException.PUSH_MISCONFIGURED /* 115 */:
                                        return RECOMEDIA_TVM_USER_EMBEDDINGS;
                                    case ParseException.OBJECT_TOO_LARGE /* 116 */:
                                        return UMP_IMPLICIT_WATCH;
                                    case 117:
                                        return HOBBES_DEEP_TRENDS_IDLE_USER_EMBEDDINGS;
                                    case 118:
                                        return HOBBES_DEEP_TRENDS_FABLE_USER_EMBEDDINGS;
                                    case ParseException.OPERATION_FORBIDDEN /* 119 */:
                                        return AGA_CHURN_PREVENTION_MODEL;
                                    case ParseException.CACHE_MISS /* 120 */:
                                        return USER_ACTIVITY_STORE_ON_EVERGREEN_CONTENT;
                                    case ParseException.INVALID_NESTED_KEY /* 121 */:
                                        return SHOPPING_PROPERTY_USER_TIMELINE;
                                    case ParseException.INVALID_FILE_NAME /* 122 */:
                                        return GROWTH_FACTORS_OPA_CHURN_MODEL;
                                    case ParseException.INVALID_ACL /* 123 */:
                                        return LOCAL_ADS_CHAIN_ENTITY_PREFERENCES;
                                    case 10011:
                                        return DOMAIN_INTERESTS;
                                    case Cocos2dxHandler.HADNLER_RESET_FRONTIMAGE /* 99999 */:
                                        return DUMMY_EXPERIMENTAL_AUTO_RW_MARKER;
                                    case 100000:
                                        return DUMMY_EXPERIMENTAL_AUTO_RW_1;
                                    default:
                                        switch (i) {
                                            case ParseException.INVALID_EMAIL_ADDRESS /* 125 */:
                                                return VIEW_DEMOTION_AGGREGATES;
                                            case 126:
                                                return QUALIA_ONLINE_PROFILE;
                                            case 127:
                                                return NEWS_QUALIA_PROFILE;
                                            case 128:
                                                return STATEFUL_TASK;
                                            case VKApiCodes.CODE_INVALID_PHOTO_FORMAT /* 129 */:
                                                return BOOKS_TIMELINE_SIGNALS_FEATURES;
                                            case 130:
                                                return STATEFUL_TASK_ACTIVITY_CARD;
                                            case 131:
                                                return STATEFUL_TASK_DISCOVER;
                                            case Opcodes.IINC /* 132 */:
                                                return W2W_STATEFULNESS;
                                            case 133:
                                                return HANDBAG_PERSONALIZED_ENTITIES;
                                            case 134:
                                                return LOCAL_ADS_HISTORICAL_ENTITY_PREFERENCES;
                                            case 135:
                                                return HORIZONTAL_USER_EMBEDDINGS;
                                            case 136:
                                                return RECOMEDIA_BOOKS_USER_EMBEDDINGS;
                                            case ParseException.DUPLICATE_VALUE /* 137 */:
                                                return STATEFUL_TASK_TASK_HUB;
                                            case 138:
                                                return MONET_ONLINE_EMBEDDINGS;
                                            case 139:
                                                return DEEP_NOW_CONTEXT_FEATURES;
                                            case 140:
                                                return HOTEL_HOBBES_USER_EMBEDDINGS;
                                            case ParseException.SCRIPT_ERROR /* 141 */:
                                                return STATEFUL_TASK_PREMIUM_ASSISTANT;
                                            case ParseException.VALIDATION_ERROR /* 142 */:
                                                return STATEFUL_TASK_NOTIFICATIONS;
                                            case 143:
                                                return PETACAT_ONLINE_PROFILE;
                                            case 144:
                                                return DISCOVER_MONET_PILOT_EMBEDDINGS_FEATURES;
                                            default:
                                                switch (i) {
                                                    case 10000:
                                                        return USER_LOCATION_FAMILIARITY_MODEL;
                                                    case 10001:
                                                        return HOTWORD_SPEAKER_MODEL;
                                                    case 10002:
                                                        return UDC_FOOTPRINTS_SETTINGS_MODEL;
                                                    case GamesActivityResultCodes.RESULT_LICENSE_FAILED /* 10003 */:
                                                        return SAFE_LOCATION_MODEL;
                                                    case GamesActivityResultCodes.RESULT_APP_MISCONFIGURED /* 10004 */:
                                                        return PERSONALIZED_PLACES;
                                                    case 10005:
                                                        return ALIASED_PLACES;
                                                    case GamesActivityResultCodes.RESULT_NETWORK_FAILURE /* 10006 */:
                                                        return CONTEXT_DELTA;
                                                    case 10007:
                                                        return LOCALE_BASED_TIME_MODEL;
                                                    case 10008:
                                                        return FENCE_FEEDBACK;
                                                    case 10009:
                                                        return FENCE_STATE;
                                                    default:
                                                        switch (i) {
                                                            case 10999:
                                                                return LOCALLY_PRODUCED_BLOCK_START_MARKER;
                                                            case 11000:
                                                                return UNSPECIFIED_LOCAL_CONTEXT0;
                                                            case 11001:
                                                                return UNSPECIFIED_LOCAL_CONTEXT1;
                                                            case 11002:
                                                                return UNSPECIFIED_LOCAL_CONTEXT2;
                                                            case 11003:
                                                                return UNSPECIFIED_LOCAL_CONTEXT3;
                                                            case 11004:
                                                                return UNSPECIFIED_LOCAL_CONTEXT4;
                                                            case 11005:
                                                                return UNSPECIFIED_LOCAL_CONTEXT5;
                                                            case 11006:
                                                                return UNSPECIFIED_LOCAL_CONTEXT6;
                                                            case 11007:
                                                                return UNSPECIFIED_LOCAL_CONTEXT7;
                                                            case 11008:
                                                                return UNSPECIFIED_LOCAL_CONTEXT8;
                                                            case 11009:
                                                                return UNSPECIFIED_LOCAL_CONTEXT9;
                                                            default:
                                                                switch (i) {
                                                                    case 11999:
                                                                        return BACKEND_PRODUCED_BLOCK_START_MARKER;
                                                                    case 12000:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT0;
                                                                    case 12001:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT1;
                                                                    case 12002:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT2;
                                                                    case 12003:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT3;
                                                                    case 12004:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT4;
                                                                    case 12005:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT5;
                                                                    case 12006:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT6;
                                                                    case 12007:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT7;
                                                                    case 12008:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT8;
                                                                    case 12009:
                                                                        return UNSPECIFIED_BACKEND_CONTEXT9;
                                                                    default:
                                                                        return null;
                                                                }
                                                        }
                                                }
                                        }
                                }
                        }
                }
        }
    }

    public static zzmj zzc() {
        return zzei.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return "<" + getClass().getName() + '@' + Integer.toHexString(System.identityHashCode(this)) + " number=" + this.zzcs + " name=" + name() + Typography.greater;
    }

    @Override // com.google.android.gms.internal.contextmanager.zzmh
    public final int zza() {
        return this.zzcs;
    }
}
