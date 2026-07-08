----------------------------
-- Author: Elex
-- Date: 2018-04-26 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local TreasureFamPortalView_ui = class("TreasureFamPortalView_ui")

--#ui propertys


--#function
function TreasureFamPortalView_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamPortalView_ui.new()
	CustomUtility:LoadUi("TreasureFamPortalView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TreasureFamPortalView_ui:initLang()
	LabelSmoker:setText(self.m_btnLabel1, "4512004")
	LabelSmoker:setText(self.m_btnLabel2, "4512014")
	LabelSmoker:setText(self.m_btnLabel3, "4512013")
	LabelSmoker:setText(self.m_btnLabel4, "4512015")
end

function TreasureFamPortalView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamPortalView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamPortalView_ui:onShopButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopButtonClick", pSender, event)
end

function TreasureFamPortalView_ui:onBattleReportButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleReportButtonClick", pSender, event)
end

function TreasureFamPortalView_ui:onGainButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGainButtonClick", pSender, event)
end

function TreasureFamPortalView_ui:onSettingButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSettingButtonClick", pSender, event)
end

function TreasureFamPortalView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.TreasureFam.TreasureFamPortalCell", 1, 7, "TreasureFamPortalCell")
end

function TreasureFamPortalView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureFamPortalView_ui

