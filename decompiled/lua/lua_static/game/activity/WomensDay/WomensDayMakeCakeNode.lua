local WomensDayMakeCakeNode = class("WomensDayMakeCakeNode", cc.Node)

local default_ccb_ui = "game.activity.WomensDay.WomensDayMakeCakeNode_ui"

local function createItem( strItemId, iconNode, numLable, itemCountIn )
	local itemCount = getToolCount(strItemId)
	local tbl = {itemId = strItemId, type = 0, num = itemCountIn or itemCount}
    iconNode:removeAllChildren()
    LibaoCommonFunc.createItemInfoShow(tbl, iconNode, 65, nil, numLable, nil,true)
    local bg = iconNode:getChildByTag(100)
    if bg then 
    	bg:setVisible(false)
    end
end

function WomensDayMakeCakeNode:ctor(actId, ccb_ui)
	dump(ccb_ui, "WomensDayMakeCakeNode:ctor+++")
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId or actId_MakeDumplings
	self:initBase()
end

function WomensDayMakeCakeNode:create(actId, ccb_ui)
	local node = WomensDayMakeCakeNode.new(actId, ccb_ui)
	if node:initNode() then 
		return node 
	end
end

function WomensDayMakeCakeNode:initNode( )
	dump("override me")
	return true
end

function WomensDayMakeCakeNode:initBase()
	dump(self.actId,"WomensDayMakeCakeNode:initBase+++")
	self.MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()
	self.MakeController.actId = self.actId
	self:changeBg()
end

function WomensDayMakeCakeNode:makeTools2()
	local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	MyPrint("makeTools+++2", self.actId, tools)
	if tools then
		local data = self.MakeController:getData(self.actId)
		local tblTools = string.split(tools, ";")
		for k,v in pairs(tblTools) do
			local iconNode = self.ui["m_iconSpNode"..(10*k+k)]
			local labelNode = self.ui["m_iconNumLabel"..(10*k+k)]
			iconNode:removeAllChildren()
			createItem(v, iconNode, labelNode, data.tblDonated[v])
		end
	end
end

function WomensDayMakeCakeNode:makeTools()
	local tools = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	MyPrint("makeTools+++", self.actId, tools)
	if tools then
		local tblTools = string.split(tools, ";")
		self.tblTools = tblTools
		for k,v in pairs(tblTools) do
			local btn = self.ui["m_btnTool"..k]
			local name = CCCommonUtilsForLua:call("getPropByIdGroup","goods", v, "name")
			CCCommonUtilsForLua:setButtonTitle(btn, getLang(name)) 
			local iconNode = self.ui["m_iconSpNode"..k]
			local labelNode = self.ui["m_iconNumLabel"..k]
			iconNode:removeAllChildren()
			createItem(v, iconNode, labelNode)
		end
	end
end

function WomensDayMakeCakeNode:changeBg()
	local bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")..".png"
	local sprPic = CCLoadSprite:call("createScale9Sprite", bgPic)
    dump(bgPic,"makexxxPic+++")
	if sprPic then 
    	sprPic:setAnchorPoint(cc.p(0.5, 1))
    	self.ui.m_nodeCakePic:addChild(sprPic)
	end
end

function WomensDayMakeCakeNode:updateRedPt()
	local data = self.MakeController:getData(self.actId)
	local needRedPt = (data.cakeCntWhenCheck~=nil and data.cakeCntWhenCheck < data.totalCakeCnt) or (data.cakeCntWhenCheck == nil)
	data.cakeCntWhenCheck = data.cakeCntWhenCheck~=nil and data.cakeCntWhenCheck > data.totalCakeCnt and data.totalCakeCnt or data.cakeCntWhenCheck
	self.ui.m_sprRedPoint:setVisible(needRedPt)
end

function WomensDayMakeCakeNode:updatePro()
	local data = self.MakeController:getData(self.actId)
	self.ui.m_pLabelPro:setString(data.curPro.."/"..data.maxPro)
	local pro = data.curPro/data.maxPro
	if pro > 1 then 
		pro = 1
	end
	self.ui.m_levelBar:setScaleX(pro)
end

function WomensDayMakeCakeNode:updateTime()
	local data = self.MakeController:getData(self.actId)
	local lastTime = data.tasteChangeEndTime
    if lastTime > 0 then
    	data.tasteChangeEndTime = data.tasteChangeEndTime - 1
        self.ui.m_labelTime:setString(getLang("500003")..format_time(lastTime))
    else
       self.ui.m_labelTime:setString(getLang("500003").."00:00:00")
       if not self.hasReqNextEndTime then 
       		self.hasReqNextEndTime = true
       		self.MakeController:reqNextEndTime()
       end
    end
