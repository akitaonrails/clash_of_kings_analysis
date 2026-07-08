package sfs2x.client.requests;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import sfs2x.client.entities.variables.RoomVariable;

/* JADX INFO: loaded from: classes7.dex */
public class RoomSettings {
    private RoomEvents events;
    private RoomExtension extension;
    private String name;
    private RoomPermissions permissions;
    private String password = "";
    private boolean isGame = false;
    private int maxUsers = 10;
    private int maxSpectators = 0;
    private int maxVariables = 5;
    private String groupId = "default";
    private List<RoomVariable> variables = new ArrayList();
    private boolean allowOwnerInvitation = true;

    public RoomSettings(String str) {
        this.name = str;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String str) {
        this.name = str;
    }

    public String getPassword() {
        return this.password;
    }

    public void setPassword(String str) {
        this.password = str;
    }

    public boolean isGame() {
        return this.isGame;
    }

    public void setGame(boolean z) {
        this.isGame = z;
    }

    public int getMaxUsers() {
        return this.maxUsers;
    }

    public void setMaxUsers(int i) {
        this.maxUsers = i;
    }

    public int getMaxVariables() {
        return this.maxVariables;
    }

    public void setMaxVariables(int i) {
        this.maxVariables = i;
    }

    public int getMaxSpectators() {
        return this.maxSpectators;
    }

    public void setMaxSpectators(int i) {
        this.maxSpectators = i;
    }

    public List<RoomVariable> getVariables() {
        return this.variables;
    }

    public void setVariables(List<RoomVariable> list) {
        this.variables = Collections.unmodifiableList(new ArrayList(list));
    }

    public RoomPermissions getPermissions() {
        return this.permissions;
    }

    public void setPermissions(RoomPermissions roomPermissions) {
        this.permissions = roomPermissions;
    }

    public RoomEvents getEvents() {
        return this.events;
    }

    public void setEvents(RoomEvents roomEvents) {
        this.events = roomEvents;
    }

    public RoomExtension getExtension() {
        return this.extension;
    }

    public void setExtension(RoomExtension roomExtension) {
        this.extension = roomExtension;
    }

    public String getGroupId() {
        return this.groupId;
    }

    public void setGroupId(String str) {
        this.groupId = str;
    }

    public boolean allowOwnerOnlyInvitation() {
        return this.allowOwnerInvitation;
    }

    public void setAllowOwnerOnlyInvitation(boolean z) {
        this.allowOwnerInvitation = z;
    }
}
