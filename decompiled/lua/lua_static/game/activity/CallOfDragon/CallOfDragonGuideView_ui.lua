----------------------------
-- Author: Elex
-- Date: 2018-12-21 Friday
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
local CallOfDragonGuideView_ui = class("CallOfDragonGuideView_ui")

--#ui propertys


--#function
function CallOfDragonGuideView_ui:create(owner, viewType, paramTable)
	local ret = CallOfDragonGuideView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CallOfDragonGuideView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CallOfDragonGuideView_ui:initLang()
end

function CallOfDragonGuideView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallOfDragonGuideView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CallOfDragonGuideView_ui

