----------------------------
-- Author: Elex
-- Date: 2019-07-15 Monday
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
local NationalWarBuffCell_ui = class("NationalWarBuffCell_ui")

--#ui propertys


--#function
function NationalWarBuffCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuffCell_ui.new()
	CustomUtility:LoadUi("NationalWarBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarBuffCell_ui:initLang()
end

function NationalWarBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarBuffCell_ui

