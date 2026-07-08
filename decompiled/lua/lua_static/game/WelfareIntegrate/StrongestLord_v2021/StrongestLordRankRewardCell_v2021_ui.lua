----------------------------
-- Author: Elex
-- Date: 2021-06-21 Monday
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
local StrongestLordRankRewardCell_v2021_ui = class("StrongestLordRankRewardCell_v2021_ui")

--#ui propertys


--#function
function StrongestLordRankRewardCell_v2021_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordRankRewardCell_v2021_ui.new()
	CustomUtility:LoadUi("StrongestLordRankRewardCell_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordRankRewardCell_v2021_ui:initLang()
end

function StrongestLordRankRewardCell_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordRankRewardCell_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return StrongestLordRankRewardCell_v2021_ui

