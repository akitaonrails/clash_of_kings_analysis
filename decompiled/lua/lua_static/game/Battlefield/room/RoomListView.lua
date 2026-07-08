local RoomListView = class("RoomListView", PopupBaseView)

function RoomListView:ctor()
    Drequire("game.Battlefield.room.RoomListView_ui"):create(self, 1)
    self.ctl = require("game.Battlefield.room.RoomManager").getInstance()
    self.selectId = ""
end

local function sort(room1, room2)
    local rest1 = atoi(room1.max) - atoi(room1.cur)
    local rest2 = atoi(room2.max) - atoi(room2.cur)

    if rest1 ~= rest2 then
        return rest1 < rest2
    else
        return room1.time < room2.time
    end
end

function RoomListView:refreshView(param)
    local data = dictToLuaTable(param)

    if table.isNilOrEmpty(data.list) == false then
        table.sort(data.list, sort)
    
        local function callback(id) return self.selectId == id end
        for _, room in ipairs(data.list) do
            room.selectCb = callback
        end
        self.ui.m_pControlButton48:setEnabled(true)
        self.ui.m_quickBtn:setEnabled(true)
    else
        data.list = {}
        self.ui.m_pControlButton48:setEnabled(false)
        self.ui.m_quickBtn:setEnabled(false)
    end
    self.ui:setTableViewDataSource("m_listView", data.list)
end

function RoomListView:tableCellTouched(tab, cell)
    if cell then
        self.selectId = cell.info.id
        cell:onClickJoin()
        CCSafeNotificationCenter:postNotification("msg.pubg.select")
    end
end

function RoomListView:onEnter()
    self.ctl:reqRoomList()
    registerScriptObserver(self, self.refreshView, "msg.pubg.roomList")
end

function RoomListView:onExit()
    unregisterScriptObserver(self, "msg.pubg.roomList")
end

function RoomListView:onClickRefresh()
    self.selectId = ""
    self.ctl:reqRoomList()
end

function RoomListView:onClickCreate()
    local view = Drequire("game.Battlefield.room.RoomSetView").new(1)
    PopupViewController:addPopupView(view)
end

function RoomListView:onClickSearch()
    local view = Drequire("game.Battlefield.room.RoomSetView").new(2)
    PopupViewController:addPopupView(view)
end

function RoomListView:onClickQuick()
    self.ctl:quickJoin()
end

function RoomListView:onClickBtnInfo()
    FaqHelper:call("showSingleFAQ", "45320")
end

return RoomListView