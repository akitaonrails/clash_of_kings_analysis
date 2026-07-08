--[[
    KingRoadView_v2021
    王者之路2021 - 活动主界面
]]

local KingRoadController_v2021 = require("game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021")
local FINAL_MILESTONE = 11

local KingRoadView_v2021 = class("KingRoadView_v2021", cc.Layer, utils.getAutoManageClass())

function KingRoadView_v2021:create(viewSize)
    local view = KingRoadView_v2021.new()
    Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadView_v2021_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingRoadView_v2021:initView(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "KingRoad2021_face")
    self.m_controller = require("game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021").getInstance()
    local isOpen = self.m_controller:isOpen()
    if not isOpen then
        return false
    end

    self.m_taskDescArr = {self.ui.m_taskDesc1,  self.ui.m_taskDesc2}
    self.m_taskNumArr = {self.ui.m_taskNum1,  self.ui.m_taskNum2}
    self.m_reachBgArr = {self.ui.m_reachBg1,  self.ui.m_reachBg2}
    self.m_notReachBgArr = {self.ui.m_notReachBg1,  self.ui.m_notReachBg2}

    self.m_labelArr = {}
    self.m_btnArr = {}
    self.m_canGetBgArr = {}
    for index = 1, 11 do
        if index < 11 then
            table.insert(self.m_labelArr, self.ui["m_label"..index])
        end
        table.insert(self.m_btnArr, self.ui["m_btn"..index])
        table.insert(self.m_canGetBgArr, self.ui["m_canGetBg"..index])
    end

    self:initTips()
    self:updateBg()
    self:addUserIcon()
    self:addScrollView()
    self.m_controller:sendGetViewCmd()

    -- 打点
    LogController:postEventLog("KingRoadView_v2021_Enter")
    return true
end

function KingRoadView_v2021:initTips()
    local tips = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57641", "desc")
    self.ui.m_btnInfo:setVisible(tips ~= nil and tips ~= "")
end

function KingRoadView_v2021:addScrollView()
    self.scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    self.scrollView:setViewSize(viewSize)
    self.ui.m_listNode:addChild(self.scrollView)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    local contentSize = self.ui.m_mileStoneRoot:getContentSize()
    self.scrollView:setContentSize(contentSize)
    self.scrollView:setDelegate()
    self.scrollView:setPosition(cc.p(0, 0))
    self.scrollView:setAnchorPoint(cc.p(0, 0))
    self.scrollView:setBounceable(false)
    self.ui.m_mileStoneRoot:removeFromParent()
    self.scrollView:addChild(self.ui.m_mileStoneRoot)
    self.ui.m_mileStoneRoot:setPosition(cc.p(0, 0))
    local minOffset = self.scrollView:minContainerOffset()
    self.scrollView:setContentOffset(cc.p(0, minOffset.y))

    self.scrollView:setTouchEnabled(viewSize.height < 850)
end

function KingRoadView_v2021:addUserIcon()
    -- 当前里程碑需要加领主头像
    local lordPic = CCLoadSprite:createSprite(GlobalData:call("shared"):getProperty("playerInfo"):call("getPic"))    -- 领主头像
    if lordPic then
        self.ui.m_userIconNode:addChild(lordPic)
        lordPic:setPositionY(34)
        lordPic:setScale(0.36)
    end
end

function KingRoadView_v2021:updateView()
    self.m_curMilestone = self.m_controller:getCurMilestone()
    if not self.m_curMilestone then
        return
    end

    self.ui.m_title:setString(self.m_controller:getObjName())
    self:updateBg()
    self:updateCurrentInfo()
    self:resetScheduler()
    self:updateListInfo()
end

function KingRoadView_v2021:updateBg()
    local bgName = self.m_controller:getBgName()
    self.ui.m_listBg:setSpriteFrame(CCLoadSprite:call("loadResource", bgName))
end

-- 刷新当前里程碑信息
function KingRoadView_v2021:updateCurrentInfo()
    --[[
        <kingroad_milestone> (里程碑按显示顺序配置)
            id
            type  类型，0=王者之路，1=进阶之路
            title 里程碑名字
            position 显示位置，参照赛事中心表<glory_review>
            relation 节点连线相关，参照赛事中心表<glory_review>
    ]]

    if self.m_curMilestone.index == FINAL_MILESTONE then
        -- 52133371=已完成所有里程碑任务，点击宝箱可领取最终奖励
        self.ui.m_milestoneName:setVisible(false)
        self.ui.m_milestoneFinal:setVisible(true)
        self.ui.m_milestoneFinal:setString(getLang("52133371"))
    else
        self.ui.m_milestoneName:setVisible(true)
        self.ui.m_milestoneFinal:setVisible(false)
        self.ui.m_milestoneName:setString(getLang(self.m_curMilestone.config.title))
    end
    
    -- 刷新任务信息
    --[[
        taskList (Array)  任务列表
            id (String)      任务的配置id
            type             任务类型
            process (long)       已完成的数量
            targetNum (long) 完成任务所需目标值
            config   任务前端配置
                id
                task_type   任务类型
                task_dialog 任务描述
                task_target 任务目标

                如果需要跳转，配置一下两项：
                task_go_type
                task_go
    ]]
    local taskList = self.m_curMilestone.taskList or {}
    for index, taskDesc in ipairs(self.m_taskDescArr) do
        local taskData = taskList[index]
        if taskData then
            local params = string.split(taskData.config.task_target, "|")
            taskDesc:setString(getLang(taskData.config.task_dialog, unpack(params)))
            self.m_taskNumArr[index]:setString(string.format("%d/%d", taskData.process, taskData.targetNum))
            if taskData.process >= taskData.targetNum then
                -- 已完成
                taskDesc:setColor(cc.c3b(255, 255, 255))
                self.m_taskNumArr[index]:setColor(cc.c3b(20, 255, 20))
                self.m_reachBgArr[index]:setVisible(true)
                self.m_notReachBgArr[index]:setVisible(false)
            else
                -- 未完成
                taskDesc:setColor(cc.c3b(24, 0, 0))
                self.m_taskNumArr[index]:setColor(cc.c3b(24, 0, 0))
                self.m_reachBgArr[index]:setVisible(false)
                self.m_notReachBgArr[index]:setVisible(true)
            end
        else
            taskDesc:setString("")
            self.m_taskNumArr[index]:setString("")
            self.m_reachBgArr[index]:setVisible(false)
            self.m_notReachBgArr[index]:setVisible(false)
        end
    end
