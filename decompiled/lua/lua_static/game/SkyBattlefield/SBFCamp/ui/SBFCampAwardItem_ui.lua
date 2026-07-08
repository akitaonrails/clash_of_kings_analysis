----------------------------
-- Author: Elex
-- Date: 2024-04-24 Wednesday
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
local SBFCampAwardItem_ui = class("SBFCampAwardItem_ui")

--#ui propertys


--#function
function SBFCampAwardItem_ui:create(owner, viewType, paramTable)
	local ret = SBFCampAwardItem_ui.new()
	CustomUtility:LoadUi("SBFCampAwardItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampAwardItem_ui:initLang()
end

function SBFCampAwardItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampAwardItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFCampAwardItem_ui

