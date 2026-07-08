local MainInfoView = class("MainInfoView", PopupBaseView)

local BossState = 
{
    Sleep = 0, --休眠中
    Attack = 1, --战斗中
}

local WeakC3B = cc.c3b(255, 35, 35)
local SleepC3B = cc.c3b(255, 255, 255)

function MainInfoView:create(cityIndex)
    local view = MainInfoView.new(cityIndex)
    Drequire("game.NationalWar.WorldBoss.MainInfoView_ui.lua"):create(view, 1)
    if view:initView() then return view end
end

function MainInfoView:ctor(cityIndex)
    self.cityIndex = cityIndex
    self.ctrl = require("game.NationalWar.NationalWarController").getInstance()
end

function MainInfoView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 208, true)

    local cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if cityInfo == nil then return false end

    self.luaMap = cityInfo:call("getLuaMap")
    self.bossId = self.luaMap.id

    -- self.state = self.luaMap.state
    -- self.stateEndtime = self.luaMap.stateEndtime
    -- self.weakDuration = self.luaMap.weakDuration
    -- self.weakEndTime = self.luaMap.weakEndTime
    -- self.attackTimes = self.luaMap.attackTimes
    -- self.attackWeakTimes = self.luaMap.attackWeakTimes

    self.ui.m_attackBottomNode:setVisible(false)
    self.ui.m_attackMiddleNode:setVisible(false)
    self.ui.m_sleepBottomNode:setVisible(false)
    self.ui.m_sleepMiddleNode:setVisible(false)

    self.usePower = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.bossId, "usePower")
    self.ui.m_staminaTxt:setString(getLang("623024", self.usePower))

    self.ui.m_rankTxt:setString(getLang("623018"))
    self.ui.m_titleTxt:setString(getLang("623026"))
    self.ui.m_attackTxt:setString(getLang("623023"))
    

    self.ui.m_rankTxt1:setString(getLang("623009"))
    self.ui.m_rankTxt2:setString(getLang("623020"))
    self.ui.m_rankTxt3:setString(getLang("623021"))
    self.ui.m_rankTxt4:setString(getLang("623022"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rewardBtn, getLang("623006"))

    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo:call("isInAlliance") then 
        self:initRankNode() 
        self:initShareTxt()
    end

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_sleepBottomNode:setPosition(0, Cocos_iPhoneXBottomSpace / 2)
        self.ui.m_attackBottomNode:setPosition(0, Cocos_iPhoneXBottomSpace / 2)
        self.ui.m_angerNode:setPosition(0, Cocos_iPhoneXBottomSpace / 2)
	end

    self:initSleepNode()
    self.ctrl:reqBossData(self.cityIndex)

    -- 怒气功能
    if CCCommonUtilsForLua:isFunOpenByKey("ekboss_angry") then
        self.ui.m_angerNode:setVisible(true)
    else
        self.ui.m_angerNode:setVisible(false)
    end

    return true
end

function MainInfoView:initSleepNode()
    self.ui.m_sleepMiddleNode:removeAllChildren()

	self.scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_sleepMiddleNode:getContentSize()
    self.scrollView:setViewSize(viewSize)
    self.scrollView:setPosition(cc.p(0,0))
    self.scrollView:setScale(1.0)
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(1)
    self.scrollView:setClippingToBounds(true)
    self.scrollView:setBounceable(true)

    self.ui.m_sleepMiddleNode:addChild(self.scrollView)

    --睡眠展示节点
    self.sleepNode = Drequire("game.NationalWar.WorldBoss.SleepNode"):create()
    self.scrollView:addChild(self.sleepNode)

    local height = self.sleepNode:getContentSize().height
    if height <= viewSize.height then
        self.scrollView:setTouchEnabled(false)
    else
        self.scrollView:setTouchEnabled(true)
    end
    self.scrollView:setContentSize(CCSize(viewSize.width, height))
    self.scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function MainInfoView:updateView(param)
    local data = dictToLuaTable(param)
    if data then
        self:refreshRank(data.ranks or {})
        self.ui.m_myPointTxt:setString(getLang("623013", CC_CMDITOA(data.point)))

        self.state = data.state
        self.stateEndtime = data.stateEndtime
        self.weakDuration = data.weakDuration
        self.weakEndTime = data.weakEndTime
        self.attackTimes = data.attackTimes
        self.attackWeakTimes = data.attackWeakTimes
        self.pReward = data.pReward or {}

        self.attackCur = atoi(data.pCurAck)
        self.attackMax = atoi(data.pMaxAck)

        for index, reward in ipairs(self.pReward) do
            if atoi(reward.point) < atoi(data.point) then
                self.pReward[index].canGet = true
            else
                self.pReward[index].canGet = false
            end
        end

        self:parseAReward(data)

        if data.pCurAck then
            local angerNum = tonumber(data.pCurAck) % 4
            self.ui.m_sprProgressAnger:setScaleX(math.min(angerNum/3, 1))
            self.ui.m_lblAngerNum:setString( angerNum .. "/3")
            self.ui.m_lblAngerDes:setVisible(angerNum >= 3)
        end
    end
end

function MainInfoView:refreshRank(ranks)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")

    local exist = false
    for _, info in ipairs(ranks) do
        if info.aliUid == selfAllianceId then
            exist = true
            self.ui.m_mRankTxt1:setString(tostring(info.rank))
            self.ui.m_mRankTxt2:setString(tostring(info.sid))
            self.ui.m_mRankTxt3:setString(CC_CMDITOA(info.score))
            self.ui.m_mRankTxt4:setString(info.aliName)
            break
        end
    end

    if exist == false then
        self.ui.m_mrNode:setVisible(false)
        self.ui.m_rankListView:setPosition(0, 0)

        local originSize = self.ui.m_rankListView:getViewSize()
        local newSize = cc.size(originSize.width, originSize.height + 40)
        self.ui.m_rankListView:setViewSize(newSize)
        self.ui.m_rankListView:updateInset()
    end

    self.ui:setTableViewDataSource("m_rankListView", ranks)
    --623029=尚无信息，排行榜每10分钟刷新一次
    if #ranks == 0 then self.ui.m_noRankTxt:setString(getLang("623029")) end
end

function MainInfoView:parseAReward(data)
    if data.aReward and data.aLimit then
        local rSolts = splitString(data.aReward, "|")
        local lSolts = splitString(data.aLimit, "|")

        if #rSolts ~= #lSolts then return end

        self.aReward = {}
        local reqReward = {}

        local count = #rSolts
        for index = 1, count do
            local rs = rSolts[index]
            local ls = lSolts[index]

            local rt = splitString(rs, ";")
            local lt = splitString(ls, ";")
            
            if #rt == 2 and #lt == 2 then
                local rank1 = rt[1]
                local reward = rt[2]
                local rank2 = lt[1]
                local limitPoint = lt[2]
                if rank1 == rank2 then
                    table.insert(reqReward, reward)
                    table.insert(self.aReward, {["rank"] = rank1, 
                                                ["limit"] = limitPoint, 
                                                ["rewardId"] = reward, 
                                                ["point"] = data.point})
                end
            end
        end

        if #reqReward > 0 then
            self.sleepNode:setReward(reqReward[1])
            GlobalData:call("requestMultiRewardData", reqReward)
        end
    end
end

function MainInfoView:onEnterFrame(dt)
    if not self.state then return end

    if atoi(self.state) == BossState.Sleep then
        --休眠节点
        self.ui.m_sleepBottomNode:setVisible(true)
        self.ui.m_sleepMiddleNode:setVisible(true)
        self.ui.m_attackBottomNode:setVisible(false)
        self.ui.m_angerNode:setVisible(false)
        self.ui.m_attackMiddleNode:setVisible(false)
        self.ui.m_bossNode:setVisible(false)
    elseif atoi(self.state) == BossState.Attack then
        --战斗节点
        self.ui.m_sleepBottomNode:setVisible(false)
        self.ui.m_sleepMiddleNode:setVisible(false)
        self.ui.m_attackBottomNode:setVisible(true)
        if CCCommonUtilsForLua:isFunOpenByKey("ekboss_angry") then
            self.ui.m_angerNode:setVisible(true)
        else
            self.ui.m_angerNode:setVisible(false)
        end
        self.ui.m_attackMiddleNode:setVisible(true)
        self.ui.m_bossNode:setVisible(true)
    end
    self:updateProgress()

    --其他节点
    self.ui.m_otherNode:setVisible(true)
    self.ui.m_bossStateNode:setVisible(true)
end

function MainInfoView:updateProgress()
    --进度条相关
    local now = GlobalData:call("getTimeStamp")
    if atoi(self.state) == BossState.Sleep then
        local remain = atoi(self.stateEndtime) - now
        remain = remain < 0 and 0 or remain
        
        self.ui.m_bossDesc1:setString(format_time(remain))
        self.ui.m_bossDesc1:setColor(SleepC3B)
        self.ui.m_progressNode:setVisible(true)
        self.ui.m_stateTxt:setString(getLang("623002"))
        self.ui.m_stateTimeTxt:setString(format_time(remain))
        self.ui.m_weakBar:setVisible(false)
        self.ui.m_attackBar:setVisible(false)

    elseif atoi(self.state) == BossState.Attack then
        if atoi(self.weakEndTime) > now then
            self.ui.m_weakBar:setVisible(true)
            self.ui.m_attackBar:setVisible(false)
            self.ui.m_bossDesc1:setColor(WeakC3B)

            local remain = atoi(self.weakEndTime) - now
            local percent = remain / atoi(self.weakDuration)
            percent = percent > 1 and 1 or percent
            self.ui.m_weakBar:setScaleX(percent)
            self.ui.m_bossDesc1:setString(format_time(remain))

            self.ui.m_stateTxt:setString(getLang("623016"))
            self.ui.m_stateTimeTxt:setString(format_time(remain))

            self.ui.m_bossDesc1:setString(getLang("623016"))
            self.ui.m_bossDesc2:setString(getLang("623017"))
        else
            self.ui.m_weakBar:setVisible(false)
            self.ui.m_attackBar:setVisible(true)
            self.ui.m_bossDesc1:setColor(SleepC3B)
            self.ui.m_bossDesc1:setString(self.attackTimes .. "/" .. self.attackWeakTimes)

            local percent = atoi(self.attackTimes) / atoi(self.attackWeakTimes)
            percent = percent > 1 and 1 or percent
            self.ui.m_attackBar:setScaleX(percent)
        end

        local remain = atoi(self.stateEndtime) - now
        remain = remain < 0 and 0 or remain
        self.ui.m_stateTxt:setString(getLang("623015"))
        self.ui.m_stateTimeTxt:setString(format_time(remain))
        self.ui.m_progressNode:setVisible(true)
    else
        self.ui.m_progressNode:setVisible(false)
    end
end

function MainInfoView:updateState(param)
    local data = dictToLuaTable(param)

    if atoi(data.index) == self.cityIndex then 
        if data.state then self.state = data.state end
        if data.stateEndtime then self.stateEndtime = data.stateEndtime end
        if data.weakEndTime then self.weakEndTime = data.weakEndTime end
        if data.attackTimes then self.attackTimes = data.attackTimes end
        if data.attackWeakTimes then self.attackWeakTimes = data.attackWeakTimes end
        self:onEnterFrame()
    end
end

function MainInfoView:onEnter()
    self:onEnterFrame()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)

    registerScriptObserver(self, self.updateView, "MainInfoView:updateView")
    registerScriptObserver(self, self.updateState, "WorldBossStateChange")
end

function MainInfoView:onExit()
    unregisterScriptObserver(self, "MainInfoView:updateView")
    unregisterScriptObserver(self, "WorldBossStateChange")
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function MainInfoView:initRankNode()
    local x, y = self.ui.m_allysTxt:getPosition()
    local anchor = self.ui.m_allysTxt:getAnchorPoint()
    local parent = self.ui.m_allysTxt:getParent()

	local hyperText = "<s 18><c 84e9aaff><h " .. getLang("623019") .. "@1>"
	local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(300,0), false)
    pLabel:setAnchorPoint(anchor)
    pLabel:setPosition(x, y)
    -- parent:removeAllChildren()
    parent:addChild(pLabel)
	
	local function onRegisterHyper() self:onClickRank() end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
end

function MainInfoView:initShareTxt()
    local x, y = self.ui.m_shareTxt:getPosition()
    local anchor = self.ui.m_shareTxt:getAnchorPoint()
    local parent = self.ui.m_shareTxt:getParent()

	local hyperText = "<s 18><c 84e9aaff><h " .. getLang("623039") .. "@1>"
	local pLabel = IFHyperlinkText:call("create", hyperText, cc.size(300,0), false)
    pLabel:setAnchorPoint(anchor)
    pLabel:setPosition(x, y)
    -- parent:removeAllChildren()
    parent:addChild(pLabel)
	
    local function onRegisterHyper() 
        self:onClickShare()
        pLabel:setVisible(false)
     end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    pLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)

    local lastShareTime = cc.UserDefault:getInstance():getIntegerForKey("worldBossShareTime", 0)
    
    if lastShareTime > 0 and getWorldTime() - lastShareTime < 86400 then
        pLabel:setVisible(false)
    else
        pLabel:setVisible(true)
    end
end

function MainInfoView:onClickRank()
    local view = Drequire("game.NationalWar.WorldBoss.RankView"):create()
    PopupViewController:addPopupInView(view)
end

function MainInfoView:onClickShare()
    cc.UserDefault:getInstance():setIntegerForKey("worldBossShareTime",getWorldTime())
    local dialogId = "623038"
	local chat = require("game.controller.ChatSharedController")
	chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, dialogId, {}, "")
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("111137"))
end

function MainInfoView:onClickAttack()
    if self.attackCur and self.attackMax and self.attackCur < self.attackMax then
        local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
        if stamina >= atoi(self.usePower) then
            WorldController:call("openMarchDeploy", self.cityIndex, 1, 0, MarchMethodType.NationalWarBoss)
            self:call("closeSelf")
        else
            local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_STAMINA, nil, "137565")
            PopupViewController:addPopupInView(view)
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("623025"))
    end
end

function MainInfoView:onClickReward()
    if self.pReward and self.aReward then
        local view = Drequire("game.NationalWar.WorldBoss.RankRewardView"):create(self.pReward, self.aReward)
        PopupViewController:addPopupView(view)
    end
end

function MainInfoView:onClickReward1()
    if self.pReward and self.aReward then
        local view = Drequire("game.NationalWar.WorldBoss.RankRewardView"):create(self.pReward, self.aReward)
        PopupViewController:addPopupView(view)
    end
end

function MainInfoView:onBtnInfo()
	local params = {}
    params.title = getLang("623041")
    params.info = getLang("623042") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return MainInfoView