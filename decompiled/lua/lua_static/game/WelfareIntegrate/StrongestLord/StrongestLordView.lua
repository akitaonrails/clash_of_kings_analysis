--[[
    StrongestLordView
    最强领主活动
]]

local StrongestLordController = require("game.WelfareIntegrate.StrongestLord.StrongestLordController")

local StrongestLordView = class("StrongestLordView", cc.Layer, utils.getAutoManageClass())

function StrongestLordView:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "godGift_face")
    local view = StrongestLordView.new()
    Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function StrongestLordView:initView(viewSize)
    -- local isOpen = StrongestLordController.getInstance():isOpen()
    local isOpen = self:checkOpenState()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTask, getLang("5603110")) -- 5603110=今日目标
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPhraseRank, getLang("105839")) -- 105839=阶段排名
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTotalRank, getLang("105840")) -- 105840=总排名
    self.ui.m_actBeginNode:setVisible(isOpen)
    self.ui.m_actTipNode:setVisible(not isOpen)
    if isOpen then
        self:openBeginView() -- 活动内容页面
    else
        self:openTipView() -- 活动准备页面
    end
    return true
end

function StrongestLordView:checkOpenState()
    if CCCommonUtilsForLua:isFunOpenByKey("the_strongest_lord") and not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57000")
        if obj then
            local nowtime = tonumber(GlobalData:call("getWorldTime"))
            local sT = tonumber(obj:getProperty("startTime")) or 0
            local eT = tonumber(obj:getProperty("endTime")) or 0
            if nowtime >= sT  and nowtime < eT then
                return true
            end
        end
    end
    return false
end

-- 活动页面
function StrongestLordView:openBeginView()
    self:onBtnTaskClick()
    self:resetScheduler()
end

-- 准备页面
function StrongestLordView:openTipView()
    self:initTipView()
    self:resetScheduler()
end

function StrongestLordView:resetScheduler()
    self:removeScheduler()
    -- self:updateTime(0)
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function StrongestLordView:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function StrongestLordView:initTipView()
    CCLoadSprite:doResourceByCommonIndex(8, true)
    CCLoadSprite:doResourceByCommonIndex(11, true)

    self.ui.m_txt4:setString(getLang("105847")) --105847=活动介绍
    self.ui.m_txt5:setString(getLang("105848")) --105848=活动奖励
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_historyRankBtn, getLang("105836")) -- 105836=查看历史最强领主
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardPreviewBtn, getLang("9441873")) -- 9441873=奖励预览

    local act_info = ActivityController:call("getActObj", "57000")
    if act_info == nil then
        return
    end
    
    self.ui.m_txt2:setString(act_info:getProperty("desc"))
    local lsize = self.ui.m_infoNode:getParent():getContentSize()
    local scview = cc.ScrollView:create()
    scview:setViewSize(lsize)
    scview:ignoreAnchorPointForPosition(true)
    scview:setDirection(kCCScrollViewDirectionVertical)
    scview:setClippingToBounds(true)
    scview:setBounceable(true)
    scview:setTouchEnabled(true)
    self.ui.m_infoNode:getParent():addChild(scview)
    scview:setTouchPriority(TouchPriority.Touch_Popup)
    self.ui.m_infoNode:removeFromParent()
    scview:addChild(self.ui.m_infoNode)
    self.ui.m_infoNode:setPosition(cc.p(0, 50))

    scview:setContentSize(CCSize(lsize.width, lsize.height+50))
    scview:setContentOffset(ccp(0, -50));
    if atoi(act_info:getProperty("id")) ~= 57000 then
        self.ui.m_historyRankBtn:setVisible(false)
        scview:setTouchEnabled(false)
    end
        
    self:initTipViewReward()
end

function StrongestLordView:initTipViewReward()
    local act_info = ActivityController:call("getActObj", "57000")
    if act_info == nil then
        return
    end

    local rewardArr = arrayToLuaTable(act_info:call("getReward"))
    if rewardArr == nil or #rewardArr == 0 then
        return
    end

    local function parseRewardInfo(reward)
        local type = atoi(reward["type"])
        local value = reward["value"]
        local name = ""
        local icon = ""
        if type == RewardTypeConfig.R_GOODS then
            local valueObj = reward["value"]
            local id = atoi(valueObj["id"])
            local name = RewardController:call("getNameByType", type, id)
            local icon = RewardController:call("getPicByType", type, id)
            value = atoi(valueObj["num"])
        else
            value = atoi(reward["value"])
            name = RewardController:call("getNameByType", type, value)
            icon = RewardController:call("getPicByType", type, value)
        end
        return name, value, icon
    end

    local name = ""
    local icon = ""
    local reward = {}
    local rewardCount = #rewardArr
    if rewardCount > 0 then
        reward = rewardArr[1]
        if reward then
            local name, value, icon = parseRewardInfo(reward)
            self.ui.m_numTxt1:setString(CC_ITOA(value))
            self.ui.m_rewardTxt1:setString(name)
            local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", Color.PURPLE))
            self.ui.m_rewardIcon1:addChild(spr)
            spr = CCLoadSprite:call("createSprite", icon)
            CCCommonUtilsForLua:setSpriteMaxSize(spr, 94,true);
            self.ui.m_rewardIcon1:addChild(spr)
        end
    end
    
    if rewardCount > 1 then
        reward = rewardArr[2]
        if reward then
            local name, value, icon = parseRewardInfo(reward)
            self.ui.m_numTxt2:setString(CC_ITOA(value))
            self.ui.m_rewardTxt2:setString(name)
            local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", Color.PURPLE))
            self.ui.m_rewardIcon2:addChild(spr)
            spr = CCLoadSprite:call("createSprite", icon)
            CCCommonUtilsForLua:setSpriteMaxSize(spr, 94,true);
            self.ui.m_rewardIcon2:addChild(spr)
        end
    end
    
    if rewardCount > 2 then
        reward = rewardArr[3]
        if reward then
            local name, value, icon = parseRewardInfo(reward)
            self.ui.m_numTxt3:setString(CC_ITOA(value))
            self.ui.m_rewardTxt3:setString(name)
            local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", Color.PURPLE))
            self.ui.m_rewardIcon3:addChild(spr)
            spr = CCLoadSprite:call("createSprite", icon)
            CCCommonUtilsForLua:setSpriteMaxSize(spr, 94,true);
            self.ui.m_rewardIcon3:addChild(spr)
        end
    end
    
    local spr = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", Color.PURPLE))
    self.ui.m_rewardIcon4:addChild(spr);
    spr = CCLoadSprite:call("createSprite", "MonsterAttack_3.png")
    CCCommonUtilsForLua:setSpriteMaxSize(spr, 94)
    self.ui.m_rewardIcon4:addChild(spr)
    self.ui.m_rewardTxt4:setString(getLang("105849"))
end

function StrongestLordView:updateTime(dt)
    local act_info = ActivityController:call("getActObj", "57000")
    if act_info == nil then
        return
    end

    if self.ui.m_actTipNode:isVisible() then
        if act_info:getProperty("startTime") == 0 and act_info:getProperty("endTime") == 0 then
            self.ui.m_txt3:setString(getLang("105800"))
        else
            local tempTime = act_info:getProperty("startTime") - getWorldTime()
            local endTime = act_info:getProperty("endTime") - getWorldTime()
            if tempTime > 0 then
                self.ui.m_txt3:setString(getLang("105804", CC_SECTOA(tempTime)))
            else
                if endTime > 0 then
                    self:openBeginView()
                    -- self.ui.m_txt3:setString(getLang("105805", CC_SECTOA(endTime)))
                else
                    self.ui.m_txt3:setString(getLang("105801")) -- 105801=活动已结束
                end
            end
        end
    elseif self.ui.m_actBeginNode:isVisible() then
        local eventInfo = ActivityController:call("getInstance"):getProperty("eventInfo")
        local tempTime = getWorldTime() - eventInfo:getProperty("readyTime")
        local readyTime = eventInfo:getProperty("beginTime") - getWorldTime()
        local endTime = eventInfo:getProperty("endTime") - getWorldTime() - 1
        if readyTime > 0 then
            self.ui.m_timeTxt:setString(getLang("105804", CC_SECTOA(readyTime)))
        elseif endTime > 0 then
            self.ui.m_timeTxt:setString(getLang("105805",CC_SECTOA(endTime)))
        else
            self:removeScheduler()
            -- PopupViewController:call("removePopupView", self)
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("105801")) -- 105801=活动已结束
        end
    end
end

function StrongestLordView:onEnter()
    registerScriptObserver(self, self.getServerData, "StrongestLordView:getServerData")
end

function StrongestLordView:onExit()
    unregisterScriptObserver(self, "StrongestLordView:getServerData")
    self:removeScheduler()
end


function StrongestLordView:getRankInfo()
    -- StrongestLordController.getInstance():sendGetRankCmd()
end

-- ActivityRewardView m_totalRankReward
function StrongestLordView:onBtnTaskClick()
    self.ui.m_btnTask:setEnabled(false)
    self.ui.m_btnTotalRank:setEnabled(true)
    self.ui.m_btnPhraseRank:setEnabled(true)
    self.ui.m_rankNode:setVisible(false)
    self.ui.m_taskNode:setVisible(true)

    StrongestLordController.getInstance():sendGetActivityDetailCommand()
    -- local eventInfo = ActivityController:call("getInstance"):getProperty("eventInfo")
    -- self.m_rankReward = arrayToLuaTable(eventInfo:call("getRankReward"))
    -- dump(self.m_rankReward, "-------------- self.m_rankReward", 10)
    -- self.ui:setTableViewDataSource("m_tableview", self.m_rankReward)
end

-- 活动页面-阶段排名
function StrongestLordView:onBtnPhraseRankClick()
    self:onClickRankImpl("round")
end

-- 活动页面-总排名
function StrongestLordView:onBtnTotalRankClick()
    self:onClickRankImpl("final")
end

function StrongestLordView:onClickRankImpl(rankType)
    -- final 总排行；  round 阶段排行
    local isFinal = rankType == "final"
    self.ui.m_btnTask:setEnabled(true)
    self.ui.m_btnPhraseRank:setEnabled(isFinal)
    self.ui.m_btnTotalRank:setEnabled(not isFinal)
    self.ui.m_rankNode:setVisible(true)
    self.ui.m_taskNode:setVisible(false)

    self.ui.m_rankNode:removeAllChildren()

    local winSize = self.ui.m_rankNode:getContentSize()
	local params = {
        protocol  = "score.rank.info",
		type = rankType,
		viewType = 1,
		viewSize = winSize,
		pageSize = 200,
        selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid"),
        phraseInfo = StrongestLordController.getInstance().m_phraseName,
	}
    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView")
    local node = rankView:create(params)

    local rewardArr = {}
    local eventInfo = ActivityController:call("getInstance"):getProperty("eventInfo")
    local rankReward = {}
    if isFinal then
        rankReward = arrayToLuaTable(eventInfo:call("getTotalRankReward")) or {}
    else
        rankReward = arrayToLuaTable(eventInfo:call("getRankReward")) or {}
    end
    for indexArr, rewards in ipairs(rankReward) do
        -- 221121=第{0}排名奖励
        table.insert(rewardArr, {
            ["label"] = getLang("221121", indexArr), -- 221121=第{0}排名奖励
            ["type"]  = 1000,
            ["rank"]  = indexArr,
        })
        for index, reward in ipairs(rewards.reward) do
            table.insert(rewardArr, reward)
        end
    end
    
    -- 重写一下获取排名奖励的逻辑
    node.getRewardDataAndOpenView = function (this)
        local rankIndex = node.m_idx or 1
        local cellIndex = 0
        for index, value in ipairs(rewardArr) do
            if value.rank and value.rank == rankIndex then
                cellIndex = index-1
                break
            end
        end
        local view = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordRankRewardView"):create(rewardArr, cellIndex, getLang("350405"), "")
        PopupViewController:call("addPopupView", view)
    end
    node.onPhaseButtonClick = function(this)
        local type = isFinal and 1 or 0
        local view = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordHistoryView"):create(type)
        if view then
            PopupViewController:addPopupView(view)
        end
    end
    node.ui.m_serchNode:setVisible(false)
    node:setPhaseButtonVisible(true, "icon_recruitHistoryRank.png", nil)
    node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
	self.ui.m_rankNode:addChild(node)
end

-- 活动页面-获取积分的途径
function StrongestLordView:onClickBtnDesc()
    local eventArr = StrongestLordController.getInstance().m_eventIds or {}
    local view = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordEventView"):create(eventArr)
    if view then
        PopupViewController:addPopupView(view)
    end
end

-- 准备页面-历史最强领主排名
function StrongestLordView:onHistoryRankClick()
    -- ActivityHistoryView
    local view = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordHistoryView"):create(1)
    if view then
        PopupViewController:addPopupView(view)
    end
end

-- 准备页面-奖励预览
function StrongestLordView:onRewardPreviewClick()
    -- ActivityRewardView m_totalRankReward

    local eventInfo = ActivityController:call("getInstance"):getProperty("eventInfo")
    self.m_totalRankReward = arrayToLuaTable(eventInfo:call("getTotalRankReward"))

    local rewardArr = {}
    for indexArr, rewards in ipairs(self.m_totalRankReward) do
        -- 221121=第{0}排名奖励
        table.insert(rewardArr, {
            ["label"] = getLang("221121", indexArr), -- 221121=第{0}排名奖励
            ["type"]  = 1000
        })
        for index, reward in ipairs(rewards.reward) do
            table.insert(rewardArr, reward)
        end
    end
    
    local view = Drequire("game.WelfareIntegrate.StrongestLord.StrongestLordRankRewardView"):create(rewardArr, 0, getLang("350405"), "") -- 350405=奖励预览
    if view then
        PopupViewController:addPopupView(view)
    end
end

function StrongestLordView:getServerData()
    local instance = StrongestLordController.getInstance()

    local eventInfo = ActivityController:call("getInstance"):getProperty("eventInfo")
    local curPhase = eventInfo:getProperty("curPhase")
    local maxPhase = eventInfo:getProperty("maxPhase")
    if curPhase > maxPhase then
        curPhase = maxPhase
    end

    self.ui.m_titleTxt:setString(instance.m_phraseName)

    local readyTime = eventInfo:getProperty("beginTime") - getWorldTime()
    local endTime = eventInfo:getProperty("endTime") - getWorldTime() - 1
    
    local rank = instance.m_rank
    local rankStr  = "";
    if rank > 5000 or (rank == 0 and readyTime <= 0 and endTime >= 0) then
        rankStr = "5000+"
    else
        if rank == 0 then
           rankStr = "~"
        else
            rankStr = CC_CMDITOA(rank)
        end
    end
    self.ui.m_sorceNum:setString(string.format("%s (%s)", CC_CMDITOA(instance.m_score), getLang("165225", rankStr))) -- 165225=第{0}名
    
    -- self.m_totalRank = atoi(params["totalRank"])

    -- 通过积分获得的奖励
    self.ui:setTableViewDataSource("m_tableview", instance.m_scoreReward)
end

function StrongestLordView:onClickBtnInfo()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57000", "desc"))
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end


return StrongestLordView