package sfs2x.fsm;

import java.util.ArrayList;
import java.util.List;

/* JADX INFO: loaded from: classes7.dex */
public class FiniteStateMachine {
    private int currentStateName;
    private List<FSMState> states = new ArrayList();
    private Object locker = new Object();

    public void addState(int i) {
        FSMState fSMState = new FSMState();
        fSMState.setStateName(i);
        this.states.add(fSMState);
    }

    public void addStateTransition(int i, int i2, int i3) {
        findStateObjByName(i).addTransition(i3, i2);
    }

    public int applyTransition(int i) {
        int iApplyTransition;
        synchronized (this.locker) {
            iApplyTransition = findStateObjByName(this.currentStateName).applyTransition(i);
            this.currentStateName = iApplyTransition;
        }
        return iApplyTransition;
    }

    public int getCurrentState() {
        int i;
        synchronized (this.locker) {
            i = this.currentStateName;
        }
        return i;
    }

    public void setCurrentState(int i) {
        this.currentStateName = i;
    }

    private FSMState findStateObjByName(int i) {
        for (FSMState fSMState : this.states) {
            if (i == fSMState.getStateName()) {
                return fSMState;
            }
        }
        return null;
    }

    public void addAllStates(int i) {
        for (int i2 = 0; i2 < i; i2++) {
            addState(i2);
        }
    }
}
