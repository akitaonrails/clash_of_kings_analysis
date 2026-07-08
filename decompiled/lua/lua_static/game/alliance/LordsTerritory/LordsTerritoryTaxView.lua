-- 领主领地税收功能
local LordsTerritoryTaxView = class("LordsTerritoryTaxView",
	function() 
		return cc.Layer:create()
	end
)

function LordsTerritoryTaxView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "LordsTerritory_face")
	local view = LordsTerritoryTaxView.new()
	Drequire("game.alliance.LordsTerritory.LordsTerritoryTaxView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function LordsTerritoryTaxView:initView()
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setScale(1)
	end
	self.ltCtrl = require("game.alliance.LordsTerritory.LordsTerritoryController").getInstance()
	self:sendCmdGetData()
	return true
end

function LordsTerritoryTaxView:sendCmdGetData()
	self.ltCtrl:requestTaxInfoData()
end

function LordsTerritoryTaxView:refreshView(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "LordsTerritoryTaxView:refreshView", 10)
	self.next_normal_tax = tonumber(tbl.next_normal_tax) or 0
	self:update(1)
	self.ui.m_btnForceTax:setEnabled(tbl.can_mandatory_tax == "1")
	local info = {tbl.sourceInfo.fromArea,
					tbl.sourceInfo.fromBuilding,
					tbl.sourceInfo.fromPlayer,
					tbl.sourceInfo.fromKVK,}
	for k=1, #info do
		self.ui["m_nodeTxt" .. k .. "_2"]:setString(CC_ITOA_K(tonumber(info[k])))
	end

	local KVKTxt = {"115237", "115236"}
	local extTxt = getLang(KVKTxt[tonumber(tbl.sourceInfo.isKVKWin)+1])
	self.ui.m_nodeTxt4_3:setString(getLang("624514",extTxt))

	self:setTaxNumTxt(CC_ITOA_K(tonumber(tbl.sourceInfo.totalTax)))
end

function LordsTerritoryTaxView:setTaxNumTxt(str)
    local lbl = cc.LabelBMFont:create(str, "pve_fnt_title.fnt")
    lbl:setScale(0.8)
    lbl:setAnchorPoint(cc.p(0, 0.5))
    self.ui.m_nodeTaxIcon:addChild(lbl)
    lbl:setPosition(cc.p(65, -20))
end

function LordsTerritoryTaxView:onClickTaxBtn()
	self.ltCtrl:requestTakeTax(1)
end

function LordsTerritoryTaxView:onClickForceTaxBtn()
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
	-- self.ltCtrl:requestTakeTax(2)
end

function LordsTerritoryTaxView:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	registerScriptObserver(self, self.refreshView, "MsgLordsTerritoryTaxInfoCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgLordsTerritoryTakeTaxCommand")
	
end

function LordsTerritoryTaxView:onExit()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
	unregisterScriptObserver(self, "MsgLordsTerritoryTaxInfoCommand")
	unregisterScriptObserver(self, "MsgLordsTerritoryTakeTaxCommand")
end

function LordsTerritoryTaxView:update(dt)
	if self.next_normal_tax then
		local now = WorldController:call("getInstance"):call("getTime")
		if self.next_normal_tax >= now then
			local timeLeft = math.max(0, self.next_normal_tax- now)
			self.ui.m_speedText:setString(CC_SECTOA(timeLeft/1000))
			self.ui.m_nodeSpeed:setVisible(true)
			self.ui.m_btnTax:setEnabled(false)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTax, "")
		else
			self.ui.m_nodeSpeed:setVisible(false)
			self.ui.m_btnTax:setEnabled(true)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTax, getLang("624515"))
		end
	end
end


return LordsTerritoryTaxView