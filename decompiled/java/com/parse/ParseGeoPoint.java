package com.parse;

import android.location.Criteria;
import android.location.Location;
import bolts.Continuation;
import bolts.Task;
import java.util.Locale;

/* JADX INFO: loaded from: classes5.dex */
public class ParseGeoPoint {
    static double EARTH_MEAN_RADIUS_KM = 6371.0d;
    static double EARTH_MEAN_RADIUS_MILE = 3958.8d;
    private double latitude = 0.0d;
    private double longitude = 0.0d;

    public ParseGeoPoint() {
    }

    public ParseGeoPoint(double d, double d2) {
        setLatitude(d);
        setLongitude(d2);
    }

    public void setLatitude(double d) {
        if (d > 90.0d || d < -90.0d) {
            throw new IllegalArgumentException("Latitude must be within the range (-90.0, 90.0).");
        }
        this.latitude = d;
    }

    public double getLatitude() {
        return this.latitude;
    }

    public void setLongitude(double d) {
        if (d > 180.0d || d < -180.0d) {
            throw new IllegalArgumentException("Longitude must be within the range (-180.0, 180.0).");
        }
        this.longitude = d;
    }

    public double getLongitude() {
        return this.longitude;
    }

    public double distanceInRadiansTo(ParseGeoPoint parseGeoPoint) {
        double d = this.latitude * 0.017453292519943295d;
        double d2 = this.longitude * 0.017453292519943295d;
        double latitude = parseGeoPoint.getLatitude() * 0.017453292519943295d;
        double longitude = d2 - (parseGeoPoint.getLongitude() * 0.017453292519943295d);
        double dSin = Math.sin((d - latitude) / 2.0d);
        double dSin2 = Math.sin(longitude / 2.0d);
        return Math.asin(Math.sqrt(Math.min(1.0d, (dSin * dSin) + (Math.cos(d) * Math.cos(latitude) * dSin2 * dSin2)))) * 2.0d;
    }

    public double distanceInKilometersTo(ParseGeoPoint parseGeoPoint) {
        return distanceInRadiansTo(parseGeoPoint) * EARTH_MEAN_RADIUS_KM;
    }

    public double distanceInMilesTo(ParseGeoPoint parseGeoPoint) {
        return distanceInRadiansTo(parseGeoPoint) * EARTH_MEAN_RADIUS_MILE;
    }

    public static Task<ParseGeoPoint> getCurrentLocationInBackground(long j) {
        Criteria criteria = new Criteria();
        criteria.setAccuracy(0);
        criteria.setPowerRequirement(0);
        return LocationNotifier.getCurrentLocationAsync(Parse.getApplicationContext(), j, criteria).onSuccess(new Continuation<Location, ParseGeoPoint>() { // from class: com.parse.ParseGeoPoint.1
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public ParseGeoPoint then(Task<Location> task) throws Exception {
                Location result = task.getResult();
                return new ParseGeoPoint(result.getLatitude(), result.getLongitude());
            }
        });
    }

    public static void getCurrentLocationInBackground(long j, LocationCallback locationCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(getCurrentLocationInBackground(j), locationCallback);
    }

    public static Task<ParseGeoPoint> getCurrentLocationInBackground(long j, Criteria criteria) {
        return LocationNotifier.getCurrentLocationAsync(Parse.getApplicationContext(), j, criteria).onSuccess(new Continuation<Location, ParseGeoPoint>() { // from class: com.parse.ParseGeoPoint.2
            /* JADX WARN: Can't rename method to resolve collision */
            @Override // bolts.Continuation
            public ParseGeoPoint then(Task<Location> task) throws Exception {
                Location result = task.getResult();
                return new ParseGeoPoint(result.getLatitude(), result.getLongitude());
            }
        });
    }

    public static void getCurrentLocationInBackground(long j, Criteria criteria, LocationCallback locationCallback) {
        ParseTaskUtils.callbackOnMainThreadAsync(getCurrentLocationInBackground(j, criteria), locationCallback);
    }

    public String toString() {
        return String.format(Locale.US, "ParseGeoPoint[%.6f,%.6f]", Double.valueOf(this.latitude), Double.valueOf(this.longitude));
    }
}
