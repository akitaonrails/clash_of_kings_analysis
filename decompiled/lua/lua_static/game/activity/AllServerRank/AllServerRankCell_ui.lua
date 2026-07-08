----------------------------
-- Author: Elex
-- Date: 2018-12-19 Wednesday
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
local AllServerRankCell_ui = class("AllServerRankCell_ui")

--#ui propertys


--#function
function AllServerRankCell_ui:create(owner, viewType, paramTable)
	local ret = AllServerRankCell_ui.new()
	CustomUtility:LoadUi("AllServerRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllServerRankCell_ui:initLang()
end

function AllServerRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllServerRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllServerRankCell_ui

