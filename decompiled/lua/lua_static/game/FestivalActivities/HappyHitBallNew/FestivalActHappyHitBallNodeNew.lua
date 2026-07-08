
--- 碎碎欢乐球
local FestivalActHappyHitBallNodeNew = class("FestivalActHappyHitBallNodeNew", cc.Node)

local default_ccb_ui = "game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallNodeNew_ui"

function FestivalActHappyHitBallNodeNew:ctor(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "HappyHitBall_new_face")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActHappyHitBallNodeNew:create(actId, ccb_ui)
	local node = FestivalActHappyHitBallNodeNew.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActHappyHitBallNodeNew:initNode()
	
	return true
end

function FestivalActHappyHitBallNodeNew:initBase()
	self.controller = require("game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallCtrNew").getInstance()
	self.itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	--self.itemId = "36006528"
	self.help = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	self.controller:reqData(self.actId)
end

function FestivalActHappyHitBallNodeNew:onEnter()

	registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
	

end

function FestivalActHappyHitBallNodeNew:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)

end




function FestivalActHappyHitBallNodeNew:refreshUI()
    local data = self.controller:getData(self.actId)
	if data == nil then return end


    -- 道具id
  
	local itemCnt = 0
	local startBtnName = ""
	local type = -1
	if data.remainFree and data.freeLimit and data.freeLimit  > 0 then
		--免费
		itemCnt = data.remainFree
		self.ui.m_btnGo:setPositionY(50)
		startBtnName = getLang("103672")
		type = 2
	else
		--道具方式
		
		self.ui.m_nodeAddItem:setVisible(true)
		startBtnName = getLang("52044953")
		itemCnt = getToolCount(self.itemId)
		self.ui.m_lbItemNum:setString(itemCnt)
        self.ui.m_nodeUseItem:removeAllChildren()
		local item = {itemId = self.itemId,type = 0 }
		LibaoCommonFunc.createItemInfoShow(item, self.ui.m_nodeUseItem, 50, nil, nil, nil, true) 
		self.ui.m_nodeUseItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
		type = 0
	end
	
	--type 0 体力方式 1 金币方式 2 免费方式
	self.startType = itemCnt < data.needEnergy and 1 or type
	self.ui.m_nodeGold:setVisible(itemCnt < data.needEnergy)
	self.ui.m_goldTxt:setString(data.needGold)
	local btnName = itemCnt < data.needEnergy and "" or startBtnName
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, btnName)
	
	self.ui:setTableViewDataSource("m_tbView", data.rewards)
	self.ui.m_btnGo:setVisible(true)
	self.ui.m_btnGo:setEnabled(true)
	
end

function FestivalActHappyHitBallNodeNew:onClickGoto()
	local data = self.controller:getData(self.actId)
	if not data then return end
	if data.curTimes and data.timesLimit and data.curTimes >= data.timesLimit then
		LuaController:flyHint("","",getLang("52044987")) 
		return
	end
	--type 0 体力方式 1 金币方式 2 免费方式
    
	if self.startType == 1 then
		if GlobalDataCtr.getPlayerGold() < atoi(data.needGold) then
			YesNoDialog:call("gotoPayTips")
			return
		end
	end
	self.controller:reqStart(self.actId,self.startType )
    self.ui.m_btnGo:setEnabled(false)
end



--点击说明
function FestivalActHappyHitBallNodeNew:onClickDesc()

   if self.help == "" then return end
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.help ))
	PopupViewController:call("addPopupView", view)
end

function FestivalActHappyHitBallNodeNew:onClickBuyBtn()
	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create( self.itemId )
	 if view then
		 PopupViewController:call("addPopupView", view)
	 end
	
 end

return FestivalActHappyHitBallNodeNew