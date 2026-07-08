local DragonExploreView = class("DragonExploreView", 
    function() 
        return PopupBaseView:create()
    end
)
DragonExploreView.__index = DragonExploreView

function DragonExploreView:create(index)
    -- body
    local view = DragonExploreView.new()
    view.m_infoIndex = index
    if not DragonController:call("getInstance"):call("getDragonInfoByIndex", index) then
        return nil
    end
    Drequire("game.NewDragon.DragonExploreView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function DragonExploreView:initView()
    self.ui.m_infoTxt:setString(getLang("164329"))  
    self.ui.m_tipsTxt:setString(getLang("164333"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_callbackBtn, getLang("164337"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("164339"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_restartBtn, getLang("164341"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rightBackBtn, getLang("139101"))   -- 立即游历

    self.ui.m_checkBox:setVisible(false)
    self.m_isShare = false

    local dragonCtr = DragonController:call("getInstance")
    for i = 1, 4 do
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btn"..i], getLang("164335", dragonCtr:call("getExploreCDByType", i)))
        self["onClickBtn"..i] = function()
            self:clickExplore(i)
        end
    end

    self.ui.m_shareLab:setString(getLang("164364"))

    self:registerTouchFuncs()

    return true
end

function DragonExploreView:onEnter()
    -- dump("DragonExploreView:onEnter ~~~~~~~~~~~~~~~~~~~~~~")
    self:refreshView()
    -- self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    registerScriptObserver(self, self.refreshView, MSG_DRAGON_REFRESH_VIEW)
end

function DragonExploreView:onExit()
    -- dump("DragonExploreView:onExit ~~~~~~~~~~~~~~~~~~~~~~")
    unregisterScriptObserver(self, MSG_DRAGON_REFRESH_VIEW)
    self:setSchedulerUpdate(false)
end

function DragonExploreView:onTouchBegan(x, y)
    dump("DragonExploreView:onTouchBegan ~~~~~~~~~~")
    self.touchType = nil
    if not touchInside(self.ui.m_viewBg, x, y) then
        self.touchType = 1
        return true
    elseif self.viewState == DragonExploreState.Rewarding 
        and touchInside(self.ui.m_checkBox, x, y)
        then
        self.touchType = 2
        return true
    end
end

function DragonExploreView:onTouchMoved(x, y)
    -- dump("DragonExploreView:onTouchMoved ~~~~~~~~~~")
end

function DragonExploreView:onTouchEnded(x, y)
    dump("DragonExploreView:onTouchEnded ~~~~~~~~~~")
    if self.touchType == 1 and not touchInside(self.ui.m_viewBg, x, y) then
        self:call("closeSelf")
    elseif self.touchType == 2
        and touchInside(self.ui.m_checkBox, x, y)
        then
        if self.m_isShare then
            self.m_isShare = false
            self.ui.m_checkBox:setVisible(false)
        else
            self.m_isShare = true
            self.ui.m_checkBox:setVisible(true)
        end
    end
end

function DragonExploreView:updateTime()
    local now = getTimeStamp()
    local endTime = self.m_dragon:call("getExploreEndTime")
    if endTime < now then
        self:setSchedulerUpdate(false)
        DragonController:call("getInstance"):call("updateDragonInfoByUuid", "");
    end
    local left = math.floor(endTime - now)
    if left < 0 then
        left = 0
    end
    self.ui.m_descTxt:setString(getLang("164336", CC_SECTOA(left)))

    local addNeedFriend = tonumber(DragonManager.dragonDataConfig.k2) or 1
    local needPoints = math.ceil(addNeedFriend * left)
    self.ui.m_rightBackLbl:setString("")--getLang("139102", needPoints)
    local curIntimacy = tonumber(self.m_dragon:call("getIntimacy")) or 0

    if needPoints <= curIntimacy then
        self.ui.m_rightBackBtn:setEnabled(true)
    else
        self.ui.m_rightBackBtn:setEnabled(false)
    end
end

function DragonExploreView:setSchedulerUpdate(state)
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end

    if state then
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
    end
end

function DragonExploreView:refreshView()
    local dragonCtr = DragonController:call("getInstance")
    local m_dragon = dragonCtr:call("getDragonInfoByIndex", self.m_infoIndex)
    if not m_dragon then
        return
    end

    if self.m_waitInterface ~= nil then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end

    self.m_dragon = m_dragon
    local state = m_dragon:call("getExploreState")
    -- dump(" state is: "..state)
    if state == DragonExploreState.Resting then
        -- 龙尚未游历
        self.ui.m_selectNode:setVisible(true)
        self.ui.m_btn1:setEnabled(dragonCtr:call("overExploreIntimacyLimit", self.m_infoIndex,1))
        self.ui.m_btn2:setEnabled(dragonCtr:call("overExploreIntimacyLimit", self.m_infoIndex,2))
        self.ui.m_btn3:setEnabled(dragonCtr:call("overExploreIntimacyLimit", self.m_infoIndex,3))
        self.ui.m_btn4:setEnabled(dragonCtr:call("overExploreIntimacyLimit", self.m_infoIndex,4))
        self.ui.m_exploringNode:setVisible(false)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_restartNode:setVisible(false)
        self.ui.m_descTxt:setString(getLang("164334"))
        self.ui.m_descTxt:setPositionY(40)

        self:setSchedulerUpdate(false)
    elseif state == DragonExploreState.Exploring then
        self.ui.m_selectNode:setVisible(false)
        self.ui.m_exploringNode:setVisible(true)
        self.ui.m_callbackBtn:setEnabled(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_restartNode:setVisible(false)
        self.ui.m_descTxt:setPositionY(20)

        self:setSchedulerUpdate(true)
        self:updateTime(0)
    elseif state == DragonExploreState.Rewarding then
        local reward = m_dragon:call("getExploreReward")
        local tbl = arrayToLuaTable(reward)
        if #tbl > 0 then
            self.ui.m_selectNode:setVisible(false)
            self.ui.m_exploringNode:setVisible(false)
            self.ui.m_rewardNode:setVisible(true)
            self.ui.m_rewardBtn:setEnabled(true)
            self.ui.m_restartNode:setVisible(false)
            self.ui.m_descTxt:setString(_lang("164338"))
            self.ui.m_descTxt:setPositionY(60)
            self:showReward(tbl)
        else
            self.ui.m_selectNode:setVisible(false)
            self.ui.m_exploringNode:setVisible(false)
            self.ui.m_rewardNode:setVisible(false)
            self.ui.m_restartNode:setVisible(true)
            self.ui.m_restartBtn:setEnabled(true)
            self.ui.m_descTxt:setString(getLang("164340"))
            self.ui.m_descTxt:setPositionY(20)
        end
        self:setSchedulerUpdate(false)
    end
    self.viewState = state
end

function DragonExploreView:createRewardItemCell(itemData)
    local baseNode = cc.Node:create()
    -- local startX = 50
    -- local halfItemSizeWidth = 30
    local width = 110
    -- 物品框
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, width, true)
    -- 物品node
    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    -- iconNode:setPosition(cc.p(startX + halfItemSizeWidth, halfHeight))

    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(220,195,161))
    -- numLabel:setPosition(cc.p(startX + halfItemSizeWidth * 2 + 10, halfHeight))
    numLabel:setPosition(cc.p(width*0.5 - 10, 20 - width*0.5))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)

    local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, width-15, nil, numLabel)

    return baseNode
end

function DragonExploreView:showReward(RewardTbl)
    local count = #RewardTbl
    if count > 4 then
        count = 4
    end

    local itemList = {}
    for _, reward in pairs(RewardTbl) do
        local newTbl = {}
        newTbl.type = 0
        local rewardType = tonumber(reward.type)
        if rewardType == RewardTypeConfig.R_GOODS then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
        elseif rewardType == RewardTypeConfig.R_EQUIP then
            newTbl.itemId = reward.value.id
            newTbl.num = reward.value.num
            newTbl.type = 1
        else
            newTbl.num = reward.value
            newTbl.itemId = reward.type
        end
        itemList[#itemList + 1] = newTbl
    end
    self.ui.m_reward:removeAllChildren()
    for i = 1, count do
        local baseNode = self:createRewardItemCell(itemList[i])
        self.ui.m_reward:addChild(baseNode)
        baseNode:setPosition(cc.p((i-count*0.5 - 0.5) * 140, 0))
    end
end

-- 领奖
function DragonExploreView:onClickReward()
    self.ui.m_rewardBtn:setEnabled(false)
    self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_rewardBtn)
    local uuid = self.m_dragon:call("getUuid")
    DragonController:call("getInstance"):call("getExploreReward", uuid, self.m_isShare)
end

-- 选择时间游历
function DragonExploreView:clickExplore(index)
    self.ui["m_btn"..index]:setEnabled(false)
    self.m_waitInterface = GameController:call("showWaitInterface1", self.ui["m_btn"..index])
    local uuid = self.m_dragon:call("getUuid")
    DragonController:call("getInstance"):call("sendDragonToExplore", uuid,index)
end

function DragonExploreView:secondConfirmCallback()
    --  need to do
    self.ui.m_callbackBtn:setEnabled(false)
    self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_callbackBtn)
    local uuid = self.m_dragon:call("getUuid")
    DragonController:call("getInstance"):call("callBackDragonFromExplore", uuid)
end

function DragonExploreView:onClickCallback()
    local text = getLang("164354")
    local function confirmFunc()
        self:secondConfirmCallback()
    end
    local view = YesNoDialog:show(text, confirmFunc)
    YesNoDialog:showCancelButton(view)
end

function DragonExploreView:onClickRestart()
    self.ui.m_restartBtn:setEnabled(false)
    self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_restartBtn)
    local uuid = self.m_dragon:call("getUuid")
    DragonController:call("getInstance"):call("getExploreReward", uuid, false)
