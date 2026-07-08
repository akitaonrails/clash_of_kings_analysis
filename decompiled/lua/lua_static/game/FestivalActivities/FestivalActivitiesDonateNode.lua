local FestivalActivitiesDonateNode = class("FestivalActivitiesDonateNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDonateNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesDonateNode_v2_ui"
end
function FestivalActivitiesDonateNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:reqData()
end

function FestivalActivitiesDonateNode:create(actId, ccb_ui)
	local node = FestivalActivitiesDonateNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesDonateNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesDonateNode:initBase()
	self.donateCtl = require("game.FestivalActivities.FestivalActivitiesDonateController").getInstance()
	self.monsterCtl = require("game.FestivalActivities.FestivalActivitiesMonsterController").getInstance()

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(true)

	self.actIdExt = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	self.actIdNext = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")

	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self:changeBg()

	for i = 1, 3 do
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnDonate" .. i], getLang("114045")) -- 114045=获取
	end
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_donateAllBtn, getLang("110209")) -- 110209=全部捐献
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_viewResultsBtn, getLang("4249932")) -- 4249932=查看奖品

	-- 粒子特效
	local tblParticle = {
		{"shengdan_xuanwo_1", 0, 0},
		{"shengdan_lizi", 0, 0},
	}
	for _, v in pairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_particleNode:addChild(particle)
		end
	end

	self.m_listView = cc.ScrollView:create()
	self.m_listView:setViewSize(self.ui.m_donationDescList:getContentSize())
	self.m_listView:ignoreAnchorPointForPosition(true)
	self.m_listView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_listView:setClippingToBounds(true)
	self.m_listView:setBounceable(true)
	self.ui.m_donationDescList:addChild(self.m_listView)

	self.m_donationDescTxt = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(self.ui.m_donationDescList:getContentSize().width, 0))
	self.m_donationDescTxt:setColor(cc.c3b(184, 172, 132))
	self.m_listView:addChild(self.m_donationDescTxt)

	self.ui.m_donationDescNode:setVisible(false)

	self:updateUI()
	self:updateUIExt()
end

function FestivalActivitiesDonateNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesDonateNode:reqData()
	self.donateCtl:reqData(self.actId)
	self.monsterCtl:reqData(self.actIdExt)
end

function FestivalActivitiesDonateNode:onEnter()
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
			self.monsterCtl:reqData(self.actIdExt)
		elseif tbl.activityId == self.actIdExt then
			self:updateUIExt()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	local function callback2(dict)
		if dict then
			local tbl = dictToLuaTable(dict)
			local tblData = {}
			tblData[1] = {itemId = tbl.itemId, itemNum = tonumber(tbl.num)}
			self.donateCtl:reqDonate(self.actId, tblData)
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "Msg.NaiYouNumSelect.Finished")
end

function FestivalActivitiesDonateNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Msg.NaiYouNumSelect.Finished")
end

function FestivalActivitiesDonateNode:onTouchBegan(x, y)
	if self.ui.m_donationDescNode:isVisible() and not isTouchInside(self.ui.m_donationDescNode, x, y) then
		self.startTouchPt = cc.p(x, y)
		return true
	else
		return false
	end
end

function FestivalActivitiesDonateNode:onTouchEnded(x, y)
	if self.ui.m_donationDescNode:isVisible() and not isTouchInside(self.ui.m_donationDescNode, self.startTouchPt.x, self.startTouchPt.y) then
		self.ui.m_donationDescNode:setVisible(false)
	end
end

local function getItemCount(itemId)
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
	if tinfo then
		return tinfo:call("getCNT")
	end
	return 0
end

