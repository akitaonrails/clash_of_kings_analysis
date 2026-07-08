----------------------------
-- Author: Elex
-- Date: 2021-11-29 Monday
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
local FortressResultRankCell_ui = class("FortressResultRankCell_ui")

--#ui propertys


--#function
function FortressResultRankCell_ui:create(owner, viewType, paramTable)
	local ret = FortressResultRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("FortressResultRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FortressResultRankCell_ui:initLang()
end

function FortressResultRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FortressResultRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FortressResultRankCell_ui

