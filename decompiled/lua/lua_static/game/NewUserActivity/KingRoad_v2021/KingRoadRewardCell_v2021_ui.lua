----------------------------
-- Author: Elex
-- Date: 2021-09-18 Saturday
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
local KingRoadRewardCell_v2021_ui = class("KingRoadRewardCell_v2021_ui")

--#ui propertys


--#function
function KingRoadRewardCell_v2021_ui:create(owner, viewType, paramTable)
	local ret = KingRoadRewardCell_v2021_ui.new()
	CustomUtility:LoadUi("KingRoadRewardCell_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingRoadRewardCell_v2021_ui:initLang()
end

function KingRoadRewardCell_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRoadRewardCell_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingRoadRewardCell_v2021_ui

