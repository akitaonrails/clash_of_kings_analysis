NeutralSelectPopUpView = class("NeutralSelectPopUpView", function()
        return PopupBaseView:create()
    end
)
NeutralSelectPopUpView.__index = NeutralSelectPopUpView
-- 状态
NeutralState = 
{
    WAITING = 0,
    FLUSH_POINT_TYPE = 1,
    BATTLE = 2,
    FLUSH_POINT = 3,
    COLLECT = 4
}

-------------------------------------------- NeutralSelectPopUpView Start --------------------------------------------
local NEUTRAL_SELECT_COMMAND = "neutral.info"
local NEUTRAL_SELECT_CALLBACK = "nuetralselect_info_callback"
local NeutralSelectCommand = class("NeutralSelectCommand", LuaCommandBase)

function NeutralSelectCommand.create(serverId)
    local ret = NeutralSelectCommand.new()
    ret:putParam("neutralServerId", CCInteger:create(serverId))
    ret:initWithName(NEUTRAL_SELECT_COMMAND)
    return ret
end

function NeutralSelectCommand:handleReceive(dict)
    MyPrint("NeutralSelectCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NEUTRAL_SELECT_COMMAND then
        MyPrint("NeutralSelectCommand cmdname is nil")
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        MyPrint("NeutralSelectCommand params is nil")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    MyPrint("params", params)
    local tbl = dictToLuaTable(params)   
    dump(tbl,"NeutralSelectCommand tbl")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    CCSafeNotificationCenter:call("postNotification", NEUTRAL_SELECT_CALLBACK, params)
    return true
end
-------------------------------------------- NeutralSelectPopUpView End --------------------------------------------
------------------------------------------ NeutralSelectPopUpView Start --------------------------------------------

function NeutralSelectPopUpView:create(serverId)
    local view = NeutralSelectPopUpView.new()
    if view:initView(serverId) == false then
        return nil
    end
    return view
end

function NeutralSelectPopUpView:initView(serverId)
    if self:init(true, 0) == false then
        MyPrint("NeutralSelectPopUpView init error")
        return false
    end
    MyPrint("NeutralSelectPopUpView init")
    self:setHDPanelFlag(true)
    
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/NeutraLandSelectPopUpView.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("NeutralSelectPopUpView loadccb error")
        return false
    end

    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_bIsPad then
        nodeccb:setScale(2.0)
    else
        nodeccb:setScale(1.0)
    end
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
    self:addChild(nodeccb)
    -- nodeccb:setPositionY(nodeccb:getPositionY() + 100)

    self.ccbNode = nodeccb
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        MyPrint("NeutralSelectPopUpView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    self.m_labelTitle:setString(getLang("165186"))   
    self.txt_neutralReward:setString(getLang("165182"))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnUse, getLang("165184"))
    self.m_serveId = serverId
    self.m_countTime = -1
    self.m_nowState = -1
    self.m_myGroupId = -1
    self.targetGroupId = -1
    self.m_owner = ""
    self.m_desNode:setVisible(false)
    self.m_isTouching = false
    local neutralselectcmd = NeutralSelectCommand.create(tonumber(self.m_serveId))
    neutralselectcmd:send()
    return true
end
function NeutralSelectPopUpView:onBtnUseClick( )       
    NeutralLandManager.enterNeutralLand(tonumber(self.m_serveId))
end
function NeutralSelectPopUpView:refreshView( ref )
    if not ref then
        MyPrint("ref is nil")
        return
    end
    local tbl = dictToLuaTable(ref)   
    dump(tbl,"NeutralSelectPopUpView parseInfo tbl")

    if tbl.name then
        self.txt_neutralName:setString(getLang("165160",tostring(tbl.name)))
    else
        self.txt_neutralName:setString(getLang("165160",getLang("165160")))
    end
    if tbl.owner then
        self.txt_neutralBelong:setString(getLang("165155","#"..tbl.owner))
        self.m_owner = tbl.owner
    end
    if tbl.eneTime  then
        self.m_countTime = math.floor(tbl.eneTime / 1000)
    end
    if tbl.myGroupId then
        self.m_myGroupId = tbl.myGroupId
    end
    if tbl.targetGroupId then
        self.targetGroupId = tbl.targetGroupId
    end
    self.m_btnUse:setEnabled(false)--采集、争夺阶段可以进入
    if tbl.state then
        if tonumber(tbl.state) < 0 or tonumber(tbl.state) > 4 then
            return
        end
        self.m_nowState = tonumber(tbl.state)
        local nowstateDialog = ""
        local nowstateDialog2 = ""
        local nextstateDialog = ""
        if self.m_nowState == NeutralState.WAITING then--关闭
            nowstateDialog = "165187"
            nowstateDialog2 = "165164"--当前阶段是{}，距离{}还有
            nextstateDialog = "165150"
        elseif self.m_nowState == NeutralState.FLUSH_POINT_TYPE then--准备
            nowstateDialog2 = "165164"--当前阶段是{}，距离{}还有
            nextstateDialog = "165146"
            nowstateDialog = "165150"
        elseif self.m_nowState == NeutralState.BATTLE then--争夺
            self.m_btnUse:setEnabled(true)
            nowstateDialog2 = "165144"--当前阶段是{}
            nowstateDialog = "165146"
        elseif self.m_nowState == NeutralState.FLUSH_POINT then--保护
            nowstateDialog2 = "165164"--当前阶段是{}，距离{}还有
            nowstateDialog = "165151"
            nextstateDialog = "165145"
        elseif self.m_nowState == NeutralState.COLLECT then--采集
            self.m_btnUse:setEnabled(true)
            nowstateDialog2 = "165144"--当前阶段是{}
            nowstateDialog = "165145"
        else 
            return
        end
        if self.m_nowState == NeutralState.BATTLE or self.m_nowState == NeutralState.COLLECT then
            self.txt_nowState:setString(getLang(nowstateDialog2,getLang(nowstateDialog)))
        else
            self.txt_nowState:setString(getLang(nowstateDialog2,getLang(nowstateDialog),getLang(nextstateDialog)))
        end
        self.m_playerInfo = GlobalData:call("getPlayerInfo")
        if self.m_playerInfo == nil then
            MyPrint("NeutralSelectPopUpView playerInfo is nil")
            return
        end
        self.m_selfSrcServerId = self.m_playerInfo:getProperty("selfServerId")
        if self.m_playerInfo:getProperty("crossFightSrcServerId") and self.m_playerInfo:getProperty("crossFightSrcServerId") ~= -1 then --跨服状态，无法进入
            MyPrint("KingdomMiracleTile is in crossFightSrcServerId "..self.m_playerInfo:getProperty("crossFightSrcServerId"))
            self.m_btnUse:setEnabled(false)     
        end
        if self.m_myGroupId ~= self.targetGroupId then--该矿脉与您的王国不属于同一匹配分组，无法进入
            self.m_btnUse:setEnabled(false)  
        end
    end
    if tbl.resType and self.m_nowState ~= 0 then
        self.m_resType = tbl.resType
        local rewardTable = {}
        rewardTable = CCCommonUtilsForLua:getGroupByKey("sp_resources_type")
        dump(rewardTable,"NeutralSelectPopUpView rewardTable ")
        if rewardTable then
            for k,v in pairs(rewardTable) do
                if tonumber(v.type) == tonumber(self.m_resType) and v.goods then
                    self.m_rewardId = v.goods
                    local iconStr = CCCommonUtilsForLua:call("getIcon", self.m_rewardId)
                    if iconStr then              
                        local iconSpr = CCLoadSprite:call("createSprite", iconStr)                  
                        local color = CCCommonUtilsForLua:call("getPropById", self.m_rewardId, "color")
                        local colorStr = CCCommonUtilsForLua:call("getToolBgByColor", tonumber(color))
                        MyPrint("colorStr, iconSpr",iconSpr,colorStr)
                        local colorSpr = CCLoadSprite:call("createSprite", colorStr)
                        CCCommonUtilsForLua:call("setSpriteMaxSize", colorSpr, 92, true)
                        self.node_rewardPic:addChild(colorSpr);
                        CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 70, true)
                        self.node_rewardPic:addChild(iconSpr)
                        self.m_desName:setString(getLang(CCCommonUtilsForLua:call("getPropById", self.m_rewardId, "name")))
                        self.m_desLabel:setString(getLang(CCCommonUtilsForLua:call("getPropById", self.m_rewardId, "description")))
                    end
                end
            end
        end        
    end
    if tbl.resType and self.m_nowState == 0 then
        self.pic_notFind:setVisible(true)
    end

end

function NeutralSelectPopUpView:onEnterFrame(dt)
    if self.m_countTime < 0 then
        MyPrint("end time is invalid")
        return
    end
    local nowtime = LuaController:call("getWorldTime")
    if nowtime < self.m_countTime then
        if self.m_nowState == NeutralState.BATTLE or self.m_nowState == NeutralState.COLLECT then
            local startOrEnd = "165183" -- {0}后结束
            self.txt_countdown:setString(getLang(startOrEnd,format_time(self.m_countTime - nowtime)))
        else
            self.txt_countdown:setString(format_time(self.m_countTime - nowtime))
        end
    end
end

function NeutralSelectPopUpView:onEnter()
    local function onNeutralCB( ref )
        MyPrint("onNeutralCB")
        if ref == nil then
            MyPrint("LuaCityDefenseView getDataCB is nil")
            return
        end
        self:refreshView(ref)
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onNeutralCB)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, NEUTRAL_SELECT_CALLBACK)
    self.m_updateId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1.0, false)
end

function NeutralSelectPopUpView:onExit()    
    if self.m_updateId then
        self:getScheduler():unscheduleScriptEntry(self.m_updateId)
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, NEUTRAL_SELECT_CALLBACK)
end

function NeutralSelectPopUpView:onTouchBegan(x, y)
    if isTouchInside(self.m_picBG2, x, y) and self.m_nowState ~= NeutralState.WAITING then
        self.m_desNode:setVisible(true)
    end
    return true
end

function NeutralSelectPopUpView:onTouchMoved(x, y)
end

function NeutralSelectPopUpView:onTouchEnded(x, y)    
    self.m_desNode:setVisible(false)
    if touchInside(self.m_clickArea, x, y) == false then
        MyPrint("NeutralSelectPopUpView:onTouchEnded not touchInside m_touchNode")
        self:call("closeSelf")
    end
end

return NeutralSelectPopUpView







