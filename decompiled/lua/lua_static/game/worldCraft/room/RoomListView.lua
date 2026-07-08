local RoomListView = class("RoomListView", PopupBaseView)

function RoomListView:ctor()
    self.filterParams = 
                        {
                            access = "-1",
                            phase1 = "-1",
                            phase2 = "-1",
                        }

    self.filterDirty = false
    self.selectRoomId = ""
    self.selectRoomData = nil
    self.searchRoomId = ""

    self.ctrl = require("game.worldCraft.room.RoomController").getInstance()
    Drequire("game.worldCraft.room.RoomListView_ui"):create(self, 1)
    self:initView()
end

function RoomListView:initView()
    -- --规避玩家还在房间的问题
    -- self.ctrl:reqRoomLeave() 
    addLoadingAni(self.ui.m_loadingNode)

    self.m_editBox = self:createEditBox()
end

function RoomListView:editBoxReturn()
	self.searchRoomId = self.m_editBox:getText()
end

function RoomListView:createEditBox()
    local editSize = self.ui.m_editNode:getContentSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
    local editBox = CCEditBox:create(editSize, editpic)
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    editBox:setFontColor(cc.c3b(255, 255, 255))
    -- editBox:setPlaceholderFontColor(cc.c3b(96, 93, 91))
    editBox:setPlaceHolder(getLang("52034526"))
    editBox:setMaxLength(6)
    editBox:setFontSize(14)
    editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_editNode:addChild(editBox)

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(editBox)     
        end
    end
    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

    return editBox
end

--是否满员 > 段位是否满足 > 房间人数 > 房间状态
local function sort(r1, r2)
    local full1 = (r1.now == r1.max) 
    local full2 = (r2.now == r2.max)
    
    if full1 ~= full2 then
        return full1 and true or false
    end
    
    -- local statisfy1 = require("game.worldCraft.room.RoomController").getInstance():isPhaseSatisfy(r1.phaseId)
    -- local statisfy2 = require("game.worldCraft.room.RoomController").getInstance():isPhaseSatisfy(r2.phaseId)

    -- if statisfy1 ~= statisfy2 then
    --     return statisfy2 and true or false
    -- end
    
    if r1.now ~= r2.now then
        return atoi(r1.now) < atoi(r2.now)
    end

    if r1.lock ~= r2.lock then
        return atoi(r2.lock) < atoi(r1.lock)
    else
        return false
    end
end

function RoomListView:refreshView(params)
    removeLoadingAni(self.ui.m_loadingNode)

    local data = dictToLuaTable(params)
    self.roomList = data.rooms or {}
    table.sort(self.roomList, sort)

    if table.getn(self.roomList) > 0 then
        self.selectRoomId = self.roomList[1].id
        self.selectRoomData = self.roomList[1]
    end

    local function select(roomId) return self.selectRoomId == roomId end

    for _, room in ipairs(self.roomList) do
        room.selectCb = select
    end

    if self.filterDirty then
        self:filterRooms()
    else
        self.showData = clone(self.roomList)
        self.ui:setTableViewDataSource("m_listView", self.showData)
        
        if table.getn(self.showData) == 0 then
            self.ui.m_noDataText:setString(getLang("52034554"))
        else
            self.ui.m_noDataText:setString("")
        end
    end

    --有房间触发一键进入
    if data.roomId then self:onClickOnekey() end
end

function RoomListView:filterRooms()
    self.showData = {}

    for _, room in ipairs(self.roomList) do
        local accessOk = true
        -- local phaseOk = true

        if self.filterParams.access ~= "-1" then
            accessOk = (room.lock == self.filterParams.access)
        end

        -- local s1 = atoi(self.filterParams.phase1)
        -- if s1 == -1 then s1 = 0 end

        -- local e1 = atoi(self.filterParams.phase2)
        -- if e1 == -1 then e1 = 2147483647 end

        -- local pSlots = splitString(room.phaseId, ";")
        -- local s2 = atoi(pSlots[1])
        -- local e2 = atoi(pSlots[2])
        -- if s2 == -1 then s2 = 0 end
        -- if e2 == -1 then e2 = 2147483647 end

        -- if math.max(s1, s2) > math.min(e1, e2) then
        --     phaseOk = false
        -- end

        if accessOk then
            table.insert(self.showData, room)
        end
    end

    self.ui:setTableViewDataSource("m_listView", self.showData)

    if table.getn(self.showData) == 0 then
        self.ui.m_noDataText:setString(getLang("52034555"))
    else
        self.ui.m_noDataText:setString("")
    end
