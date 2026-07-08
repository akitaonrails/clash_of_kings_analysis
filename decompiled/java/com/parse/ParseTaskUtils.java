package com.parse;

import bolts.AggregateException;
import bolts.Continuation;
import bolts.Task;
import java.util.concurrent.CancellationException;

/* JADX INFO: loaded from: classes5.dex */
class ParseTaskUtils {
    ParseTaskUtils() {
    }

    static <T> T wait(Task<T> task) throws ParseException {
        try {
            task.waitForCompletion();
            if (task.isFaulted()) {
                Exception error = task.getError();
                if (error instanceof ParseException) {
                    throw ((ParseException) error);
                }
                if (error instanceof AggregateException) {
                    throw new ParseException(error);
                }
                if (error instanceof RuntimeException) {
                    throw ((RuntimeException) error);
                }
                throw new RuntimeException(error);
            }
            if (task.isCancelled()) {
                throw new RuntimeException(new CancellationException());
            }
            return task.getResult();
        } catch (InterruptedException e) {
            throw new RuntimeException(e);
        }
    }

    static Task<Void> callbackOnMainThreadAsync(Task<Void> task, ParseCallback1<ParseException> parseCallback1) {
        return callbackOnMainThreadAsync(task, parseCallback1, false);
    }

    static Task<Void> callbackOnMainThreadAsync(Task<Void> task, final ParseCallback1<ParseException> parseCallback1, boolean z) {
        return parseCallback1 == null ? task : callbackOnMainThreadAsync(task, new ParseCallback2<Void, ParseException>() { // from class: com.parse.ParseTaskUtils.1
            @Override // com.parse.ParseCallback2
            public void done(Void r1, ParseException parseException) {
                parseCallback1.done(parseException);
            }
        }, z);
    }

    static <T> Task<T> callbackOnMainThreadAsync(Task<T> task, ParseCallback2<T, ParseException> parseCallback2) {
        return callbackOnMainThreadAsync((Task) task, (ParseCallback2) parseCallback2, false);
    }

    static <T> Task<T> callbackOnMainThreadAsync(Task<T> task, final ParseCallback2<T, ParseException> parseCallback2, final boolean z) {
        if (parseCallback2 == null) {
            return task;
        }
        final Task.TaskCompletionSource taskCompletionSourceCreate = Task.create();
        task.continueWith(new Continuation<T, Void>() { // from class: com.parse.ParseTaskUtils.2
            @Override // bolts.Continuation
            public Void then(final Task<T> task2) throws Exception {
                if (task2.isCancelled() && !z) {
                    taskCompletionSourceCreate.setCancelled();
                    return null;
                }
                ParseExecutors.main().execute(new Runnable() { // from class: com.parse.ParseTaskUtils.2.1
                    @Override // java.lang.Runnable
                    public void run() {
                        try {
                            Exception error = task2.getError();
                            if (error != null && !(error instanceof ParseException)) {
                                error = new ParseException(error);
                            }
                            parseCallback2.done(task2.getResult(), (ParseException) error);
                            if (task2.isCancelled()) {
                                taskCompletionSourceCreate.setCancelled();
                            } else if (task2.isFaulted()) {
                                taskCompletionSourceCreate.setError(task2.getError());
                            } else {
                                taskCompletionSourceCreate.setResult(task2.getResult());
                            }
                        } catch (Throwable th) {
                            if (task2.isCancelled()) {
                                taskCompletionSourceCreate.setCancelled();
                            } else if (task2.isFaulted()) {
                                taskCompletionSourceCreate.setError(task2.getError());
                            } else {
                                taskCompletionSourceCreate.setResult(task2.getResult());
                            }
                            throw th;
                        }
                    }
                });
                return null;
            }
        });
        return (Task<T>) taskCompletionSourceCreate.getTask();
    }
}
