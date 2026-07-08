--[[ 
    创建房间或队伍
 ]]
local RoomSetView = class("RoomSetView", PopupBaseView)

local EnumRoomSet =
{
    Create = 1, --创建房间
    Join = 2, --加入房间
    Set = 3, --设置房间
}

local EnumRoomMode = 
{
    Manual = 0, --手动
    Auto = 1, --自动
}

function RoomSetView:ctor(viewType, roomId)
    Drequire("game.Battlefield.room.RoomSetView_ui"):create(self, 1)
    self.ctl = require("game.Battlefield.room.RoomManager").getInstance()
    self.viewType = viewType
    self.roomId = roomId
    self.key = ""
    self.total = 0
    self:initView()
end

function RoomSetView:initView()
    if self.viewType == EnumRoomSet.Create then
        self:initCreate()
    elseif self.viewType == EnumRoomSet.Join then
        self:initJoin()
    else
        self:initSet()
    end

    registerTouchHandler(self)
end

function RoomSetView:initCreate()
    self.tMaxMap = {}

    local k1 = CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "war_number_setting","k1") 
    local solts = splitString(k1, "|")
    for i, solt in ipairs(solts) do
        local ss = splitString(solt, ";")
        local temp = {}
        for j, s in ipairs(ss) do
            if j == 1 then
                self.tMaxMap[s] = temp
                if i == 1 then self.total = atoi(s) end
            else
                table.insert(temp, s)
            end
        end
    end

    -- dump(self.tMaxMap, "self.tMaxMap")

    self.tMaxSet = self.tMaxMap[tostring(self.total)]
    self.tMax = self.tMaxSet[1]
    self.mode = EnumRoomMode.Manual

    self.ui.m_title:setString(getLang("52145805"))  --52145805=创建队伍
    
    self.ui.m_text2:setString(getLang("52145808"))  --52145808=队伍密码
    local function callback2(text) self:editBoxSercet(text) end
    self.editBox2 = self:createEditBox(self.ui.m_editNode2, callback2, "52034534")  --52034534=请在此输入密码
    
    self.ui.m_text3:setString(getLang("52145747"))  --52145747=开启模式
    local function callback3(text)  end
    self.editBox3 = self:createEditBox(self.ui.m_editNode3, callback3, "52145748")  --52145748=自动开启
    self.editBox3:setEnabled(false)
    
    if self.ctl:getMode() == 1 then --房间模式
        self.ui.m_text1:setString(getLang("52145770"))  --52145770=队伍人数
        local function callback1(text) end
        self.editBox1 = self:createEditBox(self.ui.m_editNode1, callback1, "")
        self.editBox1:setEnabled(false)
        self.editBox1:setText(tostring(self.tMax))
        
        self.ui.m_text4:setString(getLang("52145769"))  --52145769=房间人数
        local function callback4(text)  end
        self.editBox4 = self:createEditBox(self.ui.m_editNode4, callback4, "")
        self.editBox4:setEnabled(false)
        self.editBox4:setText(tostring(self.total))
    
        self.ui.m_filterBtn1:setVisible(true)
        self.ui.m_filterBtn3:setVisible(true)
    
        self.ui.m_node1:setPositionY(45)
        self.ui.m_node2:setPositionY(-10)
        self.ui.m_node3:setPositionY(-65)
        self.ui.m_node4:setVisible(true)
    else    --队伍模式
        self.ui.m_node1:setVisible(false)
        self.ui.m_node3:setVisible(false)
        self.ui.m_node4:setVisible(false)
        self.ui.m_node2:setPositionY(45)
    end
end