end

function WomensDayMakeCakeNode:changeTip(tip)
	dump(tip,"changeTip+++")
	if not tip then 
		tip = self.MakeController:getRandomTip(self.actId)
	end
	dump(tip,"changeTip+++2")
    self.ui.m_nodeTalk:setVisible(true)
	self.ui.m_talkTip:setString(getLang(tip))
	--适配气泡
	local current_width = self.ui.m_talkTip:getContentSize().width
	if current_width > 380 then
		self.ui.m_talkTip:setDimensions(380,0)
		current_width = 380
	end
	self.ui.m_talkQiPaoSpr:setPreferredSize(cc.size(current_width+30, 64))
	self.ui.m_talkTip:stopAllActions()
	local function laFunc()
        self.ui.m_nodeTalk:setVisible(false)
    end
    local funcall1= cc.CallFunc:create(laFunc)
	self.ui.m_talkTip:runAction(cc.Sequence:create(cc.DelayTime:create(3.0), funcall1))
end

function WomensDayMakeCakeNode:setRandomTipTimer(bStart)
	if self.m_entryId2 then 
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId2)
    	self.m_entryId2 = nil
    end
    if bStart then
		self.m_entryId2 = self:getScheduler():scheduleScriptFunc(function(dt) self:changeTip(nil) end, 10, false)
	    self:changeTip(nil)
	end
end

function WomensDayMakeCakeNode:setUpdateTimeTimer(bStart)
	if self.m_entryId then 
    	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    	self.m_entryId = nil
    end
    if bStart then
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	    self:updateTime(0)
	end
end

function WomensDayMakeCakeNode:updateView()
	dump(self.MakeController,"WomensDayMakeCakeNode:updateView+++1",10)
	self:makeTools()
	self:makeTools2()
	self:updatePro()
	self:updateRedPt()
	self:setUpdateTimeTimer(true)
	self:showCakeAni()
	if not self.isRandomTimeInit then 
		self.isRandomTimeInit = true
		self:setRandomTipTimer(true)
	end
end

--使用一次制作蛋糕后刷新
function WomensDayMakeCakeNode:updateDonateInfo()
	self:makeTools()
	self:makeTools2()
	self:updatePro()
	self:updateRedPt()
	self:showCakeAni()
	if not self.isRandomTimeInit then 
		self.isRandomTimeInit = true
		self:setRandomTipTimer(true)
	end
end

function WomensDayMakeCakeNode:onBtnStoreClick()
	dump("onBtnStoreClick+++")
	if self.storeView then 
		dump("has view storeView+++")
		return
	end
	local data = self.MakeController:getData(self.actId)
	data.cakeCntWhenCheck = data.totalCakeCnt
	self:updateRedPt()
	self.storeView = Drequire("game.activity.WomensDay.WomensDayCakeStoreView"):create(self)
	self.ui.m_nodeTop:addChild(self.storeView)
	local size = self.storeView:getContentSize()
	self.storeView:setPosition(-size.width/2, -size.height)
end

function WomensDayMakeCakeNode:onBtnRewardsClick()
	dump("onBtnRewardsClick+++")
	if self.rwdView then 
		dump("has view rwdView+++")
		return
	end
	self.rwdView = Drequire("game.activity.WomensDay.WomensDayRwdDisplayView"):create(self)
	self.ui.m_nodeTop:addChild(self.rwdView)
	local size = self.rwdView:getContentSize()
	self.rwdView:setPosition(-size.width/2, -size.height)
end

