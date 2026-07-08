----------------
--活动引导跳转入口
----------------
local FestivalActJumpTipNode = class("FestivalActJumpTipNode", cc.Node)

function FestivalActJumpTipNode:ctor(actId)
    local para7 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  actId,"para7")
	
    local ccbi = para7 ~= "" and para7 or "FestivalActJumpTipNode.ccbi"
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end
	utils.getExtendClass( "Template_ui" ):create(self,ccbi,0,nil,true,{'onClickDetailBtn','onClickGo'})
	self.actId = actId
    self:initBase()
	
end

function FestivalActJumpTipNode:create(actId, ccb_ui)
	local node = FestivalActJumpTipNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActJumpTipNode:initNode( )
	return true
end

function FestivalActJumpTipNode:initBase()
	local bgSF = self.actObj ~= nil and self.actObj:getAdFrame()  or nil
    local bg = nil
	if  bgSF then		 
		bg = cc.Sprite:createWithSpriteFrame(bgSF)
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
	end		
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)
	local bgSize = bg:getContentSize()
    bg:setPosition(ccp(0,-bgSize.height/2))
	self.para3 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para3")
	self.tipDialog = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para1")
	self.ui.m_btn1:setVisible(self.para3 ~= "")
	--self.tipDialog = "52034846"
	self.ui.m_sprTip:setVisible(self.tipDialog ~= "")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang("9461549"))
	if self.tipDialog ~= "" then
		local scrollView = cc.ScrollView:create()
		local viewSize = self.ui.m_lbtipNode:getContentSize()
		scrollView:setViewSize(viewSize)
		scrollView:setPosition(CCPoint(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(1)
		scrollView:setClippingToBounds(true)
		scrollView:setBounceable(true)
	
		self.ui.m_lbtipNode:addChild(scrollView)
		local desLabel = cc.Label:createWithSystemFont(getLang(self.tipDialog), "Helvetica", 22, cc.size(viewSize.width,0))
		desLabel:setColor(cc.c3b(236, 220, 170))
		scrollView:addChild(desLabel)
		scrollView:setContentSize(desLabel:getContentSize())
		scrollView:setContentOffset(cc.p(0, viewSize.height - desLabel:getContentSize().height))
		scrollView:setTouchEnabled(viewSize.height - desLabel:getContentSize().height < 0)
	end
	
end

function FestivalActJumpTipNode:onClickGo()
	--local para2 = "7;58"
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para2")
	local jumpStr = string.split(para2,";")
	 if #jumpStr > 1 then		
		CCCommonUtilsForLua.jumpToTarget(jumpStr[1],jumpStr[2])
	end	
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")	
end


function FestivalActJumpTipNode:onClickDetailBtn( ... )
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.para3))
	PopupViewController:addPopupView(view)
end
return FestivalActJumpTipNode
