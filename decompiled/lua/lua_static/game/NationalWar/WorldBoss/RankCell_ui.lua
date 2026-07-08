----------------------------
-- Author: Elex
-- Date: 2019-07-18 Thursday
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
local RankCell_ui = class("RankCell_ui")

--#ui propertys


--#function
function RankCell_ui:create(owner, viewType, paramTable)
	local ret = RankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("WorldBossRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RankCell_ui:initLang()
end

function RankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RankCell_ui

