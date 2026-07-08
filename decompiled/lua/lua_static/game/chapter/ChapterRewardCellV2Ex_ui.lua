----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local ChapterRewardCellV2Ex_ui = class("ChapterRewardCellV2Ex_ui")

--#ui propertys


--#function
function ChapterRewardCellV2Ex_ui:create(owner, viewType, paramTable)
	local ret = ChapterRewardCellV2Ex_ui.new()
	CustomUtility:LoadUi("ChapterRewardCell_v2Ex.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterRewardCellV2Ex_ui:initLang()
end

function ChapterRewardCellV2Ex_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterRewardCellV2Ex_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChapterRewardCellV2Ex_ui

