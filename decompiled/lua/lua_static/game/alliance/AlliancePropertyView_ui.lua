----------------------------
-- Author: Elex
-- Date: 2020-12-28 Monday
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
local AlliancePropertyView_ui = class("AlliancePropertyView_ui")

--#ui propertys


--#function
function AlliancePropertyView_ui:create(owner, viewType, paramTable)
	local ret = AlliancePropertyView_ui.new()
	CustomUtility:LoadUi("AlliancePropertyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlliancePropertyView_ui:initLang()
	ButtonSmoker:setText(self.m_allBtn, "52052004")
	ButtonSmoker:setText(self.m_buildBtn, "52052005")
end

function AlliancePropertyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlliancePropertyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlliancePropertyView_ui:onClickAllBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllBtn", pSender, event)
end

function AlliancePropertyView_ui:onClickBuildBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuildBtn", pSender, event)
end

return AlliancePropertyView_ui

