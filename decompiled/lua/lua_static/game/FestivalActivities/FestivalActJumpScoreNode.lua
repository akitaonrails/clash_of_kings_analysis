----------------
--传奇之路 界面
----------------
local FestivalActJumpScoreNode = class("FestivalActJumpScoreNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActJumpScoreNode_ui"

function FestivalActJumpScoreNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "scoreProgress_face")
	ccb_ui = ccb_ui or default_ccb_ui
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId

	self.controller = require("game.FestivalActivities.FestivalActivitiesMonsterController").getInstance()
	self:initBase()
	
end

function FestivalActJumpScoreNode:create(actId, ccb_ui)
	local node = FestivalActJumpScoreNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActJumpScoreNode:initNode( )
	return true
end

function FestivalActJumpScoreNode:initBase()
	
	local bgSF = self.actObj ~= nil and self.actObj:getAdFrame()  or nil

	local bg = nil
	if  bgSF then		 
		bg = cc.Sprite:createWithSpriteFrame(bgSF)
		
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.6)
	end		
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)

	self.controller:reqData(self.actId)

	local title = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para1")
	self.ui.m_lbProTitle:setString(getLang(title))
	
	self.desc  = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"help")
    self.ui.m_btn1:setVisible(self.desc ~= "")
end

function FestivalActJumpScoreNode:refreshUI(ref)   
	local param = dictToLuaTable(ref)
	if not param or param.activityId ~= self.actId then
		return
	end

    local data = self.controller:getData(self.actId)
	if data and #data > 0 then 
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data)
		if view then
			self.ui.m_nodeProgress:removeAllChildren()
			self.ui.m_nodeProgress:addChild(view)
			view:scrollToFirstCanRewardNode()
		end
	end

   self.ui.m_lbMyScore:setString(getLang("681722",data.killNum))
   if  self.ui.m_lbPro then
	   self.ui.m_lbPro:setString(data.curPro.."/"..data.maxPro)
   end

end

function FestivalActJumpScoreNode:onEnter()
	registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActJumpScoreNode:onExit()
	unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActJumpScoreNode:onClickGo()
	
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para2")
	--local para2 = "57473"
	ActivityController.getInstance():openActUI(para2)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")	
end


function FestivalActJumpScoreNode:onClickDetailBtn( ... )
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.desc))
	PopupViewController:addPopupView(view)
	
end

function FestivalActJumpScoreNode:onClickBtnDesc( ... )
    -- body
    local para3 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para3")
    --para3 = "681023;681661;activity_score_process;57513"
    local desc = string.split(para3,";")
    if next(desc) == nil or #desc < 3 then return end
    local view = Drequire("game.WelfareIntegrate.godGift.GodGiftHelpRuleView"):create({title = desc[1],desc = desc[2],xmlName = desc[3],actId = desc[4]})
    PopupViewController:addPopupView(view)
end
return FestivalActJumpScoreNode
