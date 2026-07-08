local RoomSetView = class("RoomSetView", PopupBaseView)

function RoomSetView:ctor(params)
    self.params = params
    self.phase1 = params and params.phase1 or "-1"
    self.phase2 = params and params.phase2 or "-1"
    self.access = params and params.access or "-1"
    self.password = params and params.key or ""

    Drequire("game.worldCraft.room.RoomSetView_ui"):create(self, 1)

    self.ctrl = require("game.worldCraft.room.RoomController").getInstance()
    self:initView()
end

function RoomSetView:initView()
    registerTouchHandler(self)

    self.m_editBox = self:createEditBox()

    if self.password ~= "" then
        self.ui.m_passwordNode:setVisible(true)
    else
        self.ui.m_passwordNode:setVisible(false)
    end

    -- self:refreshPhaseFilter(self.ui.m_phaseIcon1, self.ui.m_filterText1, self.phase1, "52034552")
    -- self:refreshPhaseFilter(self.ui.m_phaseIcon2, self.ui.m_filterText2, self.phase2, "52034553")
    self:refreshAccessFilter()
end

function RoomSetView:editBoxReturn()
    self.password = self.m_editBox:getText()
end

function RoomSetView:createEditBox()
    local placeHolder
    if self.password == "" then
        placeHolder = getLang("52034534")
    else
        placeHolder = self.password
    end

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn(editBox)     
        end
    end

    local size = self.ui.m_editNode:getContentSize()
    local sprite9 = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
    local editBox = CCEditBox:create(size, sprite9)
    editBox:setAnchorPoint(ccp(0, 0))
    editBox:setFontSize(14)
    editBox:setPlaceHolder(placeHolder)
    editBox:setMaxLength(6)
    editBox:setFontColor(cc.c3b(255, 255, 255))
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    editBox:setPosition(ccp(0, 0))
    self.ui.m_editNode:addChild(editBox)
    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    
    return editBox
end


function RoomSetView:accessHandler(param)
    local data = dictToLuaTable(param)
    self.access = data.access

    self:refreshAccessFilter()

    self.ui.m_arrowSp3:setVisible(true)
    self.ui.m_filterBtn3:setEnabled(true)
end

function RoomSetView:isSetOK(phase1, phase2)
    if self.phase1 ~= "-1" and self.phase2 ~= "-1" then
        if atoi(self.phase1) > atoi(self.phase2) then
            LuaController:flyHint("", "", getLang("52034562"))
            return false
        end
    end

    local phaseId = string.join(";", self.phase1, self.phase2)
    if not self.ctrl:isPhaseSatisfy(phaseId) then
        LuaController:flyHint("", "", getLang("52034563"))
        return false
    end

    return true
end

function RoomSetView:phaseHandler(param)
    local data = dictToLuaTable(param)

    if data.phase1 then
        if self:isSetOK(data.phase1, self.phase2) then
            self.phase1 = data.phase1
        end

        self.ui.m_arrowSp1:setVisible(true)
        self.ui.m_filterBtn1:setEnabled(true)

        self:refreshPhaseFilter(self.ui.m_phaseIcon1, self.ui.m_filterText1, data.phase1, "52034552")
    else
        if self:isSetOK(self.phase1, data.phase2) then
            self.phase2 = data.phase2
        end

        self.ui.m_arrowSp2:setVisible(true)
        self.ui.m_filterBtn2:setEnabled(true)

        self:refreshPhaseFilter(self.ui.m_phaseIcon2, self.ui.m_filterText2, data.phase2, "52034553")
    end
end

function RoomSetView:refreshPhaseFilter(icon, text, phaseId, suffix)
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

function RoomSetView:refreshAccessFilter()
    self.ui.m_passwordNode:setVisible(false)

    if self.access == "0" then
        self.ui.m_filterText3:setString(getLang("52034561"))
    elseif self.access == "1" then
        self.ui.m_passwordNode:setVisible(true)
        self.ui.m_filterText3:setString(getLang("52034560"))
    else
        self.ui.m_filterText3:setString(getLang("52034559"))
    end
end