function WomensDayMakeCakeNode:onEnter()
	dump("WomensDayMakeCakeNode:onEnter+++")
    registerScriptObserver(self, self.updateDonateInfo, self.MakeController.DonateItemMsg)
    registerScriptObserver(self, self.updateView, self.MakeController.MakeXXXMainDataMsg)
	registerScriptObserver(self, self.onFestivalActMainCellTouched, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
    self.MakeController:reqData(self.actId)
end

function WomensDayMakeCakeNode:onExit()
	dump("WomensDayMakeCakeNode:onExit+++")
    unregisterScriptObserver(self, self.MakeController.DonateItemMsg)
    unregisterScriptObserver(self, self.MakeController.MakeXXXMainDataMsg)
    unregisterScriptObserver(self, MSG_FESTIVAL_ACTIVITIES_CELL_TOUCHED)
	self:setUpdateTimeTimer(false)
	self:setRandomTipTimer(false)
	self.isRandomTimeInit = false
	self:onFestivalActMainCellTouched()
end

function WomensDayMakeCakeNode:onFestivalActMainCellTouched()
	dump("WomensDayMakeCakeNode:onFestivalActMainCellTouched+++")
	if self.storeView then 
		dump("del storeView+++")
		self.storeView:setVisible(false)
		self.storeView:removeFromParent()
		self.storeView = nil
	end
	if self.rwdView then 
		dump("del rwdView+++")
		self.rwdView:setVisible(false)
		self.rwdView:removeFromParent()
		self.rwdView = nil
	end
end

function WomensDayMakeCakeNode:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function WomensDayMakeCakeNode:onTouchEnded(x, y)
	
end

function WomensDayMakeCakeNode:onReqHelpMakexxx()
	self.MakeController:reqHelpMakexxx({goodsId=self.curReqGoodsId, dialog1="110246",dialog2="4249993"})
end

function WomensDayMakeCakeNode:showDonateAni(toolIndex)
	local data = self.MakeController:getData(self.actId)
	local itemId = data.tblAllTools[toolIndex]
 	local toNode = self.ui["m_iconSpNode"..(10*toolIndex+toolIndex)]
    local toPos = self.ui.m_nodeAni:convertToNodeSpace(toNode:convertToWorldSpace(cc.p(0,0)))
 	local fromNode = self.ui["m_iconSpNode"..toolIndex]
    local fromPos = self.ui.m_nodeAni:convertToNodeSpace(fromNode:convertToWorldSpace(cc.p(0,0)))
    local aniNode = CCNode:create()
    self.ui.m_nodeAni:addChild(aniNode)
    aniNode:setPosition(fromPos)
    dump(fromPos,"fromPos+++")
    dump(toPos,"toPos+++")
    local iconName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "icon") .. ".png"
    MyPrint("toolIndex, itemId, iconName+++",toolIndex, itemId, iconName)
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    aniNode:addChild(iconSpr)
    local s1 = cc.MoveTo:create(0.3, toPos)
    local s2 = cc.RotateTo:create(0.3, 720)
    local spawn = cc.Spawn:create(s1,s2)
    local action = cc.Sequence:create(spawn, cc.Hide:create())
    aniNode:runAction(action)
end

function WomensDayMakeCakeNode:showCakeAni()
	local data = self.MakeController:getData(self.actId)
	if not data.hasGotCake then 
		return
	end
	local function laFunc()
		local data = self.MakeController:getData(self.actId)
   		createTableFlyReward(data.rewardArray)
    end
	data.hasGotCake = false
 	local toNode = self.ui.m_sprCakeStore
    local toPos = self.ui.m_nodeAni:convertToNodeSpace(toNode:convertToWorldSpace(cc.p(0,0)))
 	local fromNode = self.ui.m_sprSamllCake
    local fromPos = self.ui.m_nodeAni:convertToNodeSpace(fromNode:convertToWorldSpace(cc.p(0,0)))
    local aniNode = CCNode:create()
    self.ui.m_nodeAni:addChild(aniNode)
    aniNode:setPosition(fromPos)
    local iconName = "pic_smallcake.png"
    local iconSpr = CCLoadSprite:call("createSprite", iconName)
    aniNode:addChild(iconSpr)
    local s1 = cc.MoveTo:create(0.3, toPos)
    local s2 = cc.RotateTo:create(0.3, 720)
    local spawn = cc.Spawn:create(s1,s2)
    local action = cc.Sequence:create(spawn, cc.Hide:create(), cc.CallFunc:create(laFunc))
    aniNode:runAction(action)
end

function WomensDayMakeCakeNode:showItemGetView( itemId )
	dump(itemId, "showItemGetView+++163")
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
end 

function WomensDayMakeCakeNode:donateItem( itemIndex )
	local data = self.MakeController:getData(self.actId)
	local itemId = data.tblAllTools[itemIndex]
	if getToolCount(itemId) <= 0 then 
		self:showItemGetView(itemId)
		return false
	end
	self:changeTip(self.MakeController:getDonateTip(self.actId, itemId))
	self.MakeController:reqDonateItem(self.actId, itemId)
	return true
end

function WomensDayMakeCakeNode:onGetTool1BtnClick()
	if self:donateItem(1) then
		self:showDonateAni(1)
	end
end

function WomensDayMakeCakeNode:onGetTool2BtnClick()
	if self:donateItem(2) then
		self:showDonateAni(2)
	end
end

function WomensDayMakeCakeNode:onGetTool3BtnClick()
	if self:donateItem(3) then
		self:showDonateAni(3)
	end
end

function WomensDayMakeCakeNode:onClickClose()
    PopupViewController:call("removePopupView", self)
end

return WomensDayMakeCakeNode