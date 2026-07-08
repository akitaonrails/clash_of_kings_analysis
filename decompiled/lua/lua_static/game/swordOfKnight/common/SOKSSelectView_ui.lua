----------------------------
-- Author: Elex
-- Date: 2020-09-29 Tuesday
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
local SOKSSelectView_ui = class("SOKSSelectView_ui")

--#ui propertys


--#function
function SOKSSelectView_ui:create(owner, viewType, paramTable)
	local ret = SOKSSelectView_ui.new()
	CustomUtility:LoadUi("SOKSSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SOKSSelectView_ui:initLang()
	LabelSmoker:setText(self.m_propName, "9700204")
	LabelSmoker:setText(self.m_propValue, "119056")
end

function SOKSSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SOKSSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SOKSSelectView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function SOKSSelectView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return SOKSSelectView_ui