function FestivalActivitiesDonateNode:updateUI()
	local data = self.donateCtl:getData(self.actId)

	local donateItemTbl = {}
	if data then
		donateItemTbl = data.donateItemTbl
	end
	local itemPicCreated = true
	for i = 1, 3 do
		local itemId = ""
		if i <= #donateItemTbl then
			itemId = donateItemTbl[i]
		end
		local count = getItemCount(itemId)
		local btnTxt = count > 0 and getLang("250057") or getLang("114045") -- 250057=捐献 114045=获取
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnDonate" .. i], btnTxt)
		if self.m_itemPicCreated then
			self.ui["m_iconNumLabel" .. i]:setString(tostring(count))
		else
			self.ui["m_iconSpNode" .. i]:removeAllChildren()
			if itemId ~= "" then
				local tbl = {itemId = itemId, type = 0, num = count}
				LibaoCommonFunc.createItemInfoShow(tbl, self.ui["m_iconSpNode" .. i], 80, nil, self.ui["m_iconNumLabel" .. i], nil, true)
				local bg = self.ui["m_iconSpNode" .. i]:getChildByTag(100)
				if bg then
					bg:setVisible(false)
				end
			else
				itemPicCreated = false
			end
			self.ui["m_iconNumLabel" .. i]:setString(tostring(count))
		end
	end
	self.m_itemPicCreated = itemPicCreated

	self.ui.m_donationCount:setString("")
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_donationCountPic, true)
	self.m_donationDescTxt:setString("")
	if data then
		self.ui.m_donationCount:setString(getLang("4249931", data.userDonateScore .. "/" .. data.targetScore)) -- 4249931=我的装饰度：{0}
		if data.userDonateScore >= data.targetScore then
			CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_donationCountPic, false)
			self.m_donationDescTxt:setString(getLang("4249933")) -- 4249933=圣诞幸运儿抽奖资格（已激活）\n激活后可在12月25日幸运儿活动中有机会获奖
		else
			self.m_donationDescTxt:setString(getLang("4249934")) -- 4249934=圣诞幸运儿抽奖资格（未激活）\n激活后可在12月25日幸运儿活动中有机会获奖
		end
	end
	self.m_listView:setContentSize(self.m_donationDescTxt:getContentSize())
	self.m_listView:setContentOffset(cc.p(0, self.ui.m_donationDescList:getContentSize().height - self.m_donationDescTxt:getContentSize().height))
end

function FestivalActivitiesDonateNode:updateUIExt()
	local data = self.monsterCtl:getData(self.actIdExt)
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data)
		if view then
			self.ui.m_nodeProgress:removeAllChildren()
			self.ui.m_nodeProgress:addChild(view)
		end
	end
end

function FestivalActivitiesDonateNode:onDonate(index)
	local function showItemGetView(itemId)
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
	end
	local data = self.donateCtl:getData(self.actId)
	local donateItemTbl = {}
	if data then
		donateItemTbl = data.donateItemTbl
	end
	local totalCount = 0
	local tblTotalData = {}
	for i = 1, 3 do
		if i <= #donateItemTbl then
			local itemId = donateItemTbl[i]
			local count = getItemCount(itemId)
			if index == i then
				if count < 1 then
					showItemGetView(itemId)
				elseif count == 1 then
					local tblData = {}
					tblData[1] = {itemId = itemId, itemNum = count}
					self.donateCtl:reqDonate(self.actId, tblData)
				else
					local dict = CCDictionary:create()
					dict:setObject(CCString:create("ToolNumSelectView"), "name")
					dict:setObject(CCString:create(tostring(itemId)), "itemId")
					dict:setObject(CCString:create("31"), "opFrom")
					dict:setObject(CCString:create(""), "targetId")
					LuaController:call("openPopViewInLua", dict)
					self.curDonateIndex = index
				end
				return
			elseif count >= 1 then
				totalCount = totalCount + count
				tblTotalData[#tblTotalData + 1] = {itemId = itemId, itemNum = count}
			end
		end
	end
	if index == 0 then
		if totalCount < 1 then
			if 1 <= #donateItemTbl then
				showItemGetView(donateItemTbl[1])
			end
		else
			self.donateCtl:reqDonate(self.actId, tblTotalData)
		end
	end
end

function FestivalActivitiesDonateNode:onDonate1Click()
	self:onDonate(1)
end

function FestivalActivitiesDonateNode:onDonate2Click()
	self:onDonate(2)
end

function FestivalActivitiesDonateNode:onDonate3Click()
	self:onDonate(3)
end

function FestivalActivitiesDonateNode:onClickDonationCount()
	self.ui.m_donationDescNode:setVisible(not self.ui.m_donationDescNode:isVisible())
end

function FestivalActivitiesDonateNode:onClickDonateAll()
	self:onDonate(0)
end

function FestivalActivitiesDonateNode:onClickViewResults()
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(self.actIdNext), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_OPEN_ACTIVIY", dict)
end

return FestivalActivitiesDonateNode