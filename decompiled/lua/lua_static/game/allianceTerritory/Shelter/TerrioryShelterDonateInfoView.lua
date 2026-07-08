-- 联盟庇护所捐兵详情界面
local TerrioryShelterDonateInfoView = class("TerrioryShelterDonateInfoView",
	function()
		return PopupBaseView:create()
	end
)
TerrioryShelterDonateInfoView.__index = TerrioryShelterDonateInfoView

function TerrioryShelterDonateInfoView:create(params)
	local view = TerrioryShelterDonateInfoView.new()
	Drequire("game.allianceTerritory.Shelter.TerrioryShelterDonateInfoView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function TerrioryShelterDonateInfoView:initView(params)
	self.atCtrl = require("game.allianceTerritory.AllianceTerritoryController").getInstance()
	self.m_dataTbl = {}
	self.m_params = params
	self.defDetail = {}
	self.preDetail = {}
	self:sendCmdGetData()
	return true
end

function TerrioryShelterDonateInfoView:sendCmdGetData()
	self.atCtrl:getShelterDetailInfo(WorldCityType.tile_shelter)
end

function TerrioryShelterDonateInfoView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgTerritoryShelterDetailCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgTerritoryShelterDonateSoldierCommand")
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function TerrioryShelterDonateInfoView:onExit()
	unregisterScriptObserver(self, "MsgTerritoryShelterDetailCommand")
	unregisterScriptObserver(self, "MsgTerritoryShelterDonateSoldierCommand")
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function TerrioryShelterDonateInfoView:updateView(params)
	local tbl = dictToLuaTable(params)
	self.m_dataTbl = tbl
	self.ui.m_donateBtn:setEnabled(true)
	-- dump(tbl, "TerrioryShelterDonateInfoView:updateView", 10)
	self.ui.m_lblOfficerName:setString(getLang("110026") .. ":" .. getLang("115632"))
	self.ui.m_nodeAddOfficer:setVisible(table.isNilOrEmpty(tbl.officer))
	self.ui.m_nodeNowOfficer:setVisible(not table.isNilOrEmpty(tbl.officer))
	if tbl.officer then
		self.ui.m_lblNowOfficerDes2:setString(tbl.officer.name or "")
		self.ui.m_picNode:removeAllChildren()
		if tbl.officer.pic then
			local picName = tbl.officer.pic .. ".png"
			local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
			CCCommonUtilsForLua:setSpriteMaxSize(pic, 60)
			self.ui.m_picNode:addChild(pic)

			local picVer = atoi(tbl.officer.picVer)
			local uid = tbl.officer.uid
			if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
				self.m_headImgNode = HFHeadImgNode:call("create")
				self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 60, true)
			end
		end
		self:addRuleContent()
		self.ui.m_layerNowOfficerDes4:setVisible(tbl.officer.effect == "0")
	end

	self.ui.m_lblBuildInfo1:setString(getLang("624834", tbl.curSoldier.power or "0"))
	local strInfo2 = string.format("%s/%s", tbl.curSoldier.total or "0", tbl.curSoldier.max or "0")
	self.ui.m_lblBuildInfo2:setString(getLang("624836", strInfo2))
	self.ui.m_lblBuildInfo3:setString(getLang("624835", tbl.preSoldier.total or "0"))
	self.ui.m_lblBuildInfo4:setString(getLang("624837", CC_SECTOA(0)))
	self.m_nextSupplyTime = atoi(tbl.nextSupplyTime)
	self.m_timeToReset = atoi(tbl.timeToReset)
	local now = WorldController:call("getInstance"):call("getTime")
	local leftDay = (self.m_timeToReset+500-now/1000)/(3600*24)
	self.ui.m_lblDonateDes3:setString(getLang("624841", math.floor(leftDay)))
	self:updateTime(1)
	
	self.ui.m_lblProcessLv:setString(tbl.myDonateLevel or "0")
	local myDonateScore = tonumber(tbl.myDonateScore) or 0
	local maxDonateScore = tonumber(tbl.maxDonateScore) or 1
	self.ui.m_lblNowProcess:setString(myDonateScore .. "/" .. maxDonateScore)
	self.ui.m_progressNow:setScaleX(math.min(1, myDonateScore/maxDonateScore))

	self.m_buffData = tbl.effectArray or {}
	for k, v in ipairs(self.m_buffData) do
		v.nowLv = atoi(tbl.myDonateLevel)
	end
	self.ui:setTableViewDataSource("m_listTableView", self.m_buffData)

	self.defDetail = tbl.defDetail or {}
	self.preDetail = tbl.preDetail or {}
end

function TerrioryShelterDonateInfoView:addRuleContent()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerNowOfficerDes4:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerNowOfficerDes4:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(getLang("624950"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(223, 41, 44))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function TerrioryShelterDonateInfoView:updateTime(t)
	local now = WorldController:call("getInstance"):call("getTime")
	local leftTime = atoi(self.m_nextSupplyTime) - now
	if self.m_nextSupplyTime and atoi(self.m_nextSupplyTime) > now then
		self.ui.m_lblBuildInfo4:setString(getLang("624837", CC_SECTOA(leftTime/1000)))
	else
		self.ui.m_lblBuildInfo4:setString(getLang("624837", CC_SECTOA(0)))
		if leftTime > -1500 and leftTime < 0 then
			self:sendCmdGetData()
		end
	end
end

function TerrioryShelterDonateInfoView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function TerrioryShelterDonateInfoView:onClickAddOfficer()
	local playerInfo = GlobalData:call("getPlayerInfo")
    local myAllianceId = playerInfo:call("getAllianceId")
	CCCommonUtilsForLua.jumpToTarget("112", myAllianceId)
end

function TerrioryShelterDonateInfoView:onClickDonateBtn()
	self.m_dataTbl.pointIndex = self.m_params
	local view = Drequire("game.allianceTerritory.Shelter.TerrioryShelterDonateSoldierView"):create(self.m_dataTbl)
	PopupViewController:addPopupInView(view)
end

function TerrioryShelterDonateInfoView:onBtnInfo()
	local params = {}
	params.title = getLang("140236")
	params.info = getLang("624905") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function TerrioryShelterDonateInfoView:onBtnSoldierInfo()
	local view = Drequire("game.allianceTerritory.Shelter.TerrioryShelterDonateSoldierInfoView"):create(self.preDetail, self.defDetail)
	PopupViewController:addPopupView(view)
end

return TerrioryShelterDonateInfoView