end

-- 刷新里程碑列表
function KingRoadView_v2021:updateListInfo()
    local milestoneList = self.m_controller:getMilestoneList()
    
    -- 当前里程碑领主头像
    local curIndex = self.m_curMilestone and self.m_curMilestone.index or nil
    if curIndex then
        local posX, posY = self.m_btnArr[curIndex]:getPosition()
        self.ui.m_userIconRoot:setPosition(posX, posY+30)
    end
    
    -- 里程碑列表
    for index, mileStone in ipairs(milestoneList) do
        local label     = self.m_labelArr[index]
        local btn       = self.m_btnArr[index]
        local canGetBg  = self.m_canGetBgArr[index]
        if mileStone then
            if label then
                label:setString(mileStone.index)
            end

            if mileStone.status == 0 then
                btn:setEnabled(true)
                -- canGetBg:setVisible(false)
                canGetBg:removeAllChildren()
            elseif mileStone.status == 1 then
                btn:setEnabled(true)
                local scale = mileStone.index == FINAL_MILESTONE and 1 or 0.6
                self:createParticle(canGetBg, scale)
            else
                btn:setEnabled(false)
                -- canGetBg:setVisible(false)
                canGetBg:removeAllChildren()
            end

            if mileStone.index == FINAL_MILESTONE then
                CCCommonUtilsForLua:setSpriteGray(self.ui.m_finalReward, mileStone.status > 1)
            end
        end
    end
end

function KingRoadView_v2021:createParticle(node, scale)
    node:removeAllChildren()
    
    local prefix = "Feedback_"
    local count = 4
    for i = 2, count do
        local particle = ParticleController:call("createParticle", prefix .. i)
        particle:setPositionType(1)
        particle:setScale(scale)
        node:addChild(particle)
    end

    local particle2 = ParticleController:call("createParticle", "Feedback_1")
    particle2:setPositionType(1)
    particle2:setScale(scale)
    node:addChild(particle2)
end

function KingRoadView_v2021:resetScheduler()
    self:removeScheduler()
    self:updateTime()
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
end

function KingRoadView_v2021:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function KingRoadView_v2021:updateTime(dt)
    -- 倒计时
    local obj = ActivityController:call("getActObj", "57641")
    if obj then
        local nowtime = getWorldTime()
        local sT = atoi(obj:getProperty("startTime"))
        local eT = self.m_controller:getEndTime()
        if nowtime >= sT and nowtime < eT then
            self.ui.m_leftTime:setString(getLang("9900332", CC_SECTOA(eT - nowtime)))
        else
            self.ui.m_leftTime:setVisible(false)
            self:removeScheduler()
        end
    end
end

function KingRoadView_v2021:onEnter()
    registerScriptObserver(self, self.updateView, "KingRoadView_v2021:updateView")
end

function KingRoadView_v2021:onExit()
    unregisterScriptObserver(self, "KingRoadView_v2021:updateView")
    self:removeScheduler()
end

function KingRoadView_v2021:onClickBtnInfo()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57641", "desc"))
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function KingRoadView_v2021:onClickMilestone(index)
    local milestoneList = self.m_controller:getMilestoneList()
    local mileStone = milestoneList[index]

    if not mileStone then
        return
    end

    if mileStone.status == 0 then
        -- 打开任务奖励信息
        if mileStone.index == FINAL_MILESTONE then
            local view = Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardFinalView_v2021"):create(mileStone)
            PopupViewController:addPopupView(view)
        else
            local view = Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardView_v2021"):create(mileStone)
            PopupViewController:addPopupView(view)
        end
    elseif mileStone.status == 1 then
        -- 领取奖励
        require("game.NewUserActivity.KingRoad_v2021.KingRoadController_v2021"):getMilestoneReward(mileStone.config.type, mileStone.index)
    else
        -- 164317=奖励已领取
        LuaController:flyHint("", "", getLang("164317"))
    end
end

function KingRoadView_v2021:onClickMilestone1()
    self:onClickMilestone(1)
end

function KingRoadView_v2021:onClickMilestone2()
    self:onClickMilestone(2)
end

function KingRoadView_v2021:onClickMilestone3()
    self:onClickMilestone(3)
end

function KingRoadView_v2021:onClickMilestone4()
    self:onClickMilestone(4)
end

function KingRoadView_v2021:onClickMilestone5()
    self:onClickMilestone(5)
end

function KingRoadView_v2021:onClickMilestone6()
    self:onClickMilestone(6)
end

function KingRoadView_v2021:onClickMilestone7()
    self:onClickMilestone(7)
end

function KingRoadView_v2021:onClickMilestone8()
    self:onClickMilestone(8)
end

function KingRoadView_v2021:onClickMilestone9()
    self:onClickMilestone(9)
end

function KingRoadView_v2021:onClickMilestone10()
    self:onClickMilestone(10)
end

function KingRoadView_v2021:onClickMilestone11()
    self:onClickMilestone(11)
end

return KingRoadView_v2021