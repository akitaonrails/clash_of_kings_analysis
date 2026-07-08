local FestivalActivitiesMakexxxNode = class("FestivalActivitiesMakexxxNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMakexxxNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMakexxxNode_v2_ui"
end
local function createItem( strItemId, iconNode, numLable )
	local itemCount = getToolCount(strItemId)
	local tbl = {itemId = strItemId, type = 0, num = itemCount}
    iconNode:removeAllChildren()
    LibaoCommonFunc.createItemInfoShow(tbl, iconNode, 80, nil, numLable, nil,true)
    local bg = iconNode:getChildByTag(100)
    if bg then 
    	bg:setVisible(false)
    end
end

function FestivalActivitiesMakexxxNode:ctor(actId, ccb_ui)
	dump(ccb_ui, "FestivalActivitiesMakexxxNode:ctor+++")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId or actId_MakeDumplings
	self:initBase()
end

function FestivalActivitiesMakexxxNode:create(actId, ccb_ui)
	local node = FestivalActivitiesMakexxxNode.new(actId, ccb_ui)
	if node:initNode() then 
		return node 
	end
end

function FestivalActivitiesMakexxxNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesMakexxxNode:initBase()
	dump(self.actId,"FestivalActivitiesMakexxxNode:initBase+++")
	self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
	self.MakeController.actId = self.actId
	self:changeBg()
	self:makeTools()
end

function FestivalActivitiesMakexxxNode:makeTools()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTool1, getLang("105086")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTool2, getLang("105086")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTool3, getLang("105086")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMake, getLang("4249714")) 
	local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1") --"214548;214549;214550"
	if tools then
		local tblTools = string.split(tools, ";")
		self.tool1 = tonumber(tblTools[1])
		self.tool2 = tonumber(tblTools[2])
		self.tool3 = tonumber(tblTools[3]) 
		createItem(tostring(self.tool1), self.ui.m_iconSpNode1, self.ui.m_iconNumLabel1)
		createItem(tostring(self.tool2), self.ui.m_iconSpNode2, self.ui.m_iconNumLabel2)
		createItem(tostring(self.tool3), self.ui.m_iconSpNode3, self.ui.m_iconNumLabel3)
	end
end

function FestivalActivitiesMakexxxNode:changeBg()
	local bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")..".png"
	local sprPic = CCLoadSprite:call("createScale9Sprite", bgPic)
    dump(bgPic,"makexxxPic+++")
	if sprPic then 
    	sprPic:setAnchorPoint(cc.p(0.5, 1))
    	self.ui.m_nodeCakePic:addChild(sprPic)
	end
end

function FestivalActivitiesMakexxxNode:updateView()
	dump(self.MakeController,"FestivalActivitiesMakexxxNode:updateView+++1",10)
	local data = self.MakeController:getData(self.actId)
	self.ui.m_tipsLbl:setString(getLang("4249713", tostring(data.canMakexxxTimesLeft))) 
	self:setReward(data.rewardId)
	self.ui.m_iconNumLabel1:setString("X"..getToolCount(self.tool1))
	self.ui.m_iconNumLabel2:setString("X"..getToolCount(self.tool2))
	self.ui.m_iconNumLabel3:setString("X"..getToolCount(self.tool3))
end 

function FestivalActivitiesMakexxxNode:onEnter()
 	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then 
			rewardId = ref:getCString() 
		end
		if self.m_requestedRewardId and self.m_requestedRewardId ~= "" 
			                        and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.updateView, self.MakeController.MakeXXXMsg)
    registerScriptObserver(self, self.updateView, self.MakeController.MakeXXXMainDataMsg)
    registerScriptObserver(self, self.onReqHelpMakexxx, MSG_MAKE_XXX_REQ_HELP)
    self.MakeController:reqData(self.actId)
end

function FestivalActivitiesMakexxxNode:onExit()
    unregisterScriptObserver(self, self.MakeController.MakeXXXMsg)
    unregisterScriptObserver(self, self.MakeController.MakeXXXMainDataMsg)
    unregisterScriptObserver(self, MSG_MAKE_XXX_REQ_HELP)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesMakexxxNode:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function FestivalActivitiesMakexxxNode:onTouchEnded(x, y)
	
end

function FestivalActivitiesMakexxxNode:onReqHelpMakexxx()
	self.MakeController:reqHelpMakexxx({goodsId=self.curReqGoodsId, dialog1="110246",dialog2="4249993"})
end

function FestivalActivitiesMakexxxNode:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", rewardId)
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function FestivalActivitiesMakexxxNode:showMakingAni(toolIndex)
	local tblItemIds = {self.tool1, self.tool2, self.tool3}
	local itemId = tblItemIds[toolIndex]
	local toPos = cc.p(0, -60)
 	local fromNode = self.ui["m_iconSpNode"..toolIndex]
    local fromPos = self.ui.m_nodeCakePic:convertToNodeSpace(fromNode:convertToWorldSpace(cc.p(0,0)))
    local aniNode = CCNode:create()
    self.ui.m_nodeCakePic:addChild(aniNode)
    aniNode:setPosition(fromPos)
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "icon") .. ".png"
    -- MyPrint("toolIndex, itemId, iconName+++",toolIndex, itemId, iconName)
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    aniNode:addChild(iconSpr)
    local s1 = cc.MoveTo:create(0.3, toPos)
    local s2 = cc.RotateTo:create(0.3, 720)
    local spawn = cc.Spawn:create(s1,s2)
    local action = cc.Sequence:create(spawn, cc.Hide:create())
    aniNode:runAction(action)
end

function FestivalActivitiesMakexxxNode:onClickMake()
	local data = self.MakeController:getData(self.actId)
	if data.canMakexxxTimesLeft < 1 then 
		LuaController:flyHint("", "", getLang("4249723"))
		return
	elseif getToolCount(self.tool2) == 0 
		or getToolCount(self.tool1) == 0 
		or getToolCount(self.tool3) == 0 then
		LuaController:flyHint("", "", getLang("4249722"))
		return
	end
	self:showMakingAni(1)
	self:showMakingAni(2)
	self:showMakingAni(3)
	self.MakeController:reqMakexxx()
end

function FestivalActivitiesMakexxxNode:showItemGetView( itemId )
	dump(itemId, "showItemGetView+++163")
	self.curReqGoodsId = itemId
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end 

function FestivalActivitiesMakexxxNode:onGetTool1BtnClick()
	self:showItemGetView(self.tool1)
end

function FestivalActivitiesMakexxxNode:onGetTool2BtnClick()
	self:showItemGetView(self.tool2)
end

function FestivalActivitiesMakexxxNode:onGetTool3BtnClick()
	self:showItemGetView(self.tool3)
end

function FestivalActivitiesMakexxxNode:onClickClose()
    PopupViewController:call("removePopupView", self)
end

return FestivalActivitiesMakexxxNode