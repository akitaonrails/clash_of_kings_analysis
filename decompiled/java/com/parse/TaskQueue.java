package com.parse;

import bolts.Continuation;
import bolts.Task;
import java.util.Arrays;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

/* JADX INFO: loaded from: classes5.dex */
class TaskQueue {
    private final Lock lock = new ReentrantLock();
    private Task<Void> tail;

    TaskQueue() {
    }

    private Task<Void> getTaskToAwait() {
        this.lock.lock();
        try {
            Task<Void> taskForResult = this.tail;
            if (taskForResult == null) {
                taskForResult = Task.forResult(null);
            }
            return taskForResult.continueWith(new Continuation<Void, Void>() { // from class: com.parse.TaskQueue.1
                @Override // bolts.Continuation
                public Void then(Task<Void> task) throws Exception {
                    return null;
                }
            });
        } finally {
            this.lock.unlock();
        }
    }

    <T> Task<T> enqueue(Continuation<Void, Task<T>> continuation) {
        this.lock.lock();
        try {
            Task<Void> taskForResult = this.tail;
            if (taskForResult == null) {
                taskForResult = Task.forResult(null);
            }
            try {
                try {
                    Task<T> taskThen = continuation.then(getTaskToAwait());
                    this.tail = Task.whenAll(Arrays.asList(taskForResult, taskThen));
                    return taskThen;
                } catch (RuntimeException e) {
                    throw e;
                }
            } catch (Exception e2) {
                throw new RuntimeException(e2);
            }
        } finally {
            this.lock.unlock();
        }
    }

    static <T> Continuation<T, Task<T>> waitFor(final Task<Void> task) {
        return new Continuation<T, Task<T>>() { // from class: com.parse.TaskQueue.2
            @Override // bolts.Continuation
            public Task<T> then(final Task<T> task2) throws Exception {
                return task.continueWithTask(new Continuation<Void, Task<T>>() { // from class: com.parse.TaskQueue.2.1
                    /* JADX WARN: Can't rename method to resolve collision */
                    @Override // bolts.Continuation
                    public Task<T> then(Task<Void> task3) throws Exception {
                        return task2;
                    }
                });
            }
        };
    }

    Lock getLock() {
        return this.lock;
    }

    void waitUntilFinished() throws InterruptedException {
        this.lock.lock();
        try {
            Task<Void> task = this.tail;
            if (task == null) {
                return;
            }
            task.waitForCompletion();
        } finally {
            this.lock.unlock();
        }
    }
}
