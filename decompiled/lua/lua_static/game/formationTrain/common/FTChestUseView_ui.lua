----------------------------
-- Author: Elex
-- Date: 2024-06-05 Wednesday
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
local FTChestUseView_ui = class("FTChestUseView_ui")

--#ui propertys


--#function
function FTChestUseView_ui:create(owner, viewType, paramTable)
	local ret = FTChestUseView_ui.new()
	CustomUtility:LoadUi("FTChestUseView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTChestUseView_ui:initLang()
end

function FTChestUseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTChestUseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTChestUseView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return FTChestUseView_ui

