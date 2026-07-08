local FestivalActHeroComeNode = class('FestivalActHeroComeNode', cc.Node)

local default_ccb_ui = 'game.FestivalActivities.FestivalActHeroComeNode_ui'

function FestivalActHeroComeNode:ctor(actId, ccb_ui)
    ccb_ui = ccb_ui or default_ccb_ui
    Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self.controller = require('game.FestivalActivities.FestivalActHeroComeNodeCtr').getInstance()
	self:initBase()
	self.controller:reqData(actId)
end

function FestivalActHeroComeNode:create(actId, ccb_ui)
    local node = FestivalActHeroComeNode.new(actId, shareId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function FestivalActHeroComeNode:initNode()
    return true
end

function FestivalActHeroComeNode:initBase()
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
	end
	self:changeBG()
end

function FestivalActHeroComeNode:changeBG()
	--广告图
	local frame = self.actObj ~= nil and self.actObj:getAdFrame()  or nil
	local bg = nil
	if frame then		 
		bg = cc.Sprite:createWithSpriteFrame(frame)
		CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
		self.ui.m_bgNode:removeAllChildren()
		self.ui.m_bgNode:addChild(bg)
	end		
end

function FestivalActHeroComeNode:refreshUI()
   
    ---创建进度
    local progressBarSize = self.ui.m_progressNode:getContentSize()
    local viewWidth = progressBarSize.width - 60
   -- dump(self.controller.awards, 'self.controller.awards----')
    local view =
        createACommonProgressView(
        self.controller.awards,
        self.controller.pro,
        function(one)
            self.controller:reqReward(self.actId, one.index)
        end,
        viewWidth
    )
    if view then
        if self.progressView then
            self.ui.m_progressNode:removeChild(self.progressView)
        end
        view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
        self.ui.m_progressNode:addChild(view)
        self.progressView = view
    end

    self.ui.m_lbLeftTask:setString(getLang("670663",self.controller.finishTask,self.controller.allTask))
    self.ui.m_lbTask:setString(getLang(self.controller.desc,self.controller.taskProgress,self.controller.taskTarget))
    self.ui.m_lbTime:setString("00:00")
    self.ui.m_lb1:setPositionX(-self.ui.m_lb1:getContentSize().width /2- self.ui.m_lbTime:getContentSize().width/2)
    self.ui.m_lbTime:setPositionX( self.ui.m_lb1:getPositionX() + self.ui.m_lb1:getContentSize().width)
    --倒计时
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end
    if self.controller.taskRefreshTime > getTimeStamp() then
        self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:onUpdateTime(dt)
             end, 1, false))
            self:onUpdateTime(0)
    end

   
end

function FestivalActHeroComeNode:onUpdateTime(dt)
    local leftTime = self.controller.taskRefreshTime - getTimeStamp()
    if leftTime > 0 then
      
        self.ui.m_lbTime:setString(CC_SECTOA(leftTime))
    else
       
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
        self.ui.m_lbTime:setString("00:00") 
              
    end
end

function FestivalActHeroComeNode:onEnter()
    registerScriptObserver(self, self.refreshUI, 'FestivalActHeroComeNode_refresh')
end

function FestivalActHeroComeNode:onExit()
    unregisterScriptObserver(self, 'FestivalActHeroComeNode_refresh')
    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end
end


function FestivalActHeroComeNode:onClickDetailBtn(...)
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang("670665"))
    PopupViewController:addPopupView(view)
end

function FestivalActHeroComeNode:onClickStartTask(...)
   if self.controller.taskGoType and self.controller.taskGo then
      PopupViewController:call("removeAllPopupView")
      CCCommonUtilsForLua.jumpToTarget(self.controller.taskGoType,self.controller.taskGo)
      --数据打点
      local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	  if playerInfo == nil then return end
       local myUid = playerInfo:getProperty("uid")
       
      
    end
end
return FestivalActHeroComeNode
