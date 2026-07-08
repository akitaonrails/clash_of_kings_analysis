---欢乐争霸界面
local FestivalActJoyForCompeteNode = class("FestivalActJoyForCompeteNode", cc.Layer)




function FestivalActJoyForCompeteNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName","Puzzle_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.SixAnniversary.FestivalActJoyForCompeteNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.controller = require("game.FestivalActivities.SixAnniversary.FestivalActJoyForCompeteCtr").getInstance()
	self.actId = actId
 
end

function FestivalActJoyForCompeteNode:create(actId, ccb_ui)
	local node = FestivalActJoyForCompeteNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActJoyForCompeteNode:initNode( )

    self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end
   --广告图
	local frame = self.actObj ~= nil and self.actObj:getAdFrame()  or nil
	local bg = nil
	if frame then		 
		bg = cc.Sprite:createWithSpriteFrame(frame)
		CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
		self.ui.m_bgNode:removeAllChildren()
		self.ui.m_bgNode:addChild(bg)
    end	
    --按钮	
     for i = 1, 3 do
        local btnName = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1"),";")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btn"..i], getLang(btnName[i]))
     end
     self.descDialog =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3"),";")

    self.helpDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
    self.ui.m_btnHelp:setVisible(self.helpDialog ~= "")
  
    self.curTag = 1
   
    self.controller:reqData(self.actId)

	return true
end

function FestivalActJoyForCompeteNode:refreshUI()
   local actData = self.controller:getData(self.actId)
   if not actData then return end
    for i = 1, 2 do
      self.ui["m_btn"..i]:setEnabled(self.curTag ~= i)
      self.ui["m_redPt"..i]:setVisible(actData.scoreData[i].redNum > 0)
    end
   --进度
    local scoreData = actData.scoreData[self.curTag]
    if scoreData then
       
        local progressBarSize = self.ui.m_nodePro:getContentSize()
        local viewWidth = progressBarSize.width - 60
       
         local progressView =
            createACommonProgressView(
            scoreData.award,
            scoreData.pro,
            function(one)
               self.controller:reqReward(self.actId,one.configId, scoreData.type)
            end,
            viewWidth
        )
        if  progressView then
            self.ui.m_nodePro:removeAllChildren()
            progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
            self.ui.m_nodePro:addChild(progressView)
        end
    end
    ---描述
    local dialogID=  self.descDialog
    self.ui.m_lbDesc:setString(getLang(dialogID[self.curTag] or ""))

end





function FestivalActJoyForCompeteNode:onClickBtn1(  )

    if self.curTag == 1 then return  end
    self.curTag = 1
    self:refreshUI()

end

function  FestivalActJoyForCompeteNode:onClickBtn2()
  if self.curTag == 2 then return  end
     self.curTag = 2
     self:refreshUI()
end

function  FestivalActJoyForCompeteNode:onClickBtn3()
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para2")
   -- para2 = "8;57549"
	local jumpStr = string.split(para2,";")
	 if #jumpStr > 1 then		
		CCCommonUtilsForLua.jumpToTarget(jumpStr[1],jumpStr[2])
	 end	
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")
end
function FestivalActJoyForCompeteNode:onClickBtnDesc( ... )
    -- body
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang(self.helpDialog))
    PopupViewController:addPopupView(view)
end

function FestivalActJoyForCompeteNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA") 
   
end

function FestivalActJoyForCompeteNode:onExit( )
	 unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
   
end




return FestivalActJoyForCompeteNode