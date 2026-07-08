----------------------------
-- Author: Elex
-- Date: 2023-07-17 Monday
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
local FactionInfoView_ui = class("FactionInfoView_ui")

--#ui propertys


--#function
function FactionInfoView_ui:create(owner, viewType, paramTable)
	local ret = FactionInfoView_ui.new()
	CustomUtility:LoadUi("FactionInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionInfoView_ui:initLang()
end

function FactionInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return FactionInfoView_ui

