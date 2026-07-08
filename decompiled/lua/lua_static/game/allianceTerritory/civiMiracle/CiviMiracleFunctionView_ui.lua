----------------------------
-- Author: Elex
-- Date: 2018-08-29 Wednesday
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
local CiviMiracleFunctionView_ui = class("CiviMiracleFunctionView_ui")

--#ui propertys


--#function
function CiviMiracleFunctionView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleFunctionView_ui.new()
	CustomUtility:LoadUi("CiviMiracleFunctionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleFunctionView_ui:initLang()
end

function CiviMiracleFunctionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleFunctionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleFunctionView_ui:onControlButton32(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton32", pSender, event)
end

function CiviMiracleFunctionView_ui:onBtnSacrificeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSacrificeClick", pSender, event)
end

function CiviMiracleFunctionView_ui:onBtnAlliAstronomyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAlliAstronomyClick", pSender, event)
end

function CiviMiracleFunctionView_ui:onBtnSoloAstronomyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSoloAstronomyClick", pSender, event)
end

function CiviMiracleFunctionView_ui:onBtnSkillClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSkillClick", pSender, event)
end

function CiviMiracleFunctionView_ui:onInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick", pSender, event)
end

function CiviMiracleFunctionView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return CiviMiracleFunctionView_ui

