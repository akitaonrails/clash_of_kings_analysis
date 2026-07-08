----------------------------
-- Author: Elex
-- Date: 2026-01-29 Thursday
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
local ChangeServer2025CostRuleView_ui = class("ChangeServer2025CostRuleView_ui")

--#ui propertys


--#function
function ChangeServer2025CostRuleView_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025CostRuleView_ui.new()
	CustomUtility:LoadUi("ChangeServer2025CostRuleView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServer2025CostRuleView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "383023")
	LabelSmoker:setText(self.m_personalScore, "182107")
	LabelSmoker:setText(self.m_averageScore, "182107")
end

function ChangeServer2025CostRuleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025CostRuleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025CostRuleView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return ChangeServer2025CostRuleView_ui

