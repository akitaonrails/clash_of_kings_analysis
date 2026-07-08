package sfs2x.client.entities.managers;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;
import sfs2x.client.ISmartFox;
import sfs2x.client.entities.MMORoom;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.User;

/* JADX INFO: loaded from: classes7.dex */
public class SFSRoomManager implements IRoomManager {
    private String ownerZone;
    protected final ISmartFox smartFox;
    private final Set<String> groups = new HashSet();
    private final Map<Integer, Room> roomsById = new HashMap();
    private final Map<String, Room> roomsByName = new HashMap();
    private final Lock globalLock = new ReentrantLock();

    public SFSRoomManager(ISmartFox iSmartFox) {
        this.smartFox = iSmartFox;
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public String getOwnerZone() {
        return this.ownerZone;
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void addRoom(Room room) {
        addRoom(room, true);
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void addRoom(Room room, boolean z) {
        this.globalLock.lock();
        try {
            this.roomsById.put(Integer.valueOf(room.getId()), room);
            this.roomsByName.put(room.getName(), room);
            if (z) {
                addGroup(room.getGroupId());
            } else {
                room.setManaged(false);
            }
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void addGroup(String str) {
        synchronized (this.groups) {
            this.groups.add(str);
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public Room replaceRoom(Room room) {
        return replaceRoom(room, true);
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public Room replaceRoom(Room room, boolean z) {
        Room roomById = getRoomById(room.getId());
        if (roomById != null) {
            roomById.merge(room);
            return roomById;
        }
        addRoom(room, z);
        return room;
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void removeGroup(String str) {
        synchronized (this.groups) {
            this.groups.remove(str);
            for (Room room : getRoomListFromGroup(str)) {
                if (!room.isJoined()) {
                    removeRoom(room);
                } else {
                    room.setManaged(false);
                }
            }
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public boolean containsGroup(String str) {
        boolean zContains;
        synchronized (this.groups) {
            zContains = this.groups.contains(str);
        }
        return zContains;
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public boolean containsRoom(int i) {
        this.globalLock.lock();
        try {
            return this.roomsById.containsKey(Integer.valueOf(i));
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public boolean containsRoom(String str) {
        this.globalLock.lock();
        try {
            return this.roomsByName.containsKey(str);
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public boolean containsRoomInGroup(int i, String str) {
        Iterator<Room> it = getRoomListFromGroup(str).iterator();
        while (it.hasNext()) {
            if (it.next().getId() == i) {
                return true;
            }
        }
        return false;
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public boolean containsRoomInGroup(String str, String str2) {
        Iterator<Room> it = getRoomListFromGroup(str2).iterator();
        while (it.hasNext()) {
            if (it.next().getName().equals(str)) {
                return true;
            }
        }
        return false;
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void changeRoomName(Room room, String str) {
        this.globalLock.lock();
        try {
            String name = room.getName();
            room.setName(str);
            this.roomsByName.put(str, room);
            this.roomsByName.remove(name);
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void changeRoomPasswordState(Room room, boolean z) {
        room.setPasswordProtected(z);
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void changeRoomCapacity(Room room, int i, int i2) {
        room.setMaxUsers(i);
        room.setMaxSpectators(i2);
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public Room getRoomById(int i) {
        this.globalLock.lock();
        try {
            if (this.roomsById.containsKey(Integer.valueOf(i))) {
                return this.roomsById.get(Integer.valueOf(i));
            }
            this.globalLock.unlock();
            return null;
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public Room getRoomByName(String str) {
        this.globalLock.lock();
        try {
            if (this.roomsByName.containsKey(str)) {
                return this.roomsByName.get(str);
            }
            this.globalLock.unlock();
            return null;
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public List<Room> getRoomList() {
        this.globalLock.lock();
        try {
            return new ArrayList(this.roomsById.values());
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public int getRoomCount() {
        this.globalLock.lock();
        try {
            return this.roomsById.size();
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public List<String> getRoomGroups() {
        ArrayList arrayList;
        synchronized (this.groups) {
            arrayList = new ArrayList(this.groups);
        }
        return arrayList;
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public List<Room> getRoomListFromGroup(String str) {
        this.globalLock.lock();
        try {
            ArrayList arrayList = new ArrayList();
            for (Room room : this.roomsById.values()) {
                if (room.getGroupId().equals(str)) {
                    arrayList.add(room);
                }
            }
            return arrayList;
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public List<Room> getJoinedRooms() {
        this.globalLock.lock();
        try {
            ArrayList arrayList = new ArrayList();
            for (Room room : this.roomsById.values()) {
                if (room.isJoined()) {
                    arrayList.add(room);
                }
            }
            return arrayList;
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public List<Room> getUserRooms(User user) {
        this.globalLock.lock();
        try {
            ArrayList arrayList = new ArrayList();
            for (Room room : this.roomsById.values()) {
                if (room.containsUser(user)) {
                    arrayList.add(room);
                }
            }
            return arrayList;
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void removeRoom(Room room) {
        removeRoom(room.getId(), room.getName());
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void removeRoomById(int i) {
        this.globalLock.lock();
        try {
            if (this.roomsById.containsKey(Integer.valueOf(i))) {
                removeRoom(i, this.roomsById.get(Integer.valueOf(i)).getName());
            }
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void removeRoomByName(String str) {
        this.globalLock.lock();
        try {
            if (this.roomsByName.containsKey(str)) {
                removeRoom(this.roomsByName.get(str).getId(), str);
            }
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public void removeUser(User user) {
        this.globalLock.lock();
        try {
            for (Room room : this.roomsById.values()) {
                if (!(room instanceof MMORoom) && room.containsUser(user)) {
                    room.removeUser(user);
                }
            }
        } finally {
            this.globalLock.unlock();
        }
    }

    @Override // sfs2x.client.entities.managers.IRoomManager
    public ISmartFox getSmartFox() {
        return this.smartFox;
    }

    private void removeRoom(int i, String str) {
        this.globalLock.lock();
        try {
            this.roomsById.remove(Integer.valueOf(i));
            this.roomsByName.remove(str);
        } finally {
            this.globalLock.unlock();
        }
    }
}
