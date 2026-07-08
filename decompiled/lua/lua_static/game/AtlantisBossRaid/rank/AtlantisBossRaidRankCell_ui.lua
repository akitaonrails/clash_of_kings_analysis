----------------------------
-- Author: Elex
-- Date: 2022-10-12 Wednesday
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
local AtlantisBossRaidRankCell_ui = class("AtlantisBossRaidRankCell_ui")

--#ui propertys


--#function
function AtlantisBossRaidRankCell_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AtlantisBossRaidRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidRankCell_ui:initLang()
end

function AtlantisBossRaidRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AtlantisBossRaidRankCell_ui

