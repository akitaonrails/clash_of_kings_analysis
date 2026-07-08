----------------------------
-- Author: Elex
-- Date: 2023-08-03 Thursday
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
local PveBagView_ui = class("PveBagView_ui")

--#ui propertys


--#function
function PveBagView_ui:create(owner, viewType, paramTable)
	local ret = PveBagView_ui.new()
	CustomUtility:LoadUi("PveBagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveBagView_ui:initLang()
end

function PveBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PveBagView_ui:onControlButton21(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton21", pSender, event)
end

function PveBagView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return PveBagView_ui

