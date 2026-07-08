----------------------------
-- Author: Elex
-- Date: 2020-10-14 Wednesday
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
local SOKPowerView_ui = class("SOKPowerView_ui")

--#ui propertys


--#function
function SOKPowerView_ui:create(owner, viewType, paramTable)
	local ret = SOKPowerView_ui.new()
	CustomUtility:LoadUi("SOKPowerView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SOKPowerView_ui:initLang()
	LabelSmoker:setText(self.m_lblDesc, "52015086")
	LabelSmoker:setText(self.m_lblDesc, "650439")
	LabelSmoker:setText(self.m_lblLevelName, "102203")
	LabelSmoker:setText(self.m_lblValueName, "102163")
end

function SOKPowerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SOKPowerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SOKPowerView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return SOKPowerView_ui