end

function RoomListView:accessHandler(param)
    local data = dictToLuaTable(param)
    self.filterParams.access = data.access

    self:refreshAccessFilter()

    self.ui.m_arrowSp1:setVisible(true)
    self.ui.m_filterBtn1:setEnabled(true)

    self:filterRooms()
end

function RoomListView:phaseHandler(param)
    local data = dictToLuaTable(param)

    if data.phase1 then
        self.filterParams.phase1 = data.phase1

        self.ui.m_arrowSp2:setVisible(true)
        self.ui.m_filterBtn2:setEnabled(true)

        self:refreshPhaseFilter(self.ui.m_phaseIcon1, self.ui.m_filterText2, data.phase1, "52034552")
    else
        self.filterParams.phase2 = data.phase2

        self.ui.m_arrowSp3:setVisible(true)
        self.ui.m_filterBtn3:setEnabled(true)

        self:refreshPhaseFilter(self.ui.m_phaseIcon2, self.ui.m_filterText3, data.phase2, "52034553")
    end

    self:filterRooms()
end

function RoomListView:refreshPhaseFilter(icon, text, phaseId, suffix)
    if phaseId == "-1" then
        text:setString(getLang("52034559"))
    else
        local phaseName = self.ctrl:getPhaseName(phaseId)
        text:setString(getLang(suffix, phaseName))

        local iconPath = self.ctrl:getPhaseSmallIcon(phaseId)
        local sf = CCLoadSprite:call("loadResource", iconPath)
        if sf then
            icon:setSpriteFrame(sf)
            icon:setVisible(true)
        end
    end
end

function RoomListView:refreshAccessFilter()
    if self.filterParams.access == "0" then
        self.ui.m_filterText1:setString(getLang("52034561"))
    elseif self.filterParams.access == "1" then
        self.ui.m_filterText1:setString(getLang("52034560"))
    else
        self.ui.m_filterText1:setString(getLang("52034559"))
    end

    self.m_editBox:setEnabled(true)
end

function RoomListView:filterClose()
    self.ui.m_arrowSp1:setVisible(true)
    self.ui.m_filterBtn1:setEnabled(true)
    self:refreshAccessFilter()

    self.ui.m_arrowSp2:setVisible(true)
    self.ui.m_filterBtn2:setEnabled(true)

    self.ui.m_arrowSp3:setVisible(true)
    self.ui.m_filterBtn3:setEnabled(true)

    self.m_editBox:setEnabled(true)
end

function RoomListView:onEnter()
    self.ctrl:reqRoomList(false)
    registerScriptObserver(self, self.refreshView, "msg.craft.roomList")
    registerScriptObserver(self, self.accessHandler, "msg.craft.access")
    -- registerScriptObserver(self, self.phaseHandler, "msg.craft.phase")
    registerScriptObserver(self, self.filterClose, "msg.filter.close")
end

function RoomListView:onExit()
    unregisterScriptObserver(self, "msg.craft.roomList")
    unregisterScriptObserver(self, "msg.craft.access")
    -- unregisterScriptObserver(self, "msg.craft.phase")
    unregisterScriptObserver(self, "msg.filter.close")
end

function RoomListView:tableCellTouched(tab, cell)
    if cell and cell.info then
        self.selectRoomId = cell.info.id
        self.selectRoomData = cell.info
        CCSafeNotificationCenter:postNotification("msg.craft.select")
    end
end

