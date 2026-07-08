----------------------------
-- Author: Elex
-- Date: 2025-10-14 Tuesday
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
local ChangeServer2025CostDetailView_ui = class("ChangeServer2025CostDetailView_ui")

--#ui propertys


--#function
function ChangeServer2025CostDetailView_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025CostDetailView_ui.new()
	CustomUtility:LoadUi("ChangeServer2025CostDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChangeServer2025CostDetailView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "383023")
	LabelSmoker:setText(self.m_descPower, "182107")
	LabelSmoker:setText(self.m_descNum, "182107")
	LabelSmoker:setText(self.m_descMyrank, "182107")
end

function ChangeServer2025CostDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025CostDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025CostDetailView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function ChangeServer2025CostDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_secTableView", "game.WelfareIntegrate.ChangeServer2025.ChangeServer2025CostDetailCell", 1, 28, "ChangeServer2025CostDetailCell")
end

function ChangeServer2025CostDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChangeServer2025CostDetailView_ui

