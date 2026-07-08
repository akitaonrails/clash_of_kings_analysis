local RoomController = class("RoomController")

local s_room_instance = nil

function RoomController.getInstance()
    if not s_room_instance then
        s_room_instance = RoomController.new()
    end

    return s_room_instance
end

function RoomController:ctor()
    self.phaseConfig = {}
    --段位
    self.phaseId = ""
    --星数
    self.star = 0
end

function RoomController:reqRoomBase()
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomBase()
end

function RoomController:reqRoomList(refresh)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomList(refresh)
end

function RoomController:reqRoomSearch(roomId)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomSearch(roomId)
end

function RoomController:reqRoomCreate(phaseId, key)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomCreate(phaseId, key)
end

function RoomController:reqRoomSet(roomId, phaseId, key)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomSet(roomId, phaseId, key)
end

function RoomController:reqRoomEnter(roomId, key)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomEnter(roomId, key)
end

function RoomController:reqRoomEnterOneKey()
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomEnterOneKey()
end

function RoomController:reqRoomKnock(uid)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomKnock(uid)
end

function RoomController:reqRoomPos(camp, pos)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomPos(camp, pos)
end

function RoomController:reqRoomReady(state)
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomReady(state)
end

function RoomController:reqRoomLeave()
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomLeave()
end

function RoomController:reqRoomStart()
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomStart()
end

function RoomController:reqRoomBattle()
    GameController:call("showWaitInterface")
    
    Drequire("game.worldCraft.room.RoomCommands"):reqRoomBattle()
end

function RoomController:parseData(data)
    if data.phaseId then
        self.phaseId = data.phaseId
    end

    if data.star then
        self.star = atoi(data.star)
    end
end

function RoomController:lazyInitConfig()
    if table_is_empty(self.phaseConfig) then
        self.phaseConfig = CCCommonUtilsForLua:getGroupByKey("wcb_room_rank")
        dump(self.phaseConfig, "wcb_room_rank")
    end
end

function RoomController:getPhaseConfig()
    self:lazyInitConfig()
    
    return self.phaseConfig
end

function RoomController:getPhaseName(phaseId, star)
    self:lazyInitConfig()

    if self.phaseConfig[phaseId] then
        local data = self.phaseConfig[phaseId]
        local name = splitString(data.name, "|")
        if table.getn(name) == 2 then
            return getLang(name[1], getLang(name[2]))
        else
            return getLang(name[1], star or "*")
        end
    end

    return ""
end

function RoomController:getPhaseIcon(phaseId)
    self:lazyInitConfig()

    if self.phaseConfig[phaseId] then
        local data = self.phaseConfig[phaseId]
        return string.join("", data.icon or "", ".png")
    end

    return ""
end

function RoomController:getPhaseSmallIcon(phaseId)
    self:lazyInitConfig()

    if self.phaseConfig[phaseId] then
        local data = self.phaseConfig[phaseId]
        return string.join("", data.smallIcon or "", ".png")
    end

    return ""
end

function RoomController:getPhaseRange(phaseId)
    local pSlots = splitString(phaseId, ";")

    local range = {}

    if pSlots[1] == pSlots[2] then
        table.insert(range, 
                            {
                                text = getLang("52034551")
                            }
                        )
    elseif pSlots[1] == "-1" then
        local phaseName = self:getPhaseName(pSlots[2])
        local phaseIcon = self:getPhaseSmallIcon(pSlots[2])
        table.insert(range, 
                            {
                                text = getLang("52034553", phaseName),
                                icon = phaseIcon,
                            }
                        )
    elseif pSlots[2] == "-1" then
        local phaseName = self:getPhaseName(pSlots[1])
        local phaseIcon = self:getPhaseSmallIcon(pSlots[1])
        table.insert(range, 
                            {
                                text = getLang("52034552", phaseName),
                                icon = phaseIcon,
                            }
                        )
    else
        local phaseName = self:getPhaseName(pSlots[1])
        local phaseIcon = self:getPhaseSmallIcon(pSlots[1])
        table.insert(range, 
                            {
                                text = phaseName,
                                icon = phaseIcon,
                            }
                        )

        local phaseName = self:getPhaseName(pSlots[2])
        local phaseIcon = self:getPhaseSmallIcon(pSlots[2])
        table.insert(range, 
                            {
                                text = phaseName,
                                icon = phaseIcon,
                            }
                        )
    end

    return range
end

function RoomController:isPhaseSatisfy(phaseId)
    local pSlots = splitString(phaseId, ";")

    if pSlots[1] == "-1" then pSlots[1] = 0 end
    if pSlots[2] == "-1" then pSlots[2] = 2147483647 end

    return pSlots[1] <= atoi(self.phaseId) and atoi(self.phaseId) <= pSlots[2]
end

function RoomController:enterRoom(data)
    local view = Drequire("game.worldCraft.room.RoomView").new(data)
    PopupViewController:addPopupInView(view)
end

function RoomController:showActivity()
    if DynamicResourceController2:call("checkDynamicResource", "WorldCraft_face") == false then
        DynamicResourceController2:call("bringFront", "WorldCraft_face")
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
        return
    end

    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_room")

    local view = Drequire("game.worldCraft.room.RoomListView"):create()
    PopupViewController:addPopupInView(view)
end

function RoomController:purge()

end

return RoomController