function RoomSetView:filterClose()
    self.ui.m_arrowSp1:setVisible(true)
    self.ui.m_filterBtn1:setEnabled(true)

    self.ui.m_arrowSp2:setVisible(true)
    self.ui.m_filterBtn2:setEnabled(true)

    self.ui.m_arrowSp3:setVisible(true)
    self.ui.m_filterBtn3:setEnabled(true)
end

function RoomSetView:onEnter()
    -- registerScriptObserver(self, self.phaseHandler, "msg.craft.phaseSet")
    registerScriptObserver(self, self.accessHandler, "msg.craft.accessSet")
    registerScriptObserver(self, self.filterClose, "msg.filter.close")
end 

function RoomSetView:onExit()
    -- unregisterScriptObserver(self, "msg.craft.phaseSet")
    unregisterScriptObserver(self, "msg.craft.accessSet")
    unregisterScriptObserver(self, "msg.filter.close")
end

function RoomSetView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchStartPoint = ccp(x, y)
        return true
    end
end

function RoomSetView:onTouchEnded(x, y)
    if ccpDistance(self.touchStartPoint, ccp(x, y)) > 14 then return end

    self:call("closeSelf")
end

function RoomSetView:addFilter(btn, filter)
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

function RoomSetView:onClickFilter1()
    self.ui.m_arrowSp1:setVisible(false)
    self.ui.m_phaseIcon1:setVisible(false)

    local size = cc.size(520, 270)
    local data = 
    {
        {
            text = getLang("52034559"),
            postKey = "msg.craft.phaseSet",
            phase1 = true,
            value = "-1",
        }
    }

    local xmlData = self.ctrl:getPhaseConfig()
    for phaseId, data in ipairs4ScatteredT(xmlData) do
        table.insert(data,
            {
                icon = self.ctrl:getPhaseSmallIcon(phaseId),
                text = self.ctrl:getPhaseName(phaseId),
                postKey = "msg.craft.phaseSet",
                phase1 = true,
                value = phaseId,
            })
    end

    local filter = Drequire("game.worldCraft.room.PhaseFilter").new(data, size)
    self:addFilter(self.ui.m_filterBtn1, filter)
end

function RoomSetView:onClickFilter2()
    self.ui.m_arrowSp2:setVisible(false)
    self.ui.m_phaseIcon2:setVisible(false)

    local size = cc.size(520, 270)
    local data = 
    {
        {
            text = getLang("52034559"),
            postKey = "msg.craft.phaseSet",
            phase2 = true,
            value = "-1",
        }
    }

    local xmlData = self.ctrl:getPhaseConfig()
    for phaseId, data in ipairs4ScatteredT(xmlData) do
        table.insert(data,
            {
                icon = self.ctrl:getPhaseSmallIcon(phaseId),
                text = self.ctrl:getPhaseName(phaseId),
                postKey = "msg.craft.phaseSet",
                phase2 = true,
                value = phaseId,
            })
    end

    local filter = Drequire("game.worldCraft.room.PhaseFilter").new(data, size)
    self:addFilter(self.ui.m_filterBtn2, filter)
end

function RoomSetView:onClickFilter3()
    self.ui.m_arrowSp3:setVisible(false)

    local size = cc.size(520, 144)
    local data = 
    {
        {
            text = getLang("52034559"),
            postKey = "msg.craft.accessSet",
            value = "-1",
        },
        {
            text = getLang("52034560"),
            postKey = "msg.craft.accessSet",
            value = "1",
        },
        {
            text = getLang("52034561"),
            postKey = "msg.craft.accessSet",
            value = "0",
        }
    }
    
    local filter = Drequire("game.worldCraft.room.KeyFilter").new(data, size)
    self:addFilter(self.ui.m_filterBtn3, filter)
end

function RoomSetView:onClickOk()
    if self.params then
        -- local phaseId = string.join(";", self.phase1, self.phase2)
        self.ctrl:reqRoomSet(self.password)
    else
        -- local phaseId = string.join(";", self.phase1, self.phase2)
        self.ctrl:reqRoomCreate(self.password)
    end

    self:call("closeSelf")
end

return RoomSetView