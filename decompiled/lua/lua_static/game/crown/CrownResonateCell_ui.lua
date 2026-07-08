----------------------------
-- Author: Elex
-- Date: 2021-06-10 Thursday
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
local CrownResonateCell_ui = class("CrownResonateCell_ui")

--#ui propertys


--#function
function CrownResonateCell_ui:create(owner, viewType, paramTable)
	local ret = CrownResonateCell_ui.new()
	CustomUtility:LoadUi("CrownResonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownResonateCell_ui:initLang()
end

function CrownResonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownResonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CrownResonateCell_ui

