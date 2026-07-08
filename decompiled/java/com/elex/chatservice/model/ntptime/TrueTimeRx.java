package com.elex.chatservice.model.ntptime;

import android.content.Context;
import com.elex.chatservice.chatui.log.SDKLog;
import io.reactivex.BackpressureStrategy;
import io.reactivex.Flowable;
import io.reactivex.FlowableEmitter;
import io.reactivex.FlowableOnSubscribe;
import io.reactivex.FlowableTransformer;
import io.reactivex.Single;
import io.reactivex.functions.Consumer;
import io.reactivex.functions.Function;
import io.reactivex.functions.Predicate;
import io.reactivex.schedulers.Schedulers;
import java.io.IOException;
import java.net.InetAddress;
import java.net.UnknownHostException;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.List;
import org.reactivestreams.Publisher;

/* JADX INFO: loaded from: classes3.dex */
public class TrueTimeRx extends TrueTime {
    private static final TrueTimeRx RX_INSTANCE = new TrueTimeRx();
    private static final String TAG = "TrueTimeRx";
    private int _retryCount = 50;

    public static TrueTimeRx build() {
        return RX_INSTANCE;
    }

    @Override // com.elex.chatservice.model.ntptime.TrueTime
    public TrueTimeRx withSharedPreferencesCache(Context context) {
        super.withSharedPreferencesCache(context);
        return this;
    }

    @Override // com.elex.chatservice.model.ntptime.TrueTime
    public TrueTimeRx withCustomizedCache(CacheInterface cacheInterface) {
        super.withCustomizedCache(cacheInterface);
        return this;
    }

    @Override // com.elex.chatservice.model.ntptime.TrueTime
    public TrueTimeRx withConnectionTimeout(int i) {
        super.withConnectionTimeout(i);
        return this;
    }

    @Override // com.elex.chatservice.model.ntptime.TrueTime
    public TrueTimeRx withRootDelayMax(float f) {
        super.withRootDelayMax(f);
        return this;
    }

    @Override // com.elex.chatservice.model.ntptime.TrueTime
    public TrueTimeRx withRootDispersionMax(float f) {
        super.withRootDispersionMax(f);
        return this;
    }

    @Override // com.elex.chatservice.model.ntptime.TrueTime
    public TrueTimeRx withServerResponseDelayMax(int i) {
        super.withServerResponseDelayMax(i);
        return this;
    }

    @Override // com.elex.chatservice.model.ntptime.TrueTime
    public TrueTimeRx withLoggingEnabled(boolean z) {
        super.withLoggingEnabled(z);
        return this;
    }

    public TrueTimeRx withRetryCount(int i) {
        this._retryCount = i;
        return this;
    }

