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
local FactionFlagView_ui = class("FactionFlagView_ui")

--#ui propertys


--#function
function FactionFlagView_ui:create(owner, viewType, paramTable)
	local ret = FactionFlagView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionFlagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionFlagView_ui:initLang()
end

function FactionFlagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionFlagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionFlagView_ui:onSureBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSureBtn", pSender, event)
end

function FactionFlagView_ui:onCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtn", pSender, event)
end

return FactionFlagView_ui

