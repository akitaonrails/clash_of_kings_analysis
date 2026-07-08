-- 活动通用预告界面
local ActivityPreviewNode = class("ActivityPreviewNode", cc.Node)
local default_ccb_ui = "game.activity.ActivityPreviewNode_ui"

local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
local AvatarDuoBaoDrawController = require("game.avatar.AvatarDuoBaoDrawController").getInstance()
local FestivalActHappyHitBallCtr = require("game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallCtr").getInstance()

function ActivityPreviewNode:create(params)
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPreview_face")
    utils.loadDynamicResourceByFoldName("ActivityPreview_face")

    local view = ActivityPreviewNode.new()
    Drequire("game.activity.ActivityPreview.ActivityPreviewNode_ui"):create(view,1,params.viewSize)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function ActivityPreviewNode:initView(params)
    self.params = params
    self.actCtrl = params.actCtrl
    self.activityId = params.activityId
    self.viewKey = params.viewKey
    self.previewEndTime = 0
    self.viewCtrl = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
    self.viewCfg = self.viewCtrl:getPreviewCfgById(self.activityId)
    self.viewCtrl:setPreviewKey(params.viewKey)
    local bgStr = "ActivityPreviewBg_"..self.activityId..".png"
    self.ui.m_preBg:setSpriteFrame(CCLoadSprite:call("getSF", bgStr))
    local itemStr = "ActivityPreviewDi_"..self.activityId..".png"
    local itemBg = CCLoadSprite:call("getSF", itemStr)
    if itemBg then
        self.ui.m_itemBg:setSpriteFrame(itemBg)
        self.ui.m_rewardBg1:setVisible(false)
    end
    
    if self.viewCfg.bottom_des and self.viewCfg.bottom_des ~= "" then 
        self.ui.m_descLabel:setString(getLang(self.viewCfg.bottom_des))
    else 
        self.ui.m_descLabel:setString(getLang("53119803"))
    end 
 
    if self.activityId == WorldCupCompetitionCtl:getActId() then
        self.ui.m_preBg:setAnchorPoint(cc.p(0.5,0.5))
        self.ui.m_preBg:setPosition(cc.p(self:getContentSize().width/2,self:getContentSize().height/2))
    end

    if  self.activityId == AvatarDuoBaoDrawController:getActId()
            or self.activityId == FestivalActHappyHitBallCtr.activityId then -- 碎碎球 装扮夺宝预告适配
        self.ui.m_preBg:setPositionY(self.ui.m_preBg:getPositionY() + 240) 
    end
        
   

    local showReward = false
    local preview_rewards = self.viewCfg.preview_rewards
    if preview_rewards then
        local rewardData = {}
        local arr = string.split(preview_rewards, "|")
        for i,v in ipairs(arr) do
            local oneData = {}
            oneData.type = 7
            oneData.value = {}
            oneData.value.id = v
            table.insert(rewardData, oneData)
        end
        showReward = true
        self.m_rewards = rewardData
        self:refreshRewardView()
    end
    self.ui.m_rewardNode:setVisible(showReward)
    
    self:addParAni()
    return true
end

function ActivityPreviewNode:refreshView()
    local time = self.viewCtrl.m_endTime
    if time then
        self.previewEndTime = GlobalDataCtr.changeTime(atoi(time)/1000) + 5 -- 加5秒延迟 再去请求服务器数据
        -- self.previewEndTime = atoi(params.previewEndTime)/1000
    end
    self.ui.m_btnReward:setVisible(false)
    self:updateActityTime()
end

function ActivityPreviewNode:refreshRewardView()

    self.ui.m_layerReward:removeAllChildren()
    local width = #self.m_rewards * 125
    local rewardBgWidth = #self.m_rewards * 130
    if width > 535 then
        rewardBgWidth,width = 535,535
    end

    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    94,130,1,{cc.c3b(255, 255, 255),18},8})
    self.ui.m_layerReward:addChild(tn)
    local height = self.ui.m_rewardBg:getContentSize().height
    self.ui.m_layerReward:setContentSize(cc.size(width,height))
    self.ui.m_rewardBg:setContentSize(cc.size(rewardBgWidth,height))
end

function ActivityPreviewNode:updateActityTime()
    -- local _stamp = GlobalData:call("getTimeStamp")
    local now = GlobalData:call("getWorldTime")
    if self.previewEndTime > now then
        self:updateTime( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
    else
        self.ui.m_lbTime:setString("00:00:00")
        self.ui.m_btnReward:setVisible(true)
        self:showTipAni(self.ui.m_btnReward)
        if self.v_checkOpen then
            self:getScheduler():unscheduleScriptEntry(self.v_checkOpen)
        end
        self.v_checkOpen = self:getScheduler():scheduleScriptFunc(function(dt) self:checkActivityOpen() end, 10, false)
    end
end

function ActivityPreviewNode:updateTime()
	-- local _stamp = GlobalData:call("getTimeStamp")
    local now = GlobalData:call("getWorldTime")
    if now < self.previewEndTime then
		local leftTime = self.previewEndTime - now 
        utils.attachCDForLabel(self.ui.m_lbTime, leftTime,nil,nil,nil,nil)
        --self.ui.m_lbTime:setString(format_time(leftTime))
	else
        -- 预告期结束，判断活动是否开启
        self.ui.m_lbTime:setString("00:00:00")
        local isOpen = self.actCtrl:checkOpen()
        if isOpen then
            self:stopTipAni(self.ui.m_btnReward)
            self.viewCtrl:pushUpdateTipCountMsg(true)
            gNotifierCenter:trigger("WelfareIntegrate_activity_goto",self.activityId)
        else
            self.ui.m_btnReward:setVisible(true)
            self:showTipAni(self.ui.m_btnReward)
            if self.v_scheduleId then
                self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            end
            if self.v_checkOpen then
                self:getScheduler():unscheduleScriptEntry(self.v_checkOpen)
            end
            self.v_checkOpen = self:getScheduler():scheduleScriptFunc(function(dt) self:checkActivityOpen() end, 10, false)
        end
	end
end

function ActivityPreviewNode:checkActivityOpen()
    local isOpen = self.actCtrl:checkOpen()
    if isOpen then
        self:stopTipAni(self.ui.m_btnReward)
        self.viewCtrl:pushUpdateTipCountMsg(true)
        gNotifierCenter:trigger("WelfareIntegrate_activity_goto",self.activityId)
    end
end

function ActivityPreviewNode:showTipAni(tipNode)
    self:stopTipAni(tipNode)

    local easeInAction1 = cc.EaseExponentialIn:create(cc.MoveBy:create(0.2, ccp(0, 10)));
    local easeInAction1Revers = cc.MoveBy:create(0.2, ccp(0, -10));
    
    local easeInAction2 = cc.EaseExponentialIn:create(cc.MoveBy:create(0.2, ccp(0, -10)));
    local easeInAction2Revers = cc.MoveBy:create(0.2, ccp(0, 10));

    local repeatAction = cc.Repeat:create(cc.Sequence:create(easeInAction1, easeInAction1Revers, easeInAction2, easeInAction2Revers, nil), 3);
    tipNode:runAction(
        cc.Sequence:create(repeatAction, 
        cc.DelayTime:create(5.0), 
        cc.CallFunc:create(function(tipNode)
                self:showTipAni(tipNode)
            end), 
        nil))
end

function ActivityPreviewNode:addParAni()
    if not self.ui.m_aniNode then return end
    if not self.anim then
        local anim = utils.createSpineAnimation("sk_Anni11NAstageliziFire.atlas", "skinparticle/sk_Anni11NAstageliziFire.json")
        if anim then
            self.ui.m_aniNode:addChild(anim)
            anim:setAnimation(0, "animation1", true)
            self.anim = anim
        end
    end
end

function ActivityPreviewNode:onEnter()
    registerScriptObserver(self, self.refreshView, 'MSG_ActivityPreview_DATA')
    registerScriptObserver(self, self.refreshRewardView, 'MSG_ActivityPreview_REWARD')
    self.viewCtrl:reqPreviewData(self.activityId)
    self.viewCtrl:saveRedPoint(self.activityId)
end

function ActivityPreviewNode:onExit()
    if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
    if self.v_checkOpen then
        self:getScheduler():unscheduleScriptEntry(self.v_checkOpen)
        self.v_checkOpen = nil
    end
    unregisterScriptObserver(self, 'MSG_ActivityPreview_DATA')
    unregisterScriptObserver(self, 'MSG_ActivityPreview_REWARD')
end


function ActivityPreviewNode:onClickReward()
    local m_info = self.viewCfg or {}
    local params = {
        activityId = self.activityId,
        rewardId = self.viewCfg.box_reward,
        maxTimes = self.viewCfg.box_limit,
        boxCd = self.viewCfg.box_cd
    }
    local view = Drequire('game.activity.ActivityPreview.ActivityPreviewTips').create(params,confirmFunc)
	PopupViewController:addPopupView(view)
end

function ActivityPreviewNode:stopTipAni(tipNode)
    tipNode:stopAllActions()
    tipNode:setPosition(self.ui.m_btnRewardRef:getPosition())
end

function ActivityPreviewNode:onClickTip()
    local params = {}
    params.title = getLang("672870")
    params.info = getLang(self.viewCfg.desc_info)
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
    LogController:postEventLog("BI_ACTIVITYPREVIEW_TIPS",{activityId = self.activityId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
end

return ActivityPreviewNode