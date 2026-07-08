--漫游东大路 界面
local EastRoadMainNode = class("EastRoadMainNode", cc.Node)

local aniBg
local aniIcon
local m_leftTime

function EastRoadMainNode:create(size)
    local view = EastRoadMainNode.new()
   
    Drequire("game.EastRoad.EastRoadMainNode_ui"):create(view, 0,size)
    if view:initView() then return view end
end

function EastRoadMainNode:ctor()
    self.ctrl = require("game.EastRoad.EastRoadCtl"):getInstance()
  
end

function EastRoadMainNode:initView()
    self.ui.m_actDes:setString(getLang("52045260"))
    local size = self:getContentSize()
    self.ui.m_bgAni:setPosition(cc.p(size.width/2, size.height/2+120))
    self.ui.m_sprBg:setScale(0.99, 0.85)

    if not self.aniBg then
		self.aniBg = self:createAnimation("sk_EastRoad1.atlas", "EastRoad1.json")
		if self.aniBg then 
            self.ui.m_bgAni:addChild(self.aniBg)
            self.aniBg:setAnimation(0, "animation", true)
        end
	end

    self.aniIcon = {}
    local aniIconPos = {{-200,-250},{-200,-150},{-100,-250},{30,-320},{200,-150},{-240,-80},{110, -260},{-180,-10},{170,-20}}
    if self.aniIcon then
        for i = 1, 9, 1 do
            local iconAni = self:createAnimation("sk_EastRoad2.atlas", "EastRoad2.json")
            if iconAni then
                self.ui.m_bgAni:addChild(iconAni)
                iconAni:setPosition(cc.p(aniIconPos[i][1],aniIconPos[i][2]))
                iconAni:setAnimation(0, i, true)
                self.aniIcon[i] = iconAni
            end
        end
    end

    return true
end

function EastRoadMainNode:refreshNode()
    self.ui.m_progressNode:setVisible( self.ctrl.state == 1 )
    self.ui.m_nodeBox:setVisible( self.ctrl.state == 1)
    local btnTitle = self.ctrl.state == 1 and "52045267" or "52045271"
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btn, getLang(btnTitle))
    if  self.ctrl.state == 1 then
        --捐献阶段
        local now = getWorldTime()
        self.m_leftTime = self.ctrl.donateEnd - now
        self.ui.m_actTime:setString(getLang("52045612", CC_SECTOA(self.m_leftTime)))
        self:startTimer()

        --宝箱
        local progressBarSize = self:getContentSize()
        local viewWidth = progressBarSize.width - 60
       
         local progressView =
            createACommonProgressView(
            self.ctrl.scoreData,
            self.ctrl.todayScore,
            function(one)
               self.ctrl:reqReward( one.id,one.index)
            end,
            viewWidth
        )
        if  progressView then
            self.ui.m_nodePro:removeAllChildren()
            progressView:setPosition(ccp(progressBarSize.width * 0.5 - 10, 30))
            self.ui.m_nodePro:addChild(progressView)
            progressView:scrollToFirstCanRewardNode()
        end
    else
        self.ui.m_btn:setEnabled(false)
        self:initActEndTime()
    end
 
end

function EastRoadMainNode:initActEndTime()
    local actObj = ActivityController:call("getActObj", self.ctrl.actId) 
    if actObj then
        local now = getWorldTime()
        local endTime = actObj:getProperty("endTime")
        if now < endTime then
            self.m_leftTime = endTime - now
            self.ui.m_actTime:setString(getLang("52045613", CC_SECTOA(self.m_leftTime)))
            self:startTimer()
        else
            self.ui.m_actTime:setString("52045271")
        end
    end
end

function EastRoadMainNode:onClickBtn()
    if self.ctrl.state == 2 then
        --当活动捐赠结束后iu，不做任何跳转
    else
        --跳转捐献界面
        local view = Drequire("game.EastRoad.EastRoadDonateView"):create()
        PopupViewController:addPopupInView(view)
    end
end


function EastRoadMainNode:onEnter()
    registerScriptObserver(self, self.refreshNode, "EastRoad_refresh")
    self.ctrl:reqData()
end
function EastRoadMainNode:onExit()
    unregisterScriptObserver(self, "EastRoad_refresh")
    self:stopTimer()
end

function EastRoadMainNode:startTimer()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        if not tolua.isnull(self) then
            self:onEnterFrame(dt)
        end
	end, 1, false))
end

function EastRoadMainNode:stopTimer()
    if not self.entry then return end
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function EastRoadMainNode:onEnterFrame(dt)
    if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
        if  self.ctrl.state == 1 then
            self.ui.m_actTime:setString(getLang("52045612", CC_SECTOA(self.m_leftTime)))
        else
            self.ui.m_actTime:setString(getLang("52045613", CC_SECTOA(self.m_leftTime)))
        end
    else
        -- 检查是否捐献倒计时结束，进入到活动倒计时
        if self.ctrl:isOpen() then
            self:initActEndTime()
        else
            self.ui.m_actTime:setString("52045271")
            self:stopTimer()
        end
	end
end

function EastRoadMainNode:createAnimation( fileName,jsonName)
	--添加界面效果以及动画
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. jsonName
	local atlas = rootPath .. fileName
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end


return EastRoadMainNode