function RoomSetView:initJoin()
    self.ui.m_title:setString(getLang("52145807"))  --52145807=加入队伍
    local function callback1(text) self:editBoxRoomId(text) end
    self.editBox1 = self:createEditBox(self.ui.m_editNode1, callback1, "")
    if self.roomId then
        self.editBox1:setPlaceHolder(self.roomId)
        self.editBox1:setEnabled(false)
    end
    self.ui.m_filterBtn1:setVisible(false)

    local function callback2(text) self:editBoxSercet(text) end
    self.editBox2 = self:createEditBox(self.ui.m_editNode2, callback2, "52034534")  --52034534=请在此输入密码

    self.ui.m_text1:setString(getLang("52098312"))  --52098312=房间号
    self.ui.m_text2:setString(getLang("52145808"))  --52145808=队伍密码

    self.ui.m_node3:setVisible(false)
    self.ui.m_node4:setVisible(false)
end

function RoomSetView:initSet()
    self.ui.m_title:setString(getLang("52145809"))  --52145809=队伍设置
    local function callback(text) self:editBoxSercet(text) end
    self.editBox1 = self:createEditBox(self.ui.m_editNode1, callback, "52034534")  --52034534=请在此输入密码
    self.ui.m_filterBtn1:setVisible(false)

    self.ui.m_text1:setString(getLang("52145808"))  --52145808=队伍密码
    self.ui.m_node2:setVisible(false)
    self.ui.m_node3:setVisible(false)
    self.ui.m_node4:setVisible(false)
    self.ui.m_node1:setPositionY(45)
end

function RoomSetView:createEditBox(node, callback, placeHolder)
    local size = node:getContentSize()
    local sprite9 = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
    local editBox = CCEditBox:create(size, sprite9)
    editBox:setAnchorPoint(ccp(0, 0))
    editBox:setFontSize(14)
    editBox:setPlaceHolder(getLang(placeHolder))
    editBox:setMaxLength(6)
    editBox:setFontColor(cc.c3b(255, 255, 255))
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    editBox:setPosition(ccp(0, 0))
    node:addChild(editBox)

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            callback(editBox:getText())    
        end
    end

    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    
    return editBox
end

function RoomSetView:editBoxRoomId(text)
    self.roomId = text
end

function RoomSetView:editBoxSercet(text)
    self.key = text
end

function RoomSetView:filterHandler1(param)
    local data = dictToLuaTable(param)
    self.tMax = atoi(data.text)
    self.editBox1:setText(data.text)

    self:playArrowAni(self.ui.m_filterNode1, self.ui.m_arrowSp1)
end

function RoomSetView:filterHandler3(param)
    local data = dictToLuaTable(param)
    self.mode = atoi(data.mode)
    self.editBox3:setText(data.text)

    self.ui.m_filterBtn3:setEnabled(true)
    self:playArrowAni(self.ui.m_filterNode3, self.ui.m_arrowSp3)
end

function RoomSetView:filterHandler4(param)
    local data = dictToLuaTable(param)
    self.total = atoi(data.text)
    self.tMaxSet = self.tMaxMap[data.text]
    self.tMax = self.tMaxSet[1]
    self.editBox1:setText(tostring(self.tMax))
    self.editBox4:setText(data.text)

    self.ui.m_filterNode1:removeAllChildren()
    self.ui.m_filterBtn3:setEnabled(true)

    self:playArrowAni(self.ui.m_filterNode1, self.ui.m_arrowSp1)
    self:playArrowAni(self.ui.m_filterNode4, self.ui.m_arrowSp4)
end

function RoomSetView:filterClose()
    self:playArrowAni(self.ui.m_filterNode1, self.ui.m_arrowSp1)
    self:playArrowAni(self.ui.m_filterNode3, self.ui.m_arrowSp3)
    self:playArrowAni(self.ui.m_filterNode4, self.ui.m_arrowSp4)
    self.ui.m_filterBtn4:setEnabled(true)
end

function RoomSetView:onEnter()
    registerScriptObserver(self, self.filterHandler1, "msg.pubg.tMax")
    registerScriptObserver(self, self.filterHandler3, "msg.pubg.mode")
    registerScriptObserver(self, self.filterHandler4, "msg.pubg.total")
    registerScriptObserver(self, self.filterClose, "msg.filter.close")
