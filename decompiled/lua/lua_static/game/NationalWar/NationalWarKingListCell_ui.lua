----------------------------
-- Author: Elex
-- Date: 2019-05-31 Friday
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
local NationalWarKingListCell_ui = class("NationalWarKingListCell_ui")

--#ui propertys


--#function
function NationalWarKingListCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarKingListCell_ui.new()
	CustomUtility:LoadUi("NationalWarKingListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarKingListCell_ui:initLang()
end

function NationalWarKingListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarKingListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarKingListCell_ui

