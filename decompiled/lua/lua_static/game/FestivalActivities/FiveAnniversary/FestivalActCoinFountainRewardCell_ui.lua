----------------------------
-- Author: Elex
-- Date: 2019-10-25 Friday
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
local FestivalActCoinFountainRewardCell_ui = class("FestivalActCoinFountainRewardCell_ui")

--#ui propertys


--#function
function FestivalActCoinFountainRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCoinFountainRewardCell_ui.new()
	CustomUtility:LoadUi("FestivalActCoinFountainRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActCoinFountainRewardCell_ui:initLang()
end

function FestivalActCoinFountainRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCoinFountainRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActCoinFountainRewardCell_ui