end

function RoomSetView:onExit()
    unregisterScriptObserver(self, "msg.pubg.tMax")
    unregisterScriptObserver(self, "msg.pubg.mode")
    unregisterScriptObserver(self, "msg.pubg.total")
    unregisterScriptObserver(self, "msg.filter.close")
end

function RoomSetView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function RoomSetView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function RoomSetView:onClickOk()
    if self.viewType == EnumRoomSet.Create then
        if self.tMax and self.total > 0 then
            self.ctl:createRoom(self.total, self.tMax, self.key, self.mode)
        end
    elseif self.viewType == EnumRoomSet.Join then
        if self.roomId then
            self.ctl:joinRoom(self.roomId, self.key)
        end
    else
        self.ctl:setRoom(self.key)
    end

    self:call("closeSelf")
end

function RoomSetView:onClickFilter1()
    local rotation = 0

    local count = self.ui.m_filterNode1:getChildrenCount()
    if count > 0 then
        self.ui.m_filterNode1:removeAllChildren()
    else
        local size = cc.size(68, 108)
        local fData = {}

        for _, num in ipairs( self.tMaxSet) do
            table.insert(fData, {
                text = tostring(num),
                postKey = "msg.pubg.tMax",
            })

        end

        local filter = Drequire("game.Battlefield.room.TMaxFilter").new(fData, size, 42)
        filter:setAnchorPoint(ccp(0, 1))
        filter:ignoreAnchorPointForPosition(false)
        self.ui.m_filterNode1:addChild(filter)
    end

    self:playArrowAni(self.ui.m_filterNode1, self.ui.m_arrowSp1)
end

function RoomSetView:onClickFilter3()
    local rotation = 0

    local count = self.ui.m_filterNode3:getChildrenCount()
    if count > 0 then
        self.ui.m_filterNode3:removeAllChildren()
    else
        local size = cc.size(300, 81)
        local fData = {}

        table.insert(fData, {
            text = getLang("52145748"),
            postKey = "msg.pubg.mode",
            mode = EnumRoomMode.Auto,
        })

        table.insert(fData, {
            text = getLang("52145749"),
            postKey = "msg.pubg.mode",
            mode = EnumRoomMode.Manual,
        })

        local filter = Drequire("game.Battlefield.room.ModeFilter").new(fData, size, 42)
        filter:setAnchorPoint(ccp(0, 1))
        filter:ignoreAnchorPointForPosition(false)
        self.ui.m_filterNode3:addChild(filter)
    end

    self.ui.m_filterBtn3:setEnabled(false)
    self:playArrowAni(self.ui.m_filterNode3, self.ui.m_arrowSp3)
end 

function RoomSetView:onClickFilter4()
    local rotation = 0

    local count = self.ui.m_filterNode4:getChildrenCount()
    if count > 0 then
        self.ui.m_filterNode4:removeAllChildren()
    else
        local size = cc.size(68, 168)
        local fData = {}

        for total, _ in ipairs4ScatteredT(self.tMaxMap) do
            table.insert(fData, {
                text = tostring(total),
                postKey = "msg.pubg.total",
            })

        end

        local filter = Drequire("game.components.BaseFilter").new(fData, size, 42)
        filter:setAnchorPoint(ccp(0, 1))
        filter:ignoreAnchorPointForPosition(false)
        self.ui.m_filterNode4:addChild(filter)
    end

    self:playArrowAni(self.ui.m_filterNode4, self.ui.m_arrowSp4)
end

function RoomSetView:playArrowAni(node, arrow)
    local dstRoation = 90
    local count = node:getChildrenCount()
    if count > 0 then
        dstRoation = 0
    end 

    local rotation = cc.RotateTo:create(0.1, dstRoation)
    arrow:stopAllActions()
    arrow:runAction(rotation)
end

function RoomSetView:onQMarkBtnClick()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52145746"))
	PopupViewController:addPopupView(view)
end

return RoomSetView