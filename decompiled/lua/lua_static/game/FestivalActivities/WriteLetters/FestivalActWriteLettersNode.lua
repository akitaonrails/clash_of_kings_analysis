
local FestivalActWriteLettersNode = class("FestivalActWriteLettersNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.WriteLetters.FestivalActWriteLettersNode_ui"



function FestivalActWriteLettersNode:ctor(actId, ccb_ui,viewSize)
	CCLoadSprite:call("loadDynamicResourceByName","WriteLetters_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	ccb_ui = ccb_ui or default_ccb_ui
	
	Drequire(ccb_ui):create(self, 0,viewSize)
	self.actId = actId

	self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
	self:initBase()
	
end

function FestivalActWriteLettersNode:create(actId, ccb_ui,viewSize)
	local node = FestivalActWriteLettersNode.new(actId, ccb_ui,viewSize)
	if node:initNode() then return node end
end

function FestivalActWriteLettersNode:initNode( )
	return true
end

function FestivalActWriteLettersNode:initBase()
	--背景图
	 local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	 local bgPic = CCLoadSprite:call("getSF",pic) and pic or "activity_ad_beiyong.png"
	 local bg = CCLoadSprite:createSprite(bgPic)
	 --CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
	 self.ui.m_bgNode:removeAllChildren()
	 self.ui.m_bgNode:addChild(bg)

	self.controller:reqData(self.actId)
	local title = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para3")
    self.ui.m_lb1:setString(getLang(title))


	
end
function FestivalActWriteLettersNode:refreshUI()


    ---创建进度
    local progressBarSize = self.ui.m_progressNode:getContentSize()
	local viewWidth = progressBarSize.width - 60
    --dump(self.controller.awards,"self.controller.awards----") 
    local view = createACommonProgressView(self.controller.awards, self.controller.pro , function(one)
	     self.controller:reqBoxReward()
	end, viewWidth)	
	if view then
		if self.progressView then
			self.ui.m_progressNode:removeChild(self.progressView)
		end
		view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
		self.ui.m_progressNode:addChild(view)
		self.progressView = view
	end


    self.ui.m_redDotNode:setVisible(self.controller.redNum > 0)
	
	-- 681398=今日可送{0}/{1}，可收{2}/{3}
	local can_write =  self.controller.dailyWrite
	local can_read = self.controller.dailyRead
    self.ui.m_limitInfoLabel:setString(getLang("681398", can_write, self.controller.dailyWriteLimit, can_read, self.controller.dailyReadLimit))


end

function FestivalActWriteLettersNode:updateTime(dt)
	if not self.endTime then 
		self.endTime = ActivityController.getInstance():getActRangeTime(self.actId) 
	end
	local leftTime = self.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(CC_SECTOA(leftTime))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
end

function FestivalActWriteLettersNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "FestivalActWriteLettersNode_refresh")
	if self.ui.m_lbTime then
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:updateTime(dt)
				end, 1, false))
		  self:updateTime(0)
	end
end

function FestivalActWriteLettersNode:onExit()
	unregisterScriptObserver(self, "FestivalActWriteLettersNode_refresh")
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
	
end


function FestivalActWriteLettersNode:onClickLetters()

	

    local view = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersListView"):create()
    PopupViewController:call("addPopupView", view)

end


function FestivalActWriteLettersNode:onClickSend()
       
        local view = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersWriteView"):create()
    PopupViewController:call("addPopupView", view)   
end



function FestivalActWriteLettersNode:onClickDetailBtn( ... )
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("670469"))
	PopupViewController:addPopupView(view)
end
return FestivalActWriteLettersNode
