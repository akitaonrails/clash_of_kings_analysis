----------------------------
-- Author: Elex
-- Date: 2023-07-28 Friday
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
local PVEMonsterRankCell_ui = class("PVEMonsterRankCell_ui")

--#ui propertys


--#function
function PVEMonsterRankCell_ui:create(owner, viewType, paramTable)
	local ret = PVEMonsterRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("PVEMonsterRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEMonsterRankCell_ui:initLang()
end

function PVEMonsterRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEMonsterRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PVEMonsterRankCell_ui

