local RamadanLampView =class("RamadanLampView",cc.Node)

function RamadanLampView:create(viewSize)
    local view =RamadanLampView:new()
    Drequire("game.WelfareIntegrate.RamadanLamp.RamadanLampView_ui"):create(view,0,viewSize)
    if view:initView(viewSize) == false then
        return nil
    end
    return view
end


function RamadanLampView:onEnter()
    registerScriptObserver(self, self.refreshView, 'RamadanLampView:refreshUI')
   
end

function RamadanLampView:onExit()
    unregisterScriptObserver(self, 'RamadanLampView:refreshUI')

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

function RamadanLampView:ctor()
    -- self.ctrl =require("game.WelfareIntegrate.RamadanLamp.RamadanLampController").getInstance()
    -- self.ctrl:reqGetAward()
end 


function RamadanLampView:initView()

    -- local spine =  utils.createSpineAnimation("sk_yuezhizhufu_lianzi.atlas","yuezhizhufu_lianzi.json")
    -- --m_pNodeEffect
    -- if spine then 
    --     spine:setPositionY(-455)
    --     spine:setAnimation(0, "animation", true)
    --     self.ui.m_pNodeEffect:addChild(spine)
    -- end 
    
    self.ctrl =require("game.WelfareIntegrate.RamadanLamp.RamadanLampController").getInstance()
    self.ctrl:reqGetAward()
  
    self.ui.m_lbState:setString(getLang(self.ctrl:getDialogId(4) or "52575290"))
    self.ui.m_BtnTitle:setString(getLang(self.ctrl:getDialogId(3) or "52247143"))
    --self.ui.m_lbState:setColor(cc.c3b(236,220,170))
   -- self.ui.m_lbFrequency:setColor(cc.c3b(255,246,0))
    self.ui.m_lbTime:setColor(cc.c3b(236,220,170))
end


-- 更新剩余时间
function RamadanLampView:updateStamp()
	local _stamp = getTimeStamp()
    local _time =  self.ctrl.m_endTime - _stamp
    if _time >= 0 then
        self.ui.m_lbTime:setString(getLang("671104")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_scheduleId = nil
        end
    end
end

function RamadanLampView:refreshView()
    if not self.v_scheduleId and self.ctrl.m_endTime > getTimeStamp() then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
        self:updateStamp( )
    end
    local str =string.join("",getLang( self.ctrl:getDialogId(2) or "52247142"),self.ctrl.useTimes,"/",self.ctrl.dailyLimit)
    self.ui.m_lbFrequency:setString(str)
    self:refreshBox()
    self:refreshSpine()
end

--宝箱进度条信息
function RamadanLampView:refreshBox()
    --创建进度条
    local progressBarSize =self.ui.m_progressNode:getContentSize()
    local viewWidth = progressBarSize.width - 60
    local view  = 
        createACommonProgressView(
        self.ctrl.awards,
        self.ctrl.score,
        function(one)
            self.ctrl:reqReward("57666", one.target,one.index)
        end,
        viewWidth
        )
    local gotReward =self.ctrl.gotReward
    if view then
        if self.progressView then
            self.ui.m_progressNode:removeChild(self.progressView)
        end
        --view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
        view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height))
        self.ui.m_progressNode:addChild(view)
        self.progressView = view
    end

end


-- 前往斋月灯
function RamadanLampView:onClickSure()
    --if self.ctrl.point > 0 then
        local point =self.ctrl.point or 400100
        self.ui.m_getBtn:setEnabled(false)
        CCCommonUtilsForLua.jumpToTarget(11, point)
        --self.ctrl:popMapRamadanLampPopView(self.ctrl.point)
    --end
end

--斋月灯spine
function RamadanLampView:refreshSpine()
    local function refreshDeng(event)
        local level =self.ctrl.level + 1
        level = math.min(level, 6)
        local animation = "SD"..level
        self.animationObj = self:playAniByName(self.animationObj, self.ui.m_spineNode,'sk_RamadanLamp.atlas','RamadanLamp.json',animation,nil,true)
    end

    if self.m_shineAni then
        refreshDeng()
        return
    end
    self.m_shineAni = self:playAniByName(self.m_shineAni, self.ui.m_spineShineNode,'sk_Ramadan_shine.atlas','Ramadan_shine.json','animation',nil,false)
    self:runAction(utils.getDelayAction(0.1,function()
        refreshDeng()
        self.ui.m_spineNode:setOpacity(0)
        self.ui.m_spineNode:runAction(cc.FadeIn:create(0.1))
    end))
end

function RamadanLampView:playAniByName(m_animationObj,pNode,atlasName,jsonName,aniName,CallBack,loopState)
	pNode:setVisible(true)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. atlasName
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        if not m_animationObj then
            local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
            if animationObj then  
                animationObj:setToSetupPose()
                pNode:addChild(animationObj)
                if CallBack then
                    animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
                end
                m_animationObj = animationObj
            end
        end
        m_animationObj:setAnimation(0, aniName, loopState)  
    end
    return m_animationObj
end

-- 解释按钮
function RamadanLampView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.ctrl:getDialogId(5) or "52247151"))
    PopupViewController:addPopupView(view)
end

return RamadanLampView