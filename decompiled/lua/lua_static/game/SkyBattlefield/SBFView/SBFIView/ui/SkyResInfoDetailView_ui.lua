----------------------------
-- Author: Elex
-- Date: 2024-04-03 Wednesday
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
local SkyResInfoDetailView_ui = class("SkyResInfoDetailView_ui")

--#ui propertys


--#function
function SkyResInfoDetailView_ui:create(owner, viewType, paramTable)
	local ret = SkyResInfoDetailView_ui.new()
	CustomUtility:LoadUi("SkyResInfoDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyResInfoDetailView_ui:initLang()
end

function SkyResInfoDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyResInfoDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyResInfoDetailView_ui