    public Single<Date> initializeRx(String str) {
        if (isInitialized()) {
            return Single.just(now());
        }
        return initializeNtp(str).map(new Function() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda8
            @Override // io.reactivex.functions.Function
            public final Object apply(Object obj) {
                return TrueTimeRx.now();
            }
        });
    }

    public Single<long[]> initializeNtp(String str) {
        return Flowable.just(str).compose(resolveNtpPoolToIpAddresses()).compose(performNtpAlgorithm()).firstOrError();
    }

    public Single<long[]> initializeNtp(List<InetAddress> list) {
        return Flowable.fromIterable(list).compose(performNtpAlgorithm()).firstOrError();
    }

    private FlowableTransformer<InetAddress, long[]> performNtpAlgorithm() {
        return new FlowableTransformer() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda9
            @Override // io.reactivex.FlowableTransformer
            public final Publisher apply(Flowable flowable) {
                return this.f$0.m317x539257e7(flowable);
            }
        };
    }

    /* JADX INFO: renamed from: lambda$performNtpAlgorithm$4$com-elex-chatservice-model-ntptime-TrueTimeRx, reason: not valid java name */
    /* synthetic */ Publisher m317x539257e7(Flowable flowable) {
        return flowable.map(new Function() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda3
            @Override // io.reactivex.functions.Function
            public final Object apply(Object obj) {
                return ((InetAddress) obj).getHostAddress();
            }
        }).flatMap(bestResponseAgainstSingleIp(5)).take(5L).toList().toFlowable().filter(new Predicate() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda4
            @Override // io.reactivex.functions.Predicate
            public final boolean test(Object obj) {
                return TrueTimeRx.lambda$performNtpAlgorithm$2((List) obj);
            }
        }).map(filterMedianResponse()).doOnNext(new Consumer() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda5
            @Override // io.reactivex.functions.Consumer
            public final void accept(Object obj) throws Exception {
                this.f$0.m316xde1831a6((long[]) obj);
            }
        });
    }

    static /* synthetic */ boolean lambda$performNtpAlgorithm$2(List list) throws Exception {
        return list.size() > 0;
    }

    /* JADX INFO: renamed from: lambda$performNtpAlgorithm$3$com-elex-chatservice-model-ntptime-TrueTimeRx, reason: not valid java name */
    /* synthetic */ void m316xde1831a6(long[] jArr) throws Exception {
        cacheTrueTimeInfo(jArr);
        saveTrueTimeInfoToDisk();
    }

    private FlowableTransformer<String, InetAddress> resolveNtpPoolToIpAddresses() {
        return new FlowableTransformer() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda10
            @Override // io.reactivex.FlowableTransformer
            public final Publisher apply(Flowable flowable) {
                return flowable.observeOn(Schedulers.io()).flatMap(new Function() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda7
                    @Override // io.reactivex.functions.Function
                    public final Object apply(Object obj) {
                        return TrueTimeRx.lambda$resolveNtpPoolToIpAddresses$5((String) obj);
                    }
                });
            }
        };
    }

    static /* synthetic */ Flowable lambda$resolveNtpPoolToIpAddresses$5(String str) throws Exception {
        try {
            SDKLog.d(TAG, "---- resolving ntpHost : " + str);
            return Flowable.fromArray(InetAddress.getAllByName(str));
        } catch (UnknownHostException e) {
            return Flowable.error(e);
        }
    }

    private Function<String, Flowable<long[]>> bestResponseAgainstSingleIp(final int i) {
        return new Function() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda0
            @Override // io.reactivex.functions.Function
            public final Object apply(Object obj) {
                return this.f$0.m315xa702daef(i, (String) obj);
            }
        };
    }

    /* JADX INFO: renamed from: lambda$bestResponseAgainstSingleIp$7$com-elex-chatservice-model-ntptime-TrueTimeRx, reason: not valid java name */
    /* synthetic */ Flowable m315xa702daef(int i, String str) throws Exception {
        return Flowable.just(str).repeat(i).flatMap(new AnonymousClass1()).toList().toFlowable().map(filterLeastRoundTripDelay());
    }

    /* JADX INFO: renamed from: com.elex.chatservice.model.ntptime.TrueTimeRx$1, reason: invalid class name */
    class AnonymousClass1 implements Function<String, Flowable<long[]>> {
        AnonymousClass1() {
        }

        @Override // io.reactivex.functions.Function
        public Flowable<long[]> apply(final String str) {
            return Flowable.create(new FlowableOnSubscribe() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$1$$ExternalSyntheticLambda0
                @Override // io.reactivex.FlowableOnSubscribe
                public final void subscribe(FlowableEmitter flowableEmitter) throws Exception {
                    this.f$0.m318lambda$apply$0$comelexchatservicemodelntptimeTrueTimeRx$1(str, flowableEmitter);
                }
            }, BackpressureStrategy.BUFFER).subscribeOn(Schedulers.io()).doOnError(new Consumer() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$1$$ExternalSyntheticLambda1
                @Override // io.reactivex.functions.Consumer
                public final void accept(Object obj) {
                    SDKLog.e(TrueTimeRx.TAG, "---- Error requesting time", (Throwable) obj);
                }
            }).retry(TrueTimeRx.this._retryCount);
        }

        /* JADX INFO: renamed from: lambda$apply$0$com-elex-chatservice-model-ntptime-TrueTimeRx$1, reason: not valid java name */
        /* synthetic */ void m318lambda$apply$0$comelexchatservicemodelntptimeTrueTimeRx$1(String str, FlowableEmitter flowableEmitter) throws Exception {
            SDKLog.d(TrueTimeRx.TAG, "---- requestTime from: " + str);
            try {
                flowableEmitter.onNext(TrueTimeRx.this.requestTime(str));
                flowableEmitter.onComplete();
            } catch (IOException e) {
                flowableEmitter.tryOnError(e);
            }
        }
    }

    private Function<List<long[]>, long[]> filterLeastRoundTripDelay() {
        return new Function() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda11
            @Override // io.reactivex.functions.Function
            public final Object apply(Object obj) {
                return TrueTimeRx.lambda$filterLeastRoundTripDelay$9((List) obj);
            }
        };
    }

    static /* synthetic */ long[] lambda$filterLeastRoundTripDelay$9(List list) throws Exception {
        Collections.sort(list, new Comparator() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda2
            @Override // java.util.Comparator
            public final int compare(Object obj, Object obj2) {
                return Long.compare(SntpClient.getRoundTripDelay((long[]) obj), SntpClient.getRoundTripDelay((long[]) obj2));
            }
        });
        SDKLog.d(TAG, "---- filterLeastRoundTrip: " + list);
        return (long[]) list.get(0);
    }

    private Function<List<long[]>, long[]> filterMedianResponse() {
        return new Function() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda6
            @Override // io.reactivex.functions.Function
            public final Object apply(Object obj) {
                return TrueTimeRx.lambda$filterMedianResponse$11((List) obj);
            }
        };
    }

    static /* synthetic */ long[] lambda$filterMedianResponse$11(List list) throws Exception {
        Collections.sort(list, new Comparator() { // from class: com.elex.chatservice.model.ntptime.TrueTimeRx$$ExternalSyntheticLambda1
            @Override // java.util.Comparator
            public final int compare(Object obj, Object obj2) {
                return Long.compare(SntpClient.getClockOffset((long[]) obj), SntpClient.getClockOffset((long[]) obj2));
            }
        });
        SDKLog.d(TAG, "---- bestResponse: " + Arrays.toString((long[]) list.get(list.size() / 2)));
        return (long[]) list.get(list.size() / 2);
    }
}
