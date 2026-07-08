----------------------------
-- Author: Elex
-- Date: 2023-08-22 Tuesday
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
local ScratchCardSuccess_ui = class("ScratchCardSuccess_ui")

--#ui propertys


--#function
function ScratchCardSuccess_ui:create(owner, viewType, paramTable)
	local ret = ScratchCardSuccess_ui.new()
	CustomUtility:LoadUi("ScratchCardSuccess.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScratchCardSuccess_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "169846")
end

function ScratchCardSuccess_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScratchCardSuccess_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScratchCardSuccess_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

return ScratchCardSuccess_ui

