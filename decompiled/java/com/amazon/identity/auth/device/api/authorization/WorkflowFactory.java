package com.amazon.identity.auth.device.api.authorization;

import org.json.JSONObject;

/* JADX INFO: loaded from: classes.dex */
public final class WorkflowFactory {
    private WorkflowFactory() {
    }

    public static Workflow workflowNamed(String str) {
        return new GenericWorkflow(str);
    }

    public static Workflow workflowNamed(String str, JSONObject jSONObject) {
        return new GenericWorkflow(str, jSONObject);
    }

    static final class GenericWorkflow implements Workflow {
        private final String name;
        private final JSONObject workflowData;

        GenericWorkflow(String str) {
            this(str, null);
        }

        GenericWorkflow(String str, JSONObject jSONObject) {
            if (str == null) {
                throw new IllegalArgumentException("Workflow must have a name");
            }
            this.name = str;
            this.workflowData = jSONObject;
        }

        @Override // com.amazon.identity.auth.device.api.authorization.Workflow
        public String getName() {
            return this.name;
        }

        @Override // com.amazon.identity.auth.device.api.authorization.Workflow
        public JSONObject getWorkflowData() {
            JSONObject jSONObject = this.workflowData;
            return jSONObject == null ? new JSONObject() : jSONObject;
        }

        public int hashCode() {
            String str = this.name;
            int iHashCode = ((str == null ? 0 : str.hashCode()) + 31) * 31;
            JSONObject jSONObject = this.workflowData;
            return iHashCode + (jSONObject != null ? jSONObject.hashCode() : 0);
        }

        public boolean equals(Object obj) {
            if (this == obj) {
                return true;
            }
            if (obj == null || getClass() != obj.getClass()) {
                return false;
            }
            GenericWorkflow genericWorkflow = (GenericWorkflow) obj;
            String str = this.name;
            if (str == null) {
                if (genericWorkflow.name != null) {
                    return false;
                }
            } else if (!str.equals(genericWorkflow.name)) {
                return false;
            }
            JSONObject jSONObject = this.workflowData;
            if (jSONObject == null) {
                if (genericWorkflow.workflowData != null) {
                    return false;
                }
            } else if (!jSONObject.equals(genericWorkflow.workflowData)) {
                return false;
            }
            return true;
        }
    }
}