end


-- 秒游历的协议
local cmdImmediatelyTravel = class("cmdImmediatelyTravel", LuaCommandBase)
function cmdImmediatelyTravel.create(uuid)
    local ret = cmdImmediatelyTravel.new()
    ret:initWithName("petdragon.immediately.travel")
    ret:putParam("uuid", CCString:create(tostring(uuid)))
    -- dump(" cmdImmediatelyTravel.create() ~~~~~~~~~~")
    return ret
end

function cmdImmediatelyTravel:handleReceive(dict)
    -- dump(" cmdImmediatelyTravel.handleReceive() ~~~~~~~~~~")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= self.name then
        return false
    end
    
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        -- MyPrint("AllianceRenderHelpCmd:handleReceive ... errorCode .. " .. errorCode)
        LuaController:flyHint("", "", getLang(errorCode))
        return true
    end

    DragonController:call("getInstance"):call("synchronizeDragonData", params)
    return true
end

function DragonExploreView:onClickRightBack()
    local uuid = self.m_dragon:call("getUuid")
    dump(" uuid is: "..tostring(uuid))
    local cmd = cmdImmediatelyTravel.create(uuid)
    cmd:send()
    self.ui.m_rightBackBtn:setEnabled(false)
    self.m_waitInterface = GameController:call("showWaitInterface1", self.ui.m_rightBackBtn)
end

return DragonExploreView




 