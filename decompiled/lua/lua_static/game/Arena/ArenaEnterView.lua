local CC_ITOA = tostring
local ccud = cc.UserDefault:getInstance()

ArenaEnterView = class("ArenaEnterView", function() return PopupBaseView:call("create") end)
ArenaEnterView.__index = ArenaEnterView

function ArenaEnterView:create()
    local ret = ArenaEnterView.new()
    if ret:initView() == false then
      return nil
    end
    return ret
end

function ArenaEnterView:initView()
    if (self:init(true,0) == false) then
        return false;
    end

    self:setHDPanelFlag(true);
    -- CCLoadSprite:call("doResourceByCommonIndex",101, true);

    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ArenaEnterView.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self:setContentSize(CCDirector:sharedDirector():getIFWinSize())
    self:call("setModelLayerOpacity",100)
    CCCommonUtilsForLua:setButtonTitle(self.m_btnSetTroop, "去配兵")
    self.m_btnOk:setEnabled(false)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    return true;
end

function ArenaEnterView:onEnter()
    self:call("setTouchEnabled",true)
    self:onArenaEnterDataEnd()

    local t = tolua.cast(self, "cc.Node")
    local function onArenaEnterEnd( ref )
        self:onArenaEnterDataEnd()
    end
    local handler1 = t:registerHandler(onArenaEnterEnd)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "msg_arena_enter")

    local t = tolua.cast(self, "cc.Node")
    local function onArenaTroop( ref )
        self:onArenaTroopUpData()
    end
    local handler2 = t:registerHandler(onArenaTroop)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_arena_troop")

    ArenaController.getInstance():getArenaTroop()
end

function ArenaEnterView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_arena_enter")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_arena_troop")
    self:call("setTouchEnabled",false);
end

function ArenaEnterView:onClickEnterBtn()
    MyPrint("onClickEnterBtn")
    self.m_btnOk:setEnabled(false)

    local state = ArenaController.getInstance():getArenaState()
    if state==0 then
        ArenaController.getInstance():startArenaApply()
    elseif state==1 then
    elseif state==2 then
        ArenaController.getInstance():startArenaEnter()
    elseif state==3 then
    end
end

function ArenaEnterView:onTouchBegan(x, y)
    return true
end

function ArenaEnterView:onTouchEnded(x, y)
    if (isTouchInside(self.m_buildBG, x, y)) then
        
    else
        self:call("closeSelf")
    end
end

function ArenaEnterView:onArenaEnterDataEnd()
    MyPrint("ArenaEnterView push update")
    local state = ArenaController.getInstance():getArenaState()

    if state==0 then
        self.m_msgLabel:setString("可以申请匹配")
        self.m_btnOk:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnOk, "申请匹配")
    elseif state==1 then
        self.m_msgLabel:setString("申请，匹配中...")
        self.m_btnOk:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnOk, "匹配中")
    elseif state==2 then
        self.m_msgLabel:setString("可以进入了")
        self.m_btnOk:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnOk, "进入")
    elseif state==3 then
        self.m_msgLabel:setString("正在战场中，可离开")
        self.m_btnOk:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_btnOk, "离开")
    end

    local armyData = ArenaController.getInstance():getArenaTroopData()
    if #armyData <= 0 then
        self.m_btnOk:setEnabled(false)
    end
    
end

function ArenaEnterView:onArenaTroopUpData()
    MyPrint("ArenaEnterView:onArenaTroopUpData")
    local armyData = ArenaController.getInstance():getArenaTroopData()
    local troopMsg = ""
    if armyData then
        for i=1,#armyData do
            troopMsg = troopMsg..tostring(armyData[i]["armyId"])..","..tostring(armyData[i]["count"]).."|"
        end
    end
    self.m_msgLabelTitle:setString(troopMsg)
    if troopMsg=="" then
        self.m_msgLabelTitle:setString("还未配置兵力")
    end

    if #armyData <= 0 then
        self.m_btnOk:setEnabled(false)
    else
        self.m_btnOk:setEnabled(true)
    end
end

function ArenaEnterView:onClickSetTroopBtn()
    MyPrint("onClickSetTroopBtn")

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("MarchFormationView"), "name")
    dict:setObject(CCString:create("11"), "index")
    LuaController:call("openPopViewInLua", dict)

    self:call("closeSelf")
end