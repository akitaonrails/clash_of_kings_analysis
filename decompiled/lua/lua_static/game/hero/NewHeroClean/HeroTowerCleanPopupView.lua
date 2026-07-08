local HeroTowerCleanPopupView = class("HeroTowerCleanPopupView",
    function()
        return PopupBaseView:create()
    end
)
HeroTowerCleanPopupView.__index = HeroTowerCleanPopupView

local HERO_TOWER_CLEAN ="hero_tower_clean"
local HTHV_OpenCallBack = "HTHV_OpenCallBack"
local MSG_CURRENT_STAMINE = "msg_currentStamine"
---------------------------信息 Start ---------------------------
HeroTowerCleanInfoCmd = class("HeroTowerCleanInfoCmd", LuaCommandBase)
function HeroTowerCleanInfoCmd.create()
    local ret = HeroTowerCleanInfoCmd.new()
    ret:initWithName("generalchallenge.quickBattle")
    return ret
end

function HeroTowerCleanInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification(HERO_TOWER_CLEAN,params)
    return true
end
--------------------------- 信息 End ---------------------------

---------------------------信息 Start ---------------------------
HeroTowerBuyTimesCmd = class("HeroTowerBuyTimesCmd", LuaCommandBase)
function HeroTowerBuyTimesCmd.create()
    local ret = HeroTowerBuyTimesCmd.new()
    ret:initWithName("generalchallenge.buycountall")
    return ret
end

function HeroTowerBuyTimesCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification(HERO_TOWER_CLEAN,params)
    return true
end
--------------------------- 信息 End ---------------------------


function HeroTowerCleanPopupView:create()
    local view = HeroTowerCleanPopupView.new()
    Drequire("game.hero.NewHeroClean.HeroTowerCleanPopupView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function HeroTowerCleanPopupView:initView()
    self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_titleTxt:setString(getLang("169821"))
    self.cleanNeedEnerge = 0
    self.cleanNeedEnerge = tonumber(HeroTowerController:call("getInstance"):getProperty("cleanNeedEnerge")) * tonumber(HeroTowerController:call("getInstance"):call("getCanCleanLayerNum")) 
    self.ui.m_challengeNum2:setString(getLang("169824" , self.cleanNeedEnerge))
    
    local canCleanLayerNum = tonumber(HeroTowerController:call("getInstance"):call("getCanCleanLayerNum"))
    self.ui.m_challengeNum:setString(getLang("169823" , canCleanLayerNum))
    self.ui.m_labelDesc:setString(getLang("169826"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_challengeBtn, getLang("169822"))

    local stamina = tonumber(WorldController:call("getInstance"):getProperty("currentStamine"))
    stamina = math.max(stamina , 0)
    self.ui.m_monsterLabel:setString(getLang("169825" , stamina))
    if (canCleanLayerNum > 0 and stamina < (tonumber(self.cleanNeedEnerge) / canCleanLayerNum )) or canCleanLayerNum <= 0 then
        self.ui.m_challengeBtn:setEnabled(false)
    else
        self.ui.m_challengeBtn:setEnabled(true)
    end
    if stamina < tonumber(self.cleanNeedEnerge)  then
        self.ui.m_monsterLabel:setColor(cc.c3b(185, 0, 0))
    else
        self.ui.m_monsterLabel:setColor(cc.c3b(84, 55, 0))
    end
    if canCleanLayerNum <= 0 then
        self.ui.m_challengeNum:setColor(cc.c3b(185, 0, 0))
    else
        self.ui.m_challengeNum:setColor(cc.c3b(84, 55, 0))
    end
    return true
end


function HeroTowerCleanPopupView:onTouchBegan(x, y)
    return true
end
function HeroTowerCleanPopupView:onTouchMoved(x, y)
    
end
function HeroTowerCleanPopupView:onTouchEnded(x, y)
    if touchInside(self.ui.m_touchNode, x, y) == false then
        self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")
    end
end

function HeroTowerCleanPopupView:onEnter()
    registerScriptObserver(self, self.onRefresh , HERO_TOWER_CLEAN)
    registerScriptObserver(self, self.onRefreshEnergy, "msg_refreash_tool_data")
end

function HeroTowerCleanPopupView:onExit()
    unregisterScriptObserver(self, HERO_TOWER_CLEAN)
    unregisterScriptObserver(self, "msg_refreash_tool_data")
end
function HeroTowerCleanPopupView:onRefreshEnergy(  )
    local stamina = tonumber(WorldController:call("getInstance"):getProperty("currentStamine"))
    stamina = math.max( stamina , 0)
    self.ui.m_monsterLabel:setString(getLang("169825" , stamina))
    if stamina < tonumber(self.cleanNeedEnerge)  then
        self.ui.m_monsterLabel:setColor(cc.c3b(255, 0, 0))
    else
        self.ui.m_monsterLabel:setColor(cc.c3b(84, 55, 0))
    end
end

function HeroTowerCleanPopupView:onRefresh( tbl )
    HeroTowerController:call("getInstance"):call("updateHeroTowerData" , tbl)
    local dataTbl = dictToLuaTable(tbl)
    -- dump(dataTbl , "cjy dataTbl")
    local canRefresh = false
    if dataTbl.quickBattleLayerList and #dataTbl.quickBattleLayerList > 0 then
        canRefresh = true
    end
    if dataTbl.layerlist and #dataTbl.layerlist > 0 then
        canRefresh = true
    end
    if canRefresh then
        local canCleanLayerNum = tonumber(HeroTowerController:call("getInstance"):call("getCanCleanLayerNum"))
        self.ui.m_challengeNum:setString(getLang("169823" , canCleanLayerNum))

        WorldController:call("getInstance"):setProperty("currentStamine", dataTbl.stamina)
        WorldController:call("getInstance"):setProperty("lastStamineTime", dataTbl.lastStaminaTime)
        local stamina = tonumber(WorldController:call("getInstance"):getProperty("currentStamine"))
        stamina = math.max( stamina , 0)
        self.ui.m_monsterLabel:setString(getLang("169825" , stamina))
        self.ui.m_challengeNum2:setString(getLang("169824" , tonumber(HeroTowerController:call("getInstance"):getProperty("cleanNeedEnerge")) * canCleanLayerNum))
        if (canCleanLayerNum > 0 and stamina < (tonumber(self.cleanNeedEnerge) / canCleanLayerNum)) or canCleanLayerNum <= 0 then
            self.ui.m_challengeBtn:setEnabled(false)
        else
            self.ui.m_challengeBtn:setEnabled(true)
        end
        if stamina < tonumber(self.cleanNeedEnerge)  then
            self.ui.m_monsterLabel:setColor(cc.c3b(255, 0, 0))
        else
            self.ui.m_monsterLabel:setColor(cc.c3b(84, 55, 0))
        end
        if canCleanLayerNum <= 0 then
            self.ui.m_challengeNum:setColor(cc.c3b(255, 0, 0))
        else
            self.ui.m_challengeNum:setColor(cc.c3b(84, 55, 0))
        end
        self.ui.m_monsterLabel:setString(getLang("169825" , stamina))
        WorldController:call("getInstance"):setProperty("currentStamine" , stamina)

        local rewardTbl = dataTbl.quickBattleLayerList
        if rewardTbl and #rewardTbl > 0 then
            self.ui:setTableViewDataSource("m_infoList", rewardTbl)
            local retRewardTbl = {}
            for k,v in pairs(rewardTbl) do
                for a,b in pairs(v.reward) do
                    table.insert(retRewardTbl , b)
                end
            end
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(retRewardTbl), false)
        end

    end

    CCSafeNotificationCenter:postNotification(HTHV_OpenCallBack)
    CCSafeNotificationCenter:postNotification(MSG_CURRENT_STAMINE)
end

function HeroTowerCleanPopupView:onAddTimesClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:addPopupView(ItemGetMethodView:create(200381))
end

function HeroTowerCleanPopupView:onChallengeClick(  )
    local cmd = HeroTowerCleanInfoCmd.create()
    cmd:send()
end

function HeroTowerCleanPopupView:onAddChallengeTimes(  )
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local worldTime = GlobalData:call("getWorldTime")
    local dTime = tonumber(playerInfo:getProperty("vipEndTime")) - worldTime
    if dTime < 0 then
        --  164856=您的VIP状态没有激活，不可购买英雄试炼挑战次数。        
        YesNoDialog:show(getLang("164856"))
    elseif tonumber(HeroTowerController:call("getInstance"):call("getCleanVipLeftTimes")) > 0 then
        --164844=购买次数已达上限，\n要购买更多的次数，需要更高的vip等级（在vip页面可以查看各级vip可以购买的试炼次数）
        YesNoDialog:show(getLang("164844"))
    elseif tonumber(HeroTowerController:call("getInstance"):call("getCleanCanBuyTimes")) <= 0 then
        -- 164843=當前購買次數已達上限
        YesNoDialog:show(getLang("164843"))
    else
        local text = getLang("169829", HeroTowerController:call("getInstance"):call("getCleanCanBuyTimes") , HeroTowerController:call("getInstance"):call("getCleanCanBuyMoney")) 
        local function confirmFunc()
            self:getEnergyAll()
        end
        YesNoDialog:show(text, confirmFunc)
    end
end

function HeroTowerCleanPopupView:getEnergyAll(  )
    local cmd = HeroTowerBuyTimesCmd.create()
    cmd:send()
end

return HeroTowerCleanPopupView

