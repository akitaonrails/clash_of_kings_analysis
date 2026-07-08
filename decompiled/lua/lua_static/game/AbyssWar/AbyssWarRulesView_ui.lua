----------------------------
-- Author: Elex
-- Date: 2026-01-21 Wednesday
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
local AbyssWarRulesView_ui = class("AbyssWarRulesView_ui")

--#ui propertys


--#function
function AbyssWarRulesView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarRulesView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarRulesView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarRulesView_ui:initLang()
	ButtonSmoker:setText(self.m_JoinBtn, "101274")
end

function AbyssWarRulesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarRulesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarRulesView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AbyssWarRulesView_ui:onClickOKBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOKBtn", pSender, event)
end

return AbyssWarRulesView_ui

