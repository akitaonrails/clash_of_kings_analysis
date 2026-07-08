
local MoonCakeView = class("MoonCakeView", function()
    -- return PopupBaseView:create()
	return cc.Layer:create()
end)

-- 面团 214020
-- 馅料 214021
-- 鸡蛋 214022
local MCView_ToolId_MianTuan = 214020
local MCView_ToolId_XianLiao = 214021
local MCView_ToolId_JiDan = 214022

-- 4249709=月饼
-- 4249710=面团
-- 4249711=鸡蛋
-- 4249712=馅料
-- 4249713=今日还可制作{0}个
-- 4249714=制作
-- 4249715=求助
-- 4249716=求助盟友
-- 4249717=前往
-- 4249718=赠送
-- 4249719=合成
-- 4249720=使用面团、馅料、鸡蛋制作月饼，获得大量奖励，也可以赠送给其他领主
-- 4249721=亲爱的盟友们，我缺少制作月饼的材料“{0}”，请帮助我！立即赠送
-- 4249722=您的材料不足，快去收集吧
-- 4249723=您今天制作已达上限
-- 4249724=求助成功，在联盟聊天中查看
-- 110234=您今天已经赠送太多次啦，无法继续赠送
-- 110235=赠送成功，对方已经收到您赠送的礼物啦！
-- 110232=每天最多可援助其他成员{0}次
-- 110236=已经有其他领主抢先一步协助该盟友啦！
-- 4249726=您求助的太频繁

function MoonCakeView:create(parent)
	local view = MoonCakeView.new()
	Drequire("game.activity.MidAutumnFestival.MoonCakeView_ui"):create(view, 0)
	if view:initView(parent) then
		return view
	end
end

local function getItemCount( itemId )
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	MyPrint("tinfo ", itemId, tinfo)
	if nil == tinfo then
		return 0
	end
	MyPrint("tinfo cnt", itemId, tinfo:call("getCNT"))
	return tinfo:call("getCNT")
end

local function createItem( strItemId, iconNode, numLable )
	local itemCount = getItemCount(strItemId)
	local tbl = {itemId = strItemId, type = 0, num = itemCount}
    iconNode:removeAllChildren()
    LibaoCommonFunc.createItemInfoShow(tbl, iconNode, 80, nil, numLable, nil,true)
    local bg = iconNode:getChildByTag(100)
    if bg then 
    	bg:setVisible(false)
    end
end

function MoonCakeView:initView(parent)
	dump("MoonCakeView:initView+++")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "MidAutumnFestival_face")
	self.CakeController = require("game.activity.MidAutumnFestival.MoonCakeController").getInstance()
	self.m_parent = parent
    local cakePic = CCLoadSprite:call("createScale9Sprite", "BG_moon_ad_2.png")
    dump(cakePic,"mooncakePic+++")
	if cakePic then 
    	cakePic:setAnchorPoint(cc.p(0.5, 1))
    	self.ui.m_nodeCakePic:addChild(cakePic)
	end

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetXianLiao, getLang("105086")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetMianTuan, getLang("105086")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetJiDan, getLang("105086")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnMake, getLang("4249714")) 
		
	createItem(tostring(MCView_ToolId_XianLiao), self.ui.m_iconSpNode1, self.ui.m_iconNumLabel1)
	createItem(tostring(MCView_ToolId_MianTuan), self.ui.m_iconSpNode2, self.ui.m_iconNumLabel2)
	createItem(tostring(MCView_ToolId_JiDan), self.ui.m_iconSpNode3, self.ui.m_iconNumLabel3)
	return true
end

function MoonCakeView:updateView()
	self.ui.m_tipsLbl:setString(getLang("4249713", tostring(self.CakeController.canMakeCakeTimesLeft))) 
	self:setReward(self.CakeController.rewardId)
	self.ui.m_iconNumLabel1:setString("X"..getItemCount((MCView_ToolId_XianLiao)))
	self.ui.m_iconNumLabel2:setString("X"..getItemCount((MCView_ToolId_MianTuan)))
	self.ui.m_iconNumLabel3:setString("X"..getItemCount((MCView_ToolId_JiDan)))
end 

function MoonCakeView:onEnter()
 	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then 
			rewardId = ref:getCString() 
		end
		if self.m_requestedRewardId and self.m_requestedRewardId ~= "" and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.updateView, "mooncake.data")
    registerScriptObserver(self, self.updateView, "mooncake.makecake")
    registerScriptObserver(self, self.onReqHelpMakeMoonCake, "ItemGetMethodView.MidAutDay.ReqHelp")
    self.CakeController:reqMainData()
end

function MoonCakeView:onExit()
    unregisterScriptObserver(self, "mooncake.data")
    unregisterScriptObserver(self, "mooncake.makecake")
    unregisterScriptObserver(self, "ItemGetMethodView.MidAutDay.ReqHelp")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function MoonCakeView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function MoonCakeView:onTouchEnded(x, y)
	
end

function MoonCakeView:onReqHelpMakeMoonCake()
	self.CakeController:reqHelpMakeMoonCake(self.curReqGoodsId)
end

function MoonCakeView:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", rewardId)
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function MoonCakeView:showMakingAni(toolIndex)
	local tblItemIds = {MCView_ToolId_JiDan, MCView_ToolId_MianTuan, MCView_ToolId_XianLiao}
	local tblPostions = {{-150, -200}, {0, -230.0}, {150, -200}}
	local itemId = tblItemIds[toolIndex]
	local toX = self.ui.m_nodeCakePic:getPositionX() + 10
	local toY = self.ui.m_nodeCakePic:getPositionY() - 60
    local angle = 0
	local beziercofig = {}
	beziercofig[1] = cc.p(toX,toY)
    beziercofig[2] = cc.p(toX,toY)
    local useTime = 0.5
    beziercofig[3] = cc.p(toX, toY)
    local forward = cc.BezierTo:create(useTime, beziercofig)
    forward = tolua.cast(forward, "cc.ActionInterval")
    local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.01))
    local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
    local spawn = cc.Spawn:create(s1,s2)
    local aniNode = CCNode:create()
    self:addChild(aniNode)
    aniNode:setPosition(tblPostions[toolIndex][1],tblPostions[toolIndex][2])
	iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "icon") .. ".png"
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    aniNode:addChild(iconSpr)
    local action = cc.Sequence:create(spawn, cc.Hide:create())
    aniNode:runAction(action)
end

function MoonCakeView:onClickMake()
	if not self.CakeController:isCanMakeMoonCake() then 
		LuaController:flyHint("", "", getLang("4249723"))
		return
	elseif getItemCount((MCView_ToolId_MianTuan)) == 0 
		or getItemCount((MCView_ToolId_XianLiao)) == 0 
		or getItemCount((MCView_ToolId_JiDan)) == 0 then
		LuaController:flyHint("", "", getLang("4249722"))
		return
	end
	self:showMakingAni(1)
	self:showMakingAni(2)
	self:showMakingAni(3)
	self.CakeController:reqMakeCake()
end

function MoonCakeView:showItemGetView( itemId )
	dump(itemId, "showItemGetView+++")
	self.curReqGoodsId = itemId
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end 

function MoonCakeView:onGetXianLiaoBtnClick()
	self:showItemGetView(MCView_ToolId_XianLiao)
end

function MoonCakeView:onGetJiDanBtnClick()
	self:showItemGetView(MCView_ToolId_JiDan)
end

function MoonCakeView:onGetMianTuanBtnClick()
	self:showItemGetView(MCView_ToolId_MianTuan)
end

function MoonCakeView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

return MoonCakeView





