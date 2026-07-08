----------------------------
-- Author: Elex
-- Date: 2022-09-22 Thursday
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
local FactionRankRewardCell_ui = class("FactionRankRewardCell_ui")

--#ui propertys


--#function
function FactionRankRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FactionRankRewardCell_ui.new()
	CustomUtility:LoadUi("FactionRankRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionRankRewardCell_ui:initLang()
end

function FactionRankRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionRankRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionRankRewardCell_ui