function RoomListView:onClickRefresh()
    self.ctrl:reqRoomList(true)
    addLoadingAni(self.ui.m_loadingNode)
end

function RoomListView:onClickSearch()
    if self.searchRoomId == "" then
        LuaController:flyHint("", "", getLang("52034558"))
    else
        self.ctrl:reqRoomSearch(self.searchRoomId)
    end
end

function RoomListView:onClickOnekey()
    self.ctrl:reqRoomEnterOneKey()
end

function RoomListView:onClickCreate()
    local view = Drequire("game.worldCraft.room.RoomSetView").new()
    PopupViewController:addPopupView(view)
end

function RoomListView:onClickEnter()
    if self.selectRoomId ~= "" then
        if self.selectRoomData.lock == "1" then
            local view = Drequire("game.worldCraft.room.PasswordView").new(self.selectRoomId)
            PopupViewController:addPopupView(view)
        else
            self.ctrl:reqRoomEnter(self.selectRoomId)
        end
    end
end

function RoomListView:addFilter(btn, filter)
    btn:setEnabled(false)

    local parent = btn:getParent()
    local x, y = btn:getPosition()
    local size = btn:getContentSize()
    
    if parent then
        filter:setAnchorPoint(ccp(0, 1))
        filter:ignoreAnchorPointForPosition(false)
        filter:setPosition(x, y + size.height / 2)
        parent:addChild(filter)
    end
end

function RoomListView:onClickFilter1()
    self.ui.m_arrowSp1:setVisible(false)
    self.m_editBox:setEnabled(false)

    local size = cc.size(210, 144)
    local fData = 
    {
        {
            text = getLang("52034559"),
            postKey = "msg.craft.access",
            value = "-1",
        },
        {
            text = getLang("52034560"),
            postKey = "msg.craft.access",
            value = "1",
        },
        {
            text = getLang("52034561"),
            postKey = "msg.craft.access",
            value = "0",
        }
    }
    
    local filter = Drequire("game.worldCraft.room.KeyFilter").new(fData, size)
    self:addFilter(self.ui.m_filterBtn1, filter)
end

function RoomListView:onClickFilter2()
    self.ui.m_arrowSp2:setVisible(false)
    self.ui.m_phaseIcon1:setVisible(false)

    local size = cc.size(178, 270)
    local fData = 
    {
        {
            text = getLang("52034559"),
            postKey = "msg.craft.phase",
            phase1 = true,
            value = "-1",
        }
    }

    local xmlData = self.ctrl:getPhaseConfig()
    for phaseId, data in ipairs4ScatteredT(xmlData) do
        table.insert(fData,
            {
                icon = self.ctrl:getPhaseSmallIcon(phaseId),
                text = self.ctrl:getPhaseName(phaseId),
                postKey = "msg.craft.phase",
                phase1 = true,
                value = phaseId,
            })
    end

    local filter = Drequire("game.worldCraft.room.PhaseFilter").new(fData, size)
    self:addFilter(self.ui.m_filterBtn2, filter)
end

function RoomListView:onClickFilter3()
    self.ui.m_arrowSp3:setVisible(false)
    self.ui.m_phaseIcon2:setVisible(false)

    local size = cc.size(178, 270)
    local fData = 
    {
        {
            text = getLang("52034559"),
            postKey = "msg.craft.phase",
            phase2 = true,
            value = "-1",
        }
    }

    local xmlData = self.ctrl:getPhaseConfig()
    for phaseId, data in ipairs4ScatteredT(xmlData) do
        table.insert(fData,
            {
                icon = self.ctrl:getPhaseSmallIcon(phaseId),
                text = self.ctrl:getPhaseName(phaseId),
                postKey = "msg.craft.phase",
                phase2 = true,
                value = phaseId,
            })
    end

    local filter = Drequire("game.worldCraft.room.PhaseFilter").new(fData, size)
    self:addFilter(self.ui.m_filterBtn3, filter)
end

function RoomListView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45314")
end

return RoomListView