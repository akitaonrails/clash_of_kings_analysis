----------------------------
-- Author: Elex
-- Date: 2023-11-16 Thursday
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
local KJRICell_ui = class("KJRICell_ui")

--#ui propertys


--#function
function KJRICell_ui:create(owner, viewType, paramTable)
	local ret = KJRICell_ui.new()
	CustomUtility:LoadUi("KJRICell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KJRICell_ui:initLang()
end

function KJRICell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KJRICell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KJRICell_ui

