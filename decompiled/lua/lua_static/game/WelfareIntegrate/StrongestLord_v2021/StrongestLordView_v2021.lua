--[[
    StrongestLordView_v2021
    最强领主活动
]]

local StrongestLordController_v2021 = require("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordController_v2021")
local ActType = {
    PRIMARY  = 1,   -- 普通活动
    ADVANCED = 2,   -- 进阶活动
}

local ParticleTag = { 1001, 1002, 1003 }

local StrongestLordView_v2021 = class("StrongestLordView_v2021", cc.Layer, utils.getAutoManageClass())

function StrongestLordView_v2021:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "StrongestLordv2021_face")
    local view = StrongestLordView_v2021.new()
    Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordView_v2021_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function StrongestLordView_v2021:initView(viewSize)
    -- local isOpen = StrongestLordController_v2021.getInstance():isOpen()
    self.m_control = StrongestLordController_v2021.getInstance()
    local isOpen = self:checkOpenState()

    self.m_rewardScoreArr = {
        self.ui.m_rewardScore1,
        self.ui.m_rewardScore2,
        self.ui.m_rewardScore3,
    }

    self.m_rewardBoxArr = {
        self.ui.m_rewardBox1,
        self.ui.m_rewardBox2,
        self.ui.m_rewardBox3,
    }

    tolua.cast(self.ui.m_progressBar, "cc.ProgressTimer")
    self:onClickPrimary()
    return true
end

function StrongestLordView_v2021:checkOpenState()
    if CCCommonUtilsForLua:isFunOpenByKey("the_strongest_lord") and not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57623")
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

function StrongestLordView_v2021:addParticle(parentNode, tag)
    if not parentNode then
        return
    end

    parentNode:removeChildByTag(tag)

    -- 显示可领取特效
    local node = cc.Node:create()
    local prefix = "Feedback_"
    local count = 4
    for i = 2, count do
        local particle = ParticleController:call("createParticle", prefix .. i)
        particle:setPositionType(1)
        node:addChild(particle)
    end

    local particle2 = ParticleController:call("createParticle", "Feedback_1")
    particle2:setPositionType(1)
    node:addChild(particle2)
    node:setScale(1.2)

    node:setTag(tag)
    parentNode:addChild(node, -1)
end

function StrongestLordView_v2021:updatePrimaryView(params)
    self.ui.m_primaryBtn:setVisible(false)
    self.ui.m_advancedBtn:setVisible(true)
    self.ui.m_primaryDetail:setVisible(true)
    self.ui.m_advancedDetail:setVisible(false)
    self.ui.m_rewardRoot:setVisible(false)
    self.ui.m_perpareRoot:setVisible(false)

    --[[
        score       积分
        type        活动类型 1普通活动 2进阶活动
        stTime      表示开始时间
        preTime     表示准备时间
        endTime     结束时间，毫秒值
        actId       活动id
        rank        我的排行 -1表示没有上排行榜
        rws         积分进度状态SFSArray
            idx         索引的奖励，是策划配置的积分
            reward      奖励状态，true表示已经领取
        events      任务列表（只含类型）
    ]]
    self.ui.m_primaryRankBtn:stopAllActions()
    if params.rank == "-1" then
        self.ui.m_primaryRank:setString(getLang("150290"))  -- 150290=未上榜
    else
        self.ui.m_primaryRank:setString(getLang("132484", params.rank))  -- 132484=排名:{0}

        -- local shake = CCShake:call("create", 1.0, 5)
        local rot_to1 = cc.RotateTo:create(0.2,-10)
        local rot_back1 = cc.RotateTo:create(0.1,0)
        local rot_to2 = cc.RotateTo:create(0.2,10)
        local rot_back2 = cc.RotateTo:create(0.1,0)
        local delay = cc.DelayTime:create(1)
        local sequence = cc.Sequence:create(rot_to1, rot_back1, rot_to2, rot_back2, delay)
        self.ui.m_primaryRankBtn:runAction(cc.RepeatForever:create(sequence))
    end
    self.ui.m_primaryScore:setString(getLang("132486", CC_ITOA_K(atoi(params.score))))    -- 132486=积分:{0}

    -- 倒计时
    self.m_startTime = atoi(params.stTime)/1000
    self.m_preTime = atoi(params.preTime)/1000
    self.m_endTime = atoi(params.endTime)/1000
    self:updateTime()

    -- 奖励
    self.m_curScore = atoi(params.score)
    self.m_rewardData = params.rws or {}
    if params.rws then
        for index, value in ipairs(params.rws) do
            self.m_rewardScoreArr[index]:setString(value.idx)
            if value.reward == "1" then
                self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "ActivityBox_3.png"))
            else
                self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "ActivityBox_1.png"))
            end

            local parent = self.m_rewardBoxArr[index]:getParent()
            if value.reach and value.reward ~= "1" then -- 已达到未领取
                self:addParticle(parent, ParticleTag[index])
                local particle = parent:getChildByTag(ParticleTag[index])
                particle:setPosition(self.m_rewardBoxArr[index]:getPosition())
            else
                parent:removeChildByTag(ParticleTag[index])
            end
        end
    end

    self.ui.m_progressBar:setPercentage(params.percent)

    -- 任务
    local taskArr = {}
    for index, taskType in ipairs(params.events or {}) do
        local taskData = self.m_control:getTaskEvent(taskType)
        if taskData then
            table.insert(taskArr, {
                taskData = taskData,
                isPrimary = self.m_actType == ActType.PRIMARY,
            })
        end
    end
    self.ui:setTableViewDataSource("m_tableView", taskArr)

    local showTips = params.reachCount > 0
    self.ui.m_primaryTips:setVisible(showTips)
    if showTips then
        self.ui.m_primaryTipsLabel:setString(params.reachCount)
    end
