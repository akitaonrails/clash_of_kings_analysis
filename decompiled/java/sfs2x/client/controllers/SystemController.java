package sfs2x.client.controllers;

import com.smartfoxserver.v2.entities.data.ISFSArray;
import com.smartfoxserver.v2.exceptions.SFSException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import sfs2x.client.ISmartFox;
import sfs2x.client.bitswarm.BaseController;
import sfs2x.client.bitswarm.BitSwarmClient;
import sfs2x.client.bitswarm.IMessage;
import sfs2x.client.entities.Room;
import sfs2x.client.entities.SFSRoom;
import sfs2x.client.entities.SFSUser;
import sfs2x.client.entities.User;
import sfs2x.client.entities.managers.IRoomManager;
import sfs2x.client.entities.variables.SFSUserVariable;

/* JADX INFO: loaded from: classes7.dex */
public class SystemController extends BaseController {
    private static final String RES_HANDLERS_PACKAGE = "sfs2x.client.controllers.system.";
    private BitSwarmClient bitSwarm;
    private Map<String, IResHandler> responseHandlerCache;
    private Map<Integer, String> responseHandlers;
    private ISmartFox sfs;

    public SystemController() {
        initRequestHandlers();
    }

    public SystemController(ISmartFox iSmartFox) {
        this();
        this.sfs = iSmartFox;
    }

    public SystemController(BitSwarmClient bitSwarmClient) {
        this();
        this.bitSwarm = bitSwarmClient;
        this.sfs = bitSwarmClient.getSfs();
    }

    private void initRequestHandlers() {
        this.responseHandlers = new ConcurrentHashMap();
        this.responseHandlerCache = new ConcurrentHashMap();
        this.responseHandlers.put(0, "ResHandshake");
        this.responseHandlers.put(1, "ResLogin");
        this.responseHandlers.put(2, "ResLogout");
        this.responseHandlers.put(4, "ResJoinRoom");
        this.responseHandlers.put(6, "ResCreateRoom");
        this.responseHandlers.put(7, "ResGenericMessage");
        this.responseHandlers.put(8, "ResChangeRoomName");
        this.responseHandlers.put(9, "ResChangeRoomPassword");
        this.responseHandlers.put(19, "ResChangeRoomCapacity");
        this.responseHandlers.put(11, "ResSetRoomVariables");
        this.responseHandlers.put(12, "ResSetUserVariables");
        this.responseHandlers.put(13, "ResCallExtension");
        this.responseHandlers.put(15, "ResSubscribeRoomGroup");
        this.responseHandlers.put(16, "ResUnsubscribeRoomGroup");
        this.responseHandlers.put(17, "ResSpectatorToPlayer");
        this.responseHandlers.put(18, "ResPlayerToSpectator");
        this.responseHandlers.put(200, "ResInitBuddyList");
        this.responseHandlers.put(201, "ResAddBuddy");
        this.responseHandlers.put(203, "ResRemoveBuddy");
        this.responseHandlers.put(202, "ResBlockBuddy");
        this.responseHandlers.put(205, "ResGoOnline");
        this.responseHandlers.put(204, "ResSetBuddyVariables");
        this.responseHandlers.put(27, "ResFindRooms");
        this.responseHandlers.put(28, "ResFindUsers");
        this.responseHandlers.put(300, "ResInviteUsers");
        this.responseHandlers.put(301, "ResInvitationReply");
        this.responseHandlers.put(303, "ResQuickJoinGame");
        this.responseHandlers.put(29, "ResPingPong");
        this.responseHandlers.put(30, "ResSetUserPosition");
        this.responseHandlers.put(600, "GameServerConnectionRequired");
        this.responseHandlers.put(1000, "ResUserEnterRoom");
        this.responseHandlers.put(1001, "ResUserCountChange");
        this.responseHandlers.put(1002, "ResUserLost");
        this.responseHandlers.put(1003, "ResRoomLost");
        this.responseHandlers.put(1004, "ResUserExitRoom");
        this.responseHandlers.put(1005, "ResClientDisconnect");
        this.responseHandlers.put(1006, "ResReconnectionFailure");
        this.responseHandlers.put(1007, "ResSetMMOItemVariable");
        this.responseHandlers.put(1600, "ResLoadBalancerError");
    }

    @Override // sfs2x.client.bitswarm.BaseController, sfs2x.client.bitswarm.IController
    public void handleMessage(IMessage iMessage) {
        IResHandler iResHandler;
        if (this.sfs.isDebug()) {
            this.log.info("Message: " + getEvtName(iMessage.getId()) + " " + iMessage);
        }
        String str = this.responseHandlers.get(Integer.valueOf(iMessage.getId()));
        if (str != null) {
            try {
                if (this.responseHandlerCache.containsKey(str)) {
                    iResHandler = this.responseHandlerCache.get(str);
                } else {
                    iResHandler = (IResHandler) Class.forName(RES_HANDLERS_PACKAGE + str).newInstance();
                    this.responseHandlerCache.put(str, iResHandler);
                }
                iResHandler.handleResponse(this.sfs, this, iMessage);
                return;
            } catch (ClassNotFoundException unused) {
                this.log.warn(String.format("Cannot instantiate handler for eventId: %s, %s, Class: %s.%s", Integer.valueOf(iMessage.getId()), str, RES_HANDLERS_PACKAGE, str));
                return;
            } catch (Exception e) {
                this.log.warn("Error in handling event: " + e);
                e.printStackTrace();
                return;
            }
        }
        this.log.warn("Unknown message id: " + iMessage.getId());
    }

    private String getEvtName(int i) {
        return this.responseHandlers.get(Integer.valueOf(i));
    }

    public void populateRoomList(ISFSArray iSFSArray) throws SFSException {
        IRoomManager roomManager = this.sfs.getRoomManager();
        for (int i = 0; i < iSFSArray.size(); i++) {
            roomManager.replaceRoom(SFSRoom.fromSFSArray(iSFSArray.getSFSArray(i)));
        }
    }

    public User getOrCreateUser(ISFSArray iSFSArray, boolean z, Room room) throws SFSException {
        User userById = this.sfs.getUserManager().getUserById(iSFSArray.getInt(0).intValue());
        if (userById == null) {
            userById = SFSUser.fromSFSArray(iSFSArray, room);
            userById.setUserManager(this.sfs.getUserManager());
        } else if (room != null) {
            userById.setPlayerId(iSFSArray.getShort(3).shortValue(), room);
            ISFSArray sFSArray = iSFSArray.getSFSArray(4);
            for (int i = 0; i < sFSArray.size(); i++) {
                userById.setVariable(SFSUserVariable.fromSFSArray(sFSArray.getSFSArray(i)));
            }
        }
        if (z) {
            this.sfs.getUserManager().addUser(userById);
        }
        return userById;
    }
}
