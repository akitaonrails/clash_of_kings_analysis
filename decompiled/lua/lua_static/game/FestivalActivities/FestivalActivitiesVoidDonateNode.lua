local FestivalActivitiesVoidDonateNode = class("FestivalActivitiesVoidDonateNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesVoidDonateNode_ui"

function FestivalActivitiesVoidDonateNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.isMax = false
	self.actId = actId
	self:initBase()
	self:reqData()
end

function FestivalActivitiesVoidDonateNode:create(actId, ccb_ui)
	local node = FestivalActivitiesVoidDonateNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesVoidDonateNode:initNode()
	dump("override me")
	return true
end

function FestivalActivitiesVoidDonateNode:initBase()
	self.donateCtl = require("game.FestivalActivities.FestivalActivitiesDonateController").getInstance()

	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self:changeBg()

	for i = 1, 3 do
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnDonate" .. i], getLang("114045")) -- 114045=获取
	end
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_donateAllBtn, getLang("110209")) -- 110209=全部捐献
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_viewResultsBtn, getLang("4249932")) -- 4249932=查看奖品
	self.ui.m_titleLabel:setString(getLang("500104"))
	self.ui.m_descLabel:setString(getLang("500111"))
end

function FestivalActivitiesVoidDonateNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
        self.ui.m_bgNode:removeAllChildren()
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesVoidDonateNode:reqData()
	self.donateCtl:reqData(self.actId)
end

function FestivalActivitiesVoidDonateNode:onEnter()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))

	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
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

function FestivalActivitiesVoidDonateNode:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "Msg.NaiYouNumSelect.Finished")
end

function FestivalActivitiesVoidDonateNode:onEnterFrame(dt)
    if self.m_endTime then
		local now = getTimeStamp() * 1000
		if now > self.m_endTime then
			self.m_endTime = now
		end
		
		local leftTime = self.m_endTime - now
		if leftTime <= 0 then
			self.ui.m_donateNode:setVisible(false)
			self.ui.m_nodeProgress:setVisible(false)
			self.ui.m_gotoBtn:setVisible(true)
			self.ui.m_timeNode:setVisible(false)
			self.m_endTime = nil
		else
			self.ui.m_donateTime:setString(getLang("500107", format_time((leftTime)/1000)))
		end
	end
end

local function getItemCount(itemId)
	local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
	if tinfo then
		return tinfo:call("getCNT")
	end
	return 0
end

function FestivalActivitiesVoidDonateNode:updateUI()
	local data = self.donateCtl:getData(self.actId)
	local donateItemTbl = {}
	if data.donateData then
		local donateItem = tostring(data.donateData.donateItemsId)
		local tbl = string.split(donateItem, "|")
		for _, v in pairs(tbl) do
			donateItemTbl[#donateItemTbl + 1] = v
		end
		self.m_endTime = atoi(data.donateData.donateEndTime)
		self:onEnterFrame(0)
	end
	local itemPicCreated = true
	for i = 1, 3 do
		local itemId = ""
		if i <= #donateItemTbl then
			itemId = string.split(donateItemTbl[i],";")[1]
		end
		local count = getItemCount(itemId)
		local btnTxt = count > 0 and getLang("250057") or getLang("114045") -- 250057=捐献 114045=获取
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnDonate" .. i], btnTxt)
		if self.m_itemPicCreated then
			self.ui["m_iconNumLabel" .. i]:setString(tostring(count))
			self.ui["m_donateValue" .. i]:setString("+"..string.split(donateItemTbl[i],";")[2])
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
			self.ui["m_donateValue" .. i]:setString("+"..string.split(donateItemTbl[i],";")[2])
		end
	end
	self.m_itemPicCreated = itemPicCreated
	if data.levelData then
		local exp = atoi(data.levelData.exp)
		local maxExp = atoi(data.levelData.maxExp)
		self.ui.m_progressBar:setScaleX(exp/maxExp)
		self.ui.m_proLabel:setString(exp .. "/" .. maxExp)
		if exp == maxExp then
			self.ui.m_proLabel:setString("MAX")
			self.isMax = true
		end
		self.ui.m_infoLabel4:setString(getLang("500105"))
		self.ui.m_infoLabel5:setString(getLang("500106", data.levelData.level))
		if self.level and self.level < atoi(data.levelData.level) then
			self:showLabelAni()
		end
		self.level = atoi(data.levelData.level)
		local buffList = string.split(data.levelData.buff, "|")
		local buffDialog = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4"), "|")
		for i=1, #buffList do
			for k, v in pairs(buffDialog) do
				if string.split(v, ";")[1] == string.split(buffList[i], ";")[1] then
					self.ui["m_infoLabel"..i]:setString(getLang(string.split(v, ";")[2], string.split(buffList[i], ";")[2]))
				end
			end
		end
	end
	if data.critNum and data.critNum > 1 and self.isMax == false then
		self:showCritNum(data.critNum)
	end
end

function FestivalActivitiesVoidDonateNode:showCritNum(num)
	local numStr = "x" .. num
	local critSpr = cc.LabelBMFont:create(numStr, "pve_fnt_boss.fnt")
	if critSpr then
		self.ui.m_critNode:addChild(critSpr)
		local function func()
			critSpr:removeFromParent()
		end
		local action = cc.Sequence:create(cc.Spawn:create(cc.FadeIn:create(0.2), cc.ScaleTo:create(0.2, 2)), 
		cc.DelayTime:create(0.25), cc.Spawn:create(cc.FadeOut:create(0.2), cc.ScaleTo:create(0.2, 1)), cc.CallFunc:create(func))
		critSpr:runAction(action)
	end
end

function FestivalActivitiesVoidDonateNode:showFlyAni(index)
	local aniNode = cc.Node:create()
	self.ui.m_mainNode:addChild(aniNode)
	local fromPos = self.ui.m_mainNode:convertToNodeSpace(self.ui["m_btnDonate"..index]:convertToWorldSpace(cc.p(0,0)))
	local toPos = self.ui.m_mainNode:convertToNodeSpace(self.ui.m_nodeProgress:convertToWorldSpace(cc.p(0,0)))
	local moveto = cc.MoveTo:create(0.3, toPos)
	aniNode:setPosition(fromPos)
	local params = {}
	params.tblParticles = {"sp_expF_1","sp_expF_3"}
	params.isCreateNewParNode = true
	local newParNode = createParticles(params)
	aniNode:addChild(newParNode)
	local function func()
		aniNode:removeFromParent()
	end
	local action = cc.Sequence:create(moveto, cc.DelayTime:create(0.2), cc.ScaleTo:create(0.3, 0), cc.CallFunc:create(func))
	aniNode:runAction(action)
end

function FestivalActivitiesVoidDonateNode:showLabelAni()
	for i=1,4 do
		local function callback()
			local params = {}
			params.parNode = self.ui["m_parNode"..i]
			params.isClearBeforeAdd = true
			params.tblParticles = {"sp_Extraction_5.plist"}
			createParticlesNode(params)
		end
		local sequence = cc.Sequence:create(cc.DelayTime:create(0.1), cc.CallFunc:create(callback))
		self.ui["m_parNode"..i]:runAction(sequence)
	end
end

function FestivalActivitiesVoidDonateNode:onDonate(index)
	local function showItemGetView(itemId)
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
	end
	local data = self.donateCtl:getData(self.actId)
	local donateItemTbl = {}
	if data.donateData then
		local donateItem = tostring(data.donateData.donateItemsId)
		local tbl = string.split(donateItem, "|")
		for _, v in pairs(tbl) do
			donateItemTbl[#donateItemTbl + 1] = v
		end
	end
	local totalCount = 0
	local tblTotalData = {}
	for i = 1, 3 do
		if i <= #donateItemTbl then
			local itemId = string.split(donateItemTbl[i], ";")[1]
			local count = getItemCount(itemId)
			if index == i then
				if count < 1 then
					showItemGetView(itemId)
				else
					local tblData = {}
					tblData[1] = {itemId = itemId, itemNum = 1}
					self.donateCtl:reqDonate(self.actId, tblData)
					if not self.isMax then
						self:showFlyAni(index)
					end
					break
				end
			end
		end
	end
end

function FestivalActivitiesVoidDonateNode:onDonate1Click()
	self:onDonate(1)
end

function FestivalActivitiesVoidDonateNode:onDonate2Click()
	self:onDonate(2)
end

function FestivalActivitiesVoidDonateNode:onDonate3Click()
	self:onDonate(3)
end

function FestivalActivitiesVoidDonateNode:onClickDesc()
    local detailView = Drequire("game.activity.KingdomWar.KingdomWarDonateInfoView"):create()
	if detailView then
		PopupViewController:addPopupView(detailView)
	end
end

function FestivalActivitiesVoidDonateNode:onClickGoto()
	PopupViewController:call("removeAllPopupView")
	ActivityController.getInstance():call("shouActUIById", CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6"))
end

return FestivalActivitiesVoidDonateNode