end

function StrongestLordView_v2021:updateAdvancedView(params)
    self.ui.m_primaryBtn:setVisible(true)
    self.ui.m_advancedBtn:setVisible(false)
    self.ui.m_primaryDetail:setVisible(false)
    self.ui.m_advancedDetail:setVisible(true)
    self.ui.m_rewardRoot:setVisible(false)
    self.ui.m_perpareRoot:setVisible(false)

    --[[
        score       积分
        type        活动类型 1普通活动 2进阶活动
        stTime      表示开始时间
        preTime     表示准备时间
        endTime     结束时间，毫秒值
        actId       活动id
        rank        我的排行 -1表示没有上排行榜
        rws         积分进度状态SFSArray
            idx         索引的奖励，是策划配置的积分
            reward      奖励状态，true表示已经领取
        events      任务列表（只含类型）
    ]]
    self.ui.m_advancedRankBtn:stopAllActions()
    if params.rank == "-1" then
        self.ui.m_advancedRank:setString(getLang("150290"))  -- 150290=未上榜
    else
        self.ui.m_advancedRank:setString(getLang("132484", params.rank))  -- 132484=排名:{0}

        -- local shake = CCShake:call("create", 1.0, 5)
        local rot_to1 = cc.RotateTo:create(0.2,-10)
        local rot_back1 = cc.RotateTo:create(0.1,0)
        local rot_to2 = cc.RotateTo:create(0.2,10)
        local rot_back2 = cc.RotateTo:create(0.1,0)
        local delay = cc.DelayTime:create(1)
        local sequence = cc.Sequence:create(rot_to1, rot_back1, rot_to2, rot_back2, delay)
        self.ui.m_advancedRankBtn:runAction(cc.RepeatForever:create(sequence))
    end
    self.ui.m_advancedScore:setString(getLang("132486", CC_ITOA_K(atoi(params.score))))    -- 132486=积分:{0}

    -- 倒计时
    self.m_startTime = atoi(params.stTime)/1000
    self.m_preTime = atoi(params.preTime)/1000
    self.m_endTime = atoi(params.endTime)/1000
    self:updateTime()

    -- 奖励
    self.m_curScore = atoi(params.score)
    self.m_rewardData = params.rws or {}
    if params.rws then
        for index, value in ipairs(params.rws) do
            self.m_rewardScoreArr[index]:setString(value.idx)
            if value.reward == "1" then
                self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "ActivityBox_3.png"))
            else
                self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "ActivityBox_1.png"))
            end

            local parent = self.m_rewardBoxArr[index]:getParent()
            if value.reach and value.reward ~= "1" then -- 已达到未领取
                self:addParticle(parent, ParticleTag[index])
                local particle = parent:getChildByTag(ParticleTag[index])
                particle:setPosition(self.m_rewardBoxArr[index]:getPosition())
            else
                parent:removeChildByTag(ParticleTag[index])
            end
        end
    end

    self.ui.m_progressBar:setPercentage(params.percent)

    -- 任务
    local taskArr = {}
    for index, taskType in ipairs(params.events or {}) do
        local taskData = self.m_control:getTaskEvent(taskType)
        if taskData then
            table.insert(taskArr, {
                taskData = taskData,
                isPrimary = self.m_actType == ActType.PRIMARY,
            })
        end
    end
    self.ui:setTableViewDataSource("m_tableView", taskArr)
end

function StrongestLordView_v2021:updateTips()
    local params = self.m_control:getActData(ActType.PRIMARY)
    local showTips = params.reachCount > 0
    self.ui.m_primaryTips:setVisible(showTips)
    if showTips then
        self.ui.m_primaryTipsLabel:setString(params.reachCount)

        if self.m_actType == ActType.PRIMARY then
            self.ui.m_primaryTips:setPositionX(380)
        else
            self.ui.m_primaryTips:setPositionX(210)
        end
    end

    params = self.m_control:getActData(ActType.ADVANCED)
    showTips = params and params.reachCount > 0
    self.ui.m_advancedTips:setVisible(showTips)
    if showTips then
        self.ui.m_advancedTipsLabel:setString(params.reachCount)
    end
end

function StrongestLordView_v2021:updateView()
    local params = self.m_control:getActData(self.m_actType)
    if params then
        if atoi(params.type) == ActType.PRIMARY then
            self:updatePrimaryView(params)
        else
            self:updateAdvancedView(params)
        end
        self:updateTips()
    end
    self:resetScheduler()
