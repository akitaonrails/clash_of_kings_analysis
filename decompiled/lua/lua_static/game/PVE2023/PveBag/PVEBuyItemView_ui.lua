----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local PVEBuyItemView_ui = class("PVEBuyItemView_ui")

--#ui propertys


--#function
function PVEBuyItemView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuyItemView_ui.new()
	CustomUtility:LoadUi("PVEBuyItemView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVEBuyItemView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52631201")
	LabelSmoker:setText(self.m_lblTitle1, "52631202")
end

function PVEBuyItemView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuyItemView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuyItemView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function PVEBuyItemView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableList", "game.PVE2023.PveBag.PVEBuyItemCell", 1, 8, "PVEBuyItemCell")
end

function PVEBuyItemView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVEBuyItemView_ui

