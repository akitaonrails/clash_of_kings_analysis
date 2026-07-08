package com.google.android.gms.internal.gtm;

import com.chad.library.adapter.base.BaseQuickAdapter;
import com.facebook.internal.FacebookRequestErrorClassification;
import com.google.android.gms.location.places.Place;

/* JADX WARN: Enum visitor error
jadx.core.utils.exceptions.JadxRuntimeException: Can't remove SSA var: r0v168 com.google.android.gms.internal.gtm.zzazh, still in use, count: 1, list:
  (r0v168 com.google.android.gms.internal.gtm.zzazh) from 0x09dd: SPUT (r0v168 com.google.android.gms.internal.gtm.zzazh) com.google.android.gms.internal.gtm.zzazh.zzcO com.google.android.gms.internal.gtm.zzazh
	at jadx.core.utils.InsnRemover.removeSsaVar(InsnRemover.java:162)
	at jadx.core.utils.InsnRemover.unbindResult(InsnRemover.java:127)
	at jadx.core.utils.InsnRemover.lambda$unbindInsns$1(InsnRemover.java:99)
	at java.base/java.util.ArrayList.forEach(Unknown Source)
	at jadx.core.utils.InsnRemover.unbindInsns(InsnRemover.java:98)
	at jadx.core.utils.InsnRemover.removeAllAndUnbind(InsnRemover.java:252)
	at jadx.core.dex.visitors.EnumVisitor.convertToEnum(EnumVisitor.java:180)
	at jadx.core.dex.visitors.EnumVisitor.visit(EnumVisitor.java:100)
 */
/* JADX WARN: Failed to restore enum class, 'enum' modifier and super class removed */
/* JADX INFO: compiled from: com.google.android.gms:play-services-analytics-impl@@18.0.2 */
/* JADX INFO: loaded from: classes4.dex */
public final class zzazh implements zzbfh {
    NONE(0),
    ACCESS_POINT(356),
    ADDRESS(276),
    ANCHORED_GEOMETRY_GEOMETRY_ID(83),
    ATTACHMENT(284),
    BIZBUILDER_REFERENCE(353),
    BORDER_FEATURE_ID_LEFT(23),
    BORDER_FEATURE_ID_RIGHT(24),
    BORDER_OVERRIDE_STATUS(25),
    BORDER_STATUS(26),
    BORDER_TYPE(27),
    BORDER_LOGICAL_BORDER(85),
    BOUND(277),
    BUILDING_BASE_HEIGHT_METERS_AGL(10),
    BUILDING_DEFAULT_DISPLAY_LEVEL(4915),
    BUILDING_FLOORS(6),
    BUILDING_HEIGHT_METERS(11),
    BUILDING_LEVEL(4913),
    BUILDING_STRUCTURE(7),
    BUSINESS_CHAIN_CANONICAL_GCONCEPT(64),
    BUSINESS_HOURS(4886),
    DATA_SOURCE(346),
    DISPLAY_DATA(65),
    ENTRANCE_ALLOWANCE(39),
    ESTABLISHMENT_OPENING_HOURS_EXCEPTION(18),
    ESTABLISHMENT_OPENING_HOURS_REGULAR_HOURS(17),
    ESTABLISHMENT_PRICE_INFO(1),
    ESTABLISHMENT_SERVICE_AREA_SERVED_FEATURE(62),
    EXISTENCE_STATUS(343),
    FEATURE_AVERAGE_ELEVATION(2),
    FEATURE_BEST_LOCALE(9),
    FEATURE_CELL_COVERING(13),
    FEATURE_CENTER(282),
    FEATURE_CHILD(4674),
    FEATURE_EXEMPT_REGULATED_AREA(300),
    FEATURE_INTERIOR_CELL_COVERING(14),
    FEATURE_NAME(BaseQuickAdapter.HEADER_VIEW),
    FEATURE_PARENT(4675),
    FEATURE_POSE(63),
    FEATURE_PREFERRED_VIEWPORT(4),
    FEATURE_TRACK(57),
    FEATURE_TYPE(274),
    FEATURE_WEBSITE(4887),
    FIELD_RIGHTS(29),
    FUTURE_GEOMETRY(66),
    FUTURE_GEOMETRY_FOR(67),
    GCONCEPT(283),
    GEOMETRY_PRECISION_METERS(350),
    INFERRED_GEOMETRY_INCLUDES_GEOMETRY_OF(74),
    INFERRED_GEOMETRY_EXCLUDES_GEOMETRY_OF(75),
    INFERRED_GEOMETRY_DEFINES_GEOMETRY_FOR(76),
    INTERSECTION(73988),
    INTERSECTION_GROUP(4721),
    INTERSECTION_GROUP_CHILD_GROUP(4739),
    INTERSECTION_GROUP_GROUP_TYPE(4738),
    INTERSECTION_GROUP_PARENT_GROUP(4740),
    INTERSECTION_IN_GROUP(4737),
    INTERSECTION_TOLL_CLUSTER(77),
    IN_SEGMENT(4722),
    KNOWLEDGE_GRAPH_PROPERTY(20),
    LABEL_BACKGROUND_COLOR(4689),
    LABEL_TEXT_COLOR(4690),
    LANE_MARKER_BARRIER_MATERIALS(70),
    LANE_MARKER_CROSSING_PATTERN(71),
    LANE_MARKER_LINEAR_PATTERN(72),
    LEVEL_BUILDING(4916),
    LEVEL_NUMBER(4914),
    LOCALE_LANGUAGE(21),
    LOCALE_LOCALIZATION_POLICY_ID(22),
    LOGICAL_BORDER_BORDER_SEGMENT(86),
    LOGICAL_BORDER_STATUS(87),
    OPERATIONS_TEMPORARY_CLOSURE(79),
    PARKING_ALLOWANCE(33),
    PARKING_AVAILABLE(34),
    PARKING_OPENING_HOURS_EXCEPTION(35),
    PARKING_OPENING_HOURS_REGULAR_HOURS(36),
    PARKING_PROVIDER_FEATURE(37),
    PARKING_RESTRICTION(38),
    PEAK_PROMINENCE(3),
    PHONE_NUMBER(4881),
    POINT(278),
    POLYGON(280),
    POLYGON_FOR_DISPLAY(287),
    POLYLINE(279),
    RANK(354),
    RANK_SIGNAL(355),
    REGULATED_AREA_RESTRICTION(301),
    RELATED_BORDER(68),
    RELATED_ENTRANCE(51),
    RELATED_FEATURE(357),
    RELATED_TERMINAL_POINT(56),
    RELATED_TIMEZONE(43),
    RESTRICTION_GROUP_SEGMENT(30),
    ROAD_MONITOR_MONITORED_ROAD(69),
    ROUTE_CHILD_TYPE(8),
    SEGMENT_ADVISORY_MAXIMUM_SPEED(61),
    SEGMENT_AVERAGE_SPEED(4627),
    SEGMENT_BARRIER(4635),
    SEGMENT_BICYCLE_FACILITY(4641),
    SEGMENT_BICYCLE_SAFETY(4642),
    SEGMENT_CONDITION(4636),
    SEGMENT_CONSTRUCTION_BEGIN_DATE(73991),
    SEGMENT_CONSTRUCTION_END_DATE(73992),
    SEGMENT_CONSTRUCTION_STATUS(4637),
    SEGMENT_COVERED(44),
    SEGMENT_DISTANCE_TO_EDGE(73993),
    SEGMENT_EDGE_FOLLOWS_SEGMENT_BEGIN_FRACTION(81),
    SEGMENT_EDGE_FOLLOWS_SEGMENT_END_FRACTION(82),
    SEGMENT_ELEVATION(4631),
    SEGMENT_ENDPOINT(4634),
    SEGMENT_GRADE_LEVEL_LIST(73990),
    SEGMENT_INTERNAL_TRAVEL_ALLOWANCE(4660),
    SEGMENT_INTERPOLATION_OFFSET_METERS(52),
    SEGMENT_IS_MAX_PERMITTED_SPEED_DERIVED(74034),
    SEGMENT_LANE(4626),
    SEGMENT_LEGAL_MAXIMUM_SPEED(59),
    SEGMENT_LEGAL_MINIMUM_SPEED(60),
    SEGMENT_MAX_SPEED(74033),
    SEGMENT_ON_RIGHT(73985),
    SEGMENT_PATH(297),
    SEGMENT_PEDESTRIAN_CROSSING(28),
    SEGMENT_PEDESTRIAN_FACILITY(4705),
    SEGMENT_PEDESTRIAN_GRADE(12),
    SEGMENT_PRIORITY(4633),
    SEGMENT_RESTRICTION(4639),
    SEGMENT_ROAD_CAMERA(58),
    SEGMENT_ROAD_SIGN(4679),
    SEGMENT_ROUTE(4673),
    SEGMENT_ROUTE_ASSOCIATION(73989),
    SEGMENT_SEPARATED_ROADWAYS(73986),
    SEGMENT_SURFACE(4632),
    SEGMENT_SWEEP(53),
    SEGMENT_TOLL_ROAD(73987),
    SEGMENT_USAGE(4638),
    SEGMENT_VISIBLE_LANDMARK(16),
    SIGN_COMPONENT(4769),
    SOCIAL_REFERENCE_CLAIMED_GAIA_ID(385),
    SOURCE_INFO(342),
    STATUS_CLOSED(46),
    STATUS_CLOSE_REASON(45),
    STATUS_END_AS_OF_DATE(80),
    STATUS_END_DATE(47),
    STATUS_REMOVED(48),
    STATUS_REMOVED_REASON(49),
    STATUS_START_DATE(50),
    SYNTHETIC_GEOMETRY(347),
    THREE_DIMENSIONAL_MODEL(285),
    TOLL_CLUSTER_INTERSECTION(78),
    TRANSIT_LINE_AGENCY(41),
    TRANSIT_LINE_STATION(32),
    TRANSIT_LINE_VARIANT_LINE_CONCEPT(54),
    TRANSIT_LINE_VARIANT_STOP(55),
    TRANSIT_LINE_VEHICLE_TYPE(42),
    TRANSIT_STATION_AGENCY(84),
    VERTICAL_ORDERING_LEVEL(73),
    DEPRECATED_DO_NOT_USE_EMAIL_ADDRESS(4884),
    DEPRECATED_DO_NOT_USE_RANK_GEOMETRY(286),
    DEPRECATED_DO_NOT_USE_SEGMENT_INFO(74769),
    DEPRECATED_DO_NOT_USE_SEGMENT_LANE_LIST(4785),
    DEPRECATED_DO_NOT_USE_SEGMENT_WRONG_WAY(4625),
    DEPRECATED_DO_NOT_USE_WEBSITE(4883),
    FEATURE_ATTRIBUTE(5266),
    SOCIAL_REFERENCE(19),
    CATEGORY(4882),
    DEPRECATED_DO_NOT_USE_CAPITAL(4497),
    DEPRECATED_DO_NOT_USE_DESCRIPTION(4897),
    DEPRECATED_DO_NOT_USE_DISTINCT(352),
    DEPRECATED_DO_NOT_USE_DUPLICATE(345),
    EDIT_PRECEDENCE(349),
    DEPRECATED_DO_NOT_USE_ENTRANCE_TARGET(40),
    DEPRECATED_DO_NOT_USE_ESTABLISHMENT_PLACE_ACTION_PAGE(15),
    DEPRECATED_DO_NOT_USE_ESTABLISHMENT_TYPE(1249823),
    DEPRECATED_DO_NOT_USE_EVENT(5265),
    DEPRECATED_DO_NOT_USE_GEOMETRIC_ACCURACY(337),
    DEPRECATED_DO_NOT_USE_HIGHEST_GRADE(5139),
    DEPRECATED_DO_NOT_USE_ID_TO_OVERRIDE(FacebookRequestErrorClassification.EC_TOO_MANY_USER_ACTION_CALLS),
    DEPRECATED_DO_NOT_USE_ISSUE_HISTORY(370),
    DEPRECATED_DO_NOT_USE_ISSUE_METADATA(369),
    DEPRECATED_DO_NOT_USE_KNOWLEDGE_GRAPH_ID(348),
    DEPRECATED_DO_NOT_USE_LOWEST_GRADE(5138),
    DEPRECATED_DO_NOT_USE_PAYMENT_TYPES(4885),
    DEPRECATED_DO_NOT_USE_PHOTO(4900),
    DEPRECATED_DO_NOT_USE_PHOTO_URL(4898),
    DEPRECATED_DO_NOT_USE_PLACE_CLOSED(4899),
    DEPRECATED_DO_NOT_USE_POPULATION(4498),
    DEPRECATED_DO_NOT_USE_RANK_USER(275),
    DEPRECATED_DO_NOT_USE_REMOVE_DUPLICATE(338),
    DEPRECATED_DO_NOT_USE_REMOVE_PLACE(339),
    DEPRECATED_DO_NOT_USE_SCHOOL_TYPE(5140),
    DEPRECATED_DO_NOT_USE_SEGMENT_ELEVATION_BEGIN(4628),
    DEPRECATED_DO_NOT_USE_SEGMENT_ELEVATION_END(4630),
    DEPRECATED_DO_NOT_USE_SEGMENT_ELEVATION_MIDDLE(4629),
    DEPRECATED_DO_NOT_USE_SYLLABUS(5137),
    DEPRECATED_DO_NOT_USE_TRACK_CLASS(4657),
    DEPRECATED_DO_NOT_USE_VIEWCODE_INFO(344),
    DEPRECATED_DO_NOT_USE_WORKAREA(371);

    public static final zzazh zzcO = new zzazh(349);
    private final int zzcR;
    private static final zzbfi zzcP = new zzbfi() { // from class: com.google.android.gms.internal.gtm.zzazf
        @Override // com.google.android.gms.internal.gtm.zzbfi
        public final /* synthetic */ zzbfh zza(int i) {
            return zzazh.zzb(i);
        }
    };

    static {
    }

    private zzazh(int i) {
        this.zzcR = i;
    }

    public static zzazh[] values() {
        return (zzazh[]) zzcQ.clone();
    }

    public static zzazh zzb(int i) {
        if (i == 0) {
            return NONE;
        }
        if (i == 1) {
            return ESTABLISHMENT_PRICE_INFO;
        }
        if (i == 2) {
            return FEATURE_AVERAGE_ELEVATION;
        }
        if (i == 3) {
            return PEAK_PROMINENCE;
        }
        if (i == 4) {
            return FEATURE_PREFERRED_VIEWPORT;
        }
        if (i == 300) {
            return FEATURE_EXEMPT_REGULATED_AREA;
        }
        if (i == 301) {
            return REGULATED_AREA_RESTRICTION;
        }
        switch (i) {
            case 6:
                return BUILDING_FLOORS;
            case 7:
                return BUILDING_STRUCTURE;
            case 8:
                return ROUTE_CHILD_TYPE;
            case 9:
                return FEATURE_BEST_LOCALE;
            case 10:
                return BUILDING_BASE_HEIGHT_METERS_AGL;
            case 11:
                return BUILDING_HEIGHT_METERS;
            case 12:
                return SEGMENT_PEDESTRIAN_GRADE;
            case 13:
                return FEATURE_CELL_COVERING;
            case 14:
                return FEATURE_INTERIOR_CELL_COVERING;
            case 15:
                return DEPRECATED_DO_NOT_USE_ESTABLISHMENT_PLACE_ACTION_PAGE;
            case 16:
                return SEGMENT_VISIBLE_LANDMARK;
            case 17:
                return ESTABLISHMENT_OPENING_HOURS_REGULAR_HOURS;
            case 18:
                return ESTABLISHMENT_OPENING_HOURS_EXCEPTION;
            case 19:
                return SOCIAL_REFERENCE;
            case 20:
                return KNOWLEDGE_GRAPH_PROPERTY;
            case 21:
                return LOCALE_LANGUAGE;
            case 22:
                return LOCALE_LOCALIZATION_POLICY_ID;
            case 23:
                return BORDER_FEATURE_ID_LEFT;
            case 24:
                return BORDER_FEATURE_ID_RIGHT;
            case 25:
                return BORDER_OVERRIDE_STATUS;
            case 26:
                return BORDER_STATUS;
            case 27:
                return BORDER_TYPE;
            case 28:
                return SEGMENT_PEDESTRIAN_CROSSING;
            case 29:
                return FIELD_RIGHTS;
            case 30:
                return RESTRICTION_GROUP_SEGMENT;
            default:
                switch (i) {
                    case 32:
                        return TRANSIT_LINE_STATION;
                    case 33:
                        return PARKING_ALLOWANCE;
                    case 34:
                        return PARKING_AVAILABLE;
                    case 35:
                        return PARKING_OPENING_HOURS_EXCEPTION;
                    case 36:
                        return PARKING_OPENING_HOURS_REGULAR_HOURS;
                    case 37:
                        return PARKING_PROVIDER_FEATURE;
                    case 38:
                        return PARKING_RESTRICTION;
                    case 39:
                        return ENTRANCE_ALLOWANCE;
                    case 40:
                        return DEPRECATED_DO_NOT_USE_ENTRANCE_TARGET;
                    case 41:
                        return TRANSIT_LINE_AGENCY;
                    case 42:
                        return TRANSIT_LINE_VEHICLE_TYPE;
                    case 43:
                        return RELATED_TIMEZONE;
                    case 44:
                        return SEGMENT_COVERED;
                    case 45:
                        return STATUS_CLOSE_REASON;
                    case 46:
                        return STATUS_CLOSED;
                    case 47:
                        return STATUS_END_DATE;
                    case 48:
                        return STATUS_REMOVED;
                    case 49:
                        return STATUS_REMOVED_REASON;
                    case 50:
                        return STATUS_START_DATE;
                    case 51:
                        return RELATED_ENTRANCE;
                    case 52:
                        return SEGMENT_INTERPOLATION_OFFSET_METERS;
                    case 53:
                        return SEGMENT_SWEEP;
                    case 54:
                        return TRANSIT_LINE_VARIANT_LINE_CONCEPT;
                    case 55:
                        return TRANSIT_LINE_VARIANT_STOP;
                    case 56:
                        return RELATED_TERMINAL_POINT;
                    case 57:
                        return FEATURE_TRACK;
                    case 58:
                        return SEGMENT_ROAD_CAMERA;
                    case 59:
                        return SEGMENT_LEGAL_MAXIMUM_SPEED;
                    case 60:
                        return SEGMENT_LEGAL_MINIMUM_SPEED;
                    case 61:
                        return SEGMENT_ADVISORY_MAXIMUM_SPEED;
                    case Place.TYPE_MOSQUE /* 62 */:
                        return ESTABLISHMENT_SERVICE_AREA_SERVED_FEATURE;
                    case 63:
                        return FEATURE_POSE;
                    case 64:
                        return BUSINESS_CHAIN_CANONICAL_GCONCEPT;
                    case 65:
                        return DISPLAY_DATA;
                    case Place.TYPE_MUSEUM /* 66 */:
                        return FUTURE_GEOMETRY;
                    case Place.TYPE_NIGHT_CLUB /* 67 */:
                        return FUTURE_GEOMETRY_FOR;
                    case 68:
                        return RELATED_BORDER;
                    case Place.TYPE_PARK /* 69 */:
                        return ROAD_MONITOR_MONITORED_ROAD;
                    case 70:
                        return LANE_MARKER_BARRIER_MATERIALS;
                    case Place.TYPE_PET_STORE /* 71 */:
                        return LANE_MARKER_CROSSING_PATTERN;
                    case Place.TYPE_PHARMACY /* 72 */:
                        return LANE_MARKER_LINEAR_PATTERN;
                    case Place.TYPE_PHYSIOTHERAPIST /* 73 */:
                        return VERTICAL_ORDERING_LEVEL;
                    case Place.TYPE_PLACE_OF_WORSHIP /* 74 */:
                        return INFERRED_GEOMETRY_INCLUDES_GEOMETRY_OF;
                    case Place.TYPE_PLUMBER /* 75 */:
                        return INFERRED_GEOMETRY_EXCLUDES_GEOMETRY_OF;
                    case 76:
                        return INFERRED_GEOMETRY_DEFINES_GEOMETRY_FOR;
                    case Place.TYPE_POST_OFFICE /* 77 */:
                        return INTERSECTION_TOLL_CLUSTER;
                    case Place.TYPE_REAL_ESTATE_AGENCY /* 78 */:
                        return TOLL_CLUSTER_INTERSECTION;
                    case Place.TYPE_RESTAURANT /* 79 */:
                        return OPERATIONS_TEMPORARY_CLOSURE;
                    case 80:
                        return STATUS_END_AS_OF_DATE;
                    case Place.TYPE_RV_PARK /* 81 */:
                        return SEGMENT_EDGE_FOLLOWS_SEGMENT_BEGIN_FRACTION;
                    case Place.TYPE_SCHOOL /* 82 */:
                        return SEGMENT_EDGE_FOLLOWS_SEGMENT_END_FRACTION;
                    case Place.TYPE_SHOE_STORE /* 83 */:
                        return ANCHORED_GEOMETRY_GEOMETRY_ID;
                    case Place.TYPE_SHOPPING_MALL /* 84 */:
                        return TRANSIT_STATION_AGENCY;
                    case Place.TYPE_SPA /* 85 */:
                        return BORDER_LOGICAL_BORDER;
                    case 86:
                        return LOGICAL_BORDER_BORDER_SEGMENT;
                    case 87:
                        return LOGICAL_BORDER_STATUS;
                    case 297:
                        return SEGMENT_PATH;
                    case 385:
                        return SOCIAL_REFERENCE_CLAIMED_GAIA_ID;
                    case 4497:
                        return DEPRECATED_DO_NOT_USE_CAPITAL;
                    case 4498:
                        return DEPRECATED_DO_NOT_USE_POPULATION;
                    case 4625:
                        return DEPRECATED_DO_NOT_USE_SEGMENT_WRONG_WAY;
                    case 4626:
                        return SEGMENT_LANE;
                    case 4627:
                        return SEGMENT_AVERAGE_SPEED;
                    case 4628:
                        return DEPRECATED_DO_NOT_USE_SEGMENT_ELEVATION_BEGIN;
                    case 4629:
                        return DEPRECATED_DO_NOT_USE_SEGMENT_ELEVATION_MIDDLE;
                    case 4630:
                        return DEPRECATED_DO_NOT_USE_SEGMENT_ELEVATION_END;
                    case 4631:
                        return SEGMENT_ELEVATION;
                    case 4632:
                        return SEGMENT_SURFACE;
                    case 4633:
                        return SEGMENT_PRIORITY;
                    case 4634:
                        return SEGMENT_ENDPOINT;
                    case 4635:
                        return SEGMENT_BARRIER;
                    case 4636:
                        return SEGMENT_CONDITION;
                    case 4637:
                        return SEGMENT_CONSTRUCTION_STATUS;
                    case 4638:
                        return SEGMENT_USAGE;
                    case 4639:
                        return SEGMENT_RESTRICTION;
                    case 4641:
                        return SEGMENT_BICYCLE_FACILITY;
                    case 4642:
                        return SEGMENT_BICYCLE_SAFETY;
                    case 4657:
                        return DEPRECATED_DO_NOT_USE_TRACK_CLASS;
                    case 4660:
                        return SEGMENT_INTERNAL_TRAVEL_ALLOWANCE;
                    case 4673:
                        return SEGMENT_ROUTE;
                    case 4674:
                        return FEATURE_CHILD;
                    case 4675:
                        return FEATURE_PARENT;
                    case 4679:
                        return SEGMENT_ROAD_SIGN;
                    case 4689:
                        return LABEL_BACKGROUND_COLOR;
                    case 4690:
                        return LABEL_TEXT_COLOR;
                    case 4705:
                        return SEGMENT_PEDESTRIAN_FACILITY;
                    case 4721:
                        return INTERSECTION_GROUP;
                    case 4722:
                        return IN_SEGMENT;
                    case 4737:
                        return INTERSECTION_IN_GROUP;
                    case 4738:
                        return INTERSECTION_GROUP_GROUP_TYPE;
                    case 4739:
                        return INTERSECTION_GROUP_CHILD_GROUP;
                    case 4740:
                        return INTERSECTION_GROUP_PARENT_GROUP;
                    case 4769:
                        return SIGN_COMPONENT;
                    case 4785:
                        return DEPRECATED_DO_NOT_USE_SEGMENT_LANE_LIST;
                    case 4881:
                        return PHONE_NUMBER;
                    case 4882:
                        return CATEGORY;
                    case 4883:
                        return DEPRECATED_DO_NOT_USE_WEBSITE;
                    case 4884:
                        return DEPRECATED_DO_NOT_USE_EMAIL_ADDRESS;
                    case 4885:
                        return DEPRECATED_DO_NOT_USE_PAYMENT_TYPES;
                    case 4886:
                        return BUSINESS_HOURS;
                    case 4887:
                        return FEATURE_WEBSITE;
                    case 4897:
                        return DEPRECATED_DO_NOT_USE_DESCRIPTION;
                    case 4898:
                        return DEPRECATED_DO_NOT_USE_PHOTO_URL;
                    case 4899:
                        return DEPRECATED_DO_NOT_USE_PLACE_CLOSED;
                    case 4900:
                        return DEPRECATED_DO_NOT_USE_PHOTO;
                    case 4913:
                        return BUILDING_LEVEL;
                    case 4914:
                        return LEVEL_NUMBER;
                    case 4915:
                        return BUILDING_DEFAULT_DISPLAY_LEVEL;
                    case 4916:
                        return LEVEL_BUILDING;
                    case 5137:
                        return DEPRECATED_DO_NOT_USE_SYLLABUS;
                    case 5138:
                        return DEPRECATED_DO_NOT_USE_LOWEST_GRADE;
                    case 5139:
                        return DEPRECATED_DO_NOT_USE_HIGHEST_GRADE;
                    case 5140:
                        return DEPRECATED_DO_NOT_USE_SCHOOL_TYPE;
                    case 5265:
                        return DEPRECATED_DO_NOT_USE_EVENT;
                    case 5266:
                        return FEATURE_ATTRIBUTE;
                    case 73985:
                        return SEGMENT_ON_RIGHT;
                    case 73986:
                        return SEGMENT_SEPARATED_ROADWAYS;
                    case 73987:
                        return SEGMENT_TOLL_ROAD;
                    case 73988:
                        return INTERSECTION;
                    case 73989:
                        return SEGMENT_ROUTE_ASSOCIATION;
                    case 73990:
                        return SEGMENT_GRADE_LEVEL_LIST;
                    case 73991:
                        return SEGMENT_CONSTRUCTION_BEGIN_DATE;
                    case 73992:
                        return SEGMENT_CONSTRUCTION_END_DATE;
                    case 73993:
                        return SEGMENT_DISTANCE_TO_EDGE;
                    case 74033:
                        return SEGMENT_MAX_SPEED;
                    case 74034:
                        return SEGMENT_IS_MAX_PERMITTED_SPEED_DERIVED;
                    case 74769:
                        return DEPRECATED_DO_NOT_USE_SEGMENT_INFO;
                    case 1249823:
                        return DEPRECATED_DO_NOT_USE_ESTABLISHMENT_TYPE;
                    default:
                        switch (i) {
                            case BaseQuickAdapter.HEADER_VIEW /* 273 */:
                                return FEATURE_NAME;
                            case 274:
                                return FEATURE_TYPE;
                            case 275:
                                return DEPRECATED_DO_NOT_USE_RANK_USER;
                            case 276:
                                return ADDRESS;
                            case 277:
                                return BOUND;
                            case 278:
                                return POINT;
                            case 279:
                                return POLYLINE;
                            case 280:
                                return POLYGON;
                            default:
                                switch (i) {
                                    case 282:
                                        return FEATURE_CENTER;
                                    case 283:
                                        return GCONCEPT;
                                    case 284:
                                        return ATTACHMENT;
                                    case 285:
                                        return THREE_DIMENSIONAL_MODEL;
                                    case 286:
                                        return DEPRECATED_DO_NOT_USE_RANK_GEOMETRY;
                                    case 287:
                                        return POLYGON_FOR_DISPLAY;
                                    default:
                                        switch (i) {
                                            case 337:
                                                return DEPRECATED_DO_NOT_USE_GEOMETRIC_ACCURACY;
                                            case 338:
                                                return DEPRECATED_DO_NOT_USE_REMOVE_DUPLICATE;
                                            case 339:
                                                return DEPRECATED_DO_NOT_USE_REMOVE_PLACE;
                                            default:
                                                switch (i) {
                                                    case FacebookRequestErrorClassification.EC_TOO_MANY_USER_ACTION_CALLS /* 341 */:
                                                        return DEPRECATED_DO_NOT_USE_ID_TO_OVERRIDE;
                                                    case 342:
                                                        return SOURCE_INFO;
                                                    case 343:
                                                        return EXISTENCE_STATUS;
                                                    case 344:
                                                        return DEPRECATED_DO_NOT_USE_VIEWCODE_INFO;
                                                    case 345:
                                                        return DEPRECATED_DO_NOT_USE_DUPLICATE;
                                                    case 346:
                                                        return DATA_SOURCE;
                                                    case 347:
                                                        return SYNTHETIC_GEOMETRY;
                                                    case 348:
                                                        return DEPRECATED_DO_NOT_USE_KNOWLEDGE_GRAPH_ID;
                                                    case 349:
                                                        return EDIT_PRECEDENCE;
                                                    case 350:
                                                        return GEOMETRY_PRECISION_METERS;
                                                    default:
                                                        switch (i) {
                                                            case 352:
                                                                return DEPRECATED_DO_NOT_USE_DISTINCT;
                                                            case 353:
                                                                return BIZBUILDER_REFERENCE;
                                                            case 354:
                                                                return RANK;
                                                            case 355:
                                                                return RANK_SIGNAL;
                                                            case 356:
                                                                return ACCESS_POINT;
                                                            case 357:
                                                                return RELATED_FEATURE;
                                                            default:
                                                                switch (i) {
                                                                    case 369:
                                                                        return DEPRECATED_DO_NOT_USE_ISSUE_METADATA;
                                                                    case 370:
                                                                        return DEPRECATED_DO_NOT_USE_ISSUE_HISTORY;
                                                                    case 371:
                                                                        return DEPRECATED_DO_NOT_USE_WORKAREA;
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

    public static zzbfj zzc() {
        return zzazg.zza;
    }

    @Override // java.lang.Enum
    public final String toString() {
        return Integer.toString(this.zzcR);
    }

    @Override // com.google.android.gms.internal.gtm.zzbfh
    public final int zza() {
        return this.zzcR;
    }
}