end

function StrongestLordView_v2021:updateTask()
    local params = self.m_control:getActData(self.m_actType)
    if params then
        self.m_rewardData = params.rws or {}
        if params.rws then
            for index, value in ipairs(params.rws) do
                self.m_rewardScoreArr[index]:setString(value.idx)

                if value.reward == "1" then
                    self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "ActivityBox_3.png"))
                else
                    self.m_rewardBoxArr[index]:setSpriteFrame(CCLoadSprite:call("loadResource", "ActivityBox_1.png"))
                end

                local parent = self.m_rewardBoxArr[index]:getParent()
                if value.reach and value.reward ~= "1" then -- 已达到未领取
                    self:addParticle(parent, ParticleTag[index])
                    local particle = parent:getChildByTag(ParticleTag[index])
                    particle:setPosition(self.m_rewardBoxArr[index]:getPosition())
                else
                    parent:removeChildByTag(ParticleTag[index])
                end
            end
        end
        self:updateTips()
    end
end

-- 切换界面
function StrongestLordView_v2021:onClickPrimary()
    -- 活动类型 1普通活动 2进阶活动
    self.m_actType = ActType.PRIMARY
    self.m_control:sendGetActivityDetailCommand(self.m_actType)
end

function StrongestLordView_v2021:onClickAdvanced()
    -- 活动类型 1普通活动 2进阶活动
    self.m_actType = ActType.ADVANCED
    self.m_control:sendGetActivityDetailCommand(self.m_actType)
end

-- 查看排行
function StrongestLordView_v2021:onClickPrimaryRank()
    -- 活动类型 1普通活动 2进阶活动
    local view = Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRankView_v2021"):create(ActType.PRIMARY)
    PopupViewController:addPopupInView(view)
end

function StrongestLordView_v2021:onClickAdvancedRank()
    -- 活动类型 1普通活动 2进阶活动
    local view = Drequire("game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRankView_v2021"):create(ActType.ADVANCED)
    PopupViewController:addPopupInView(view)
end

function StrongestLordView_v2021:onGetReward1()
    self:onGetReward(1)
end

function StrongestLordView_v2021:onGetReward2()
    self:onGetReward(2)
end

function StrongestLordView_v2021:onGetReward3()
    self:onGetReward(3)
end

function StrongestLordView_v2021:onGetReward(index)
    local data = self.m_rewardData[index]
    if data then
        if self.m_curScore >= atoi(data.idx) and data.reward == "0" then
            -- 可以领取且未领取
            self.m_control:sendGetRewardCommand(self.m_actType, data.idx)
        else
            local rwd = GlobalData:call("getCachedRewardData", data.rewardStr)
            local rwdData = arrayToLuaTable(rwd)
        
            if #rwdData == 0 then
                GlobalData:call("checkAndRequestRewardData", data.rewardStr)
            end
    
            local view = Drequire("commonView.RewardListShowView"):create({rewardId = data.rewardStr, reward = rwdData, btnName = getLang("101274"), titleName = getLang("350405")})
            PopupViewController:addPopupView(view) 
        end
    end
end

function StrongestLordView_v2021:resetScheduler()
    self:removeScheduler()
    self:updateTime()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function StrongestLordView_v2021:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function StrongestLordView_v2021:updateTime(dt)
    if self.m_endTime then
        local now = getTimeStamp()
        if now <= self.m_preTime then
            local leftTime = self.m_preTime - getTimeStamp()
            if leftTime > 0 then
                self.ui.m_timeTxt:setString(getLang("45000771", format_time(leftTime))) -- 45000771=准备倒计时:{0}
                self.ui.m_rewardRoot:setVisible(false)
                self.ui.m_perpareRoot:setVisible(true)
            end
        else
            self.ui.m_rewardRoot:setVisible(true)
            self.ui.m_perpareRoot:setVisible(false)
            local leftTime = self.m_endTime - getTimeStamp()
            if leftTime > 0 then
                self.ui.m_timeTxt:setString(getLang("9900332", format_time(leftTime))) -- 9900332=剩余时间:{0}
            else
                self.ui.m_timeTxt:setString(getLang("660802"))  -- 已结束
                self:removeScheduler()

                -- 结束后刷新
                -- if self.m_actType then
                --     self.m_control:sendGetActivityDetailCommand(self.m_actType)
                -- end
            end
        end
    end
end

function StrongestLordView_v2021:onEnter()
    registerScriptObserver(self, self.updateView, "StrongestLordView_v2021:updateView")
    registerScriptObserver(self, self.updateTask, "StrongestLordView_v2021:updateTask")
    if self.m_endTime then
        self:resetScheduler()
    end
end

function StrongestLordView_v2021:onExit()
    unregisterScriptObserver(self, "StrongestLordView_v2021:updateView")
    unregisterScriptObserver(self, "StrongestLordView_v2021:updateTask")
    self:removeScheduler()
end

function StrongestLordView_v2021:onClickBtnInfo()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57623", "desc"))
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end


return StrongestLordView_v2021