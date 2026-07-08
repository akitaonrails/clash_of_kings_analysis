----------------------------
-- Author: Elex
-- Date: 2019-05-08 Wednesday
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
local ChapterRewardIconCell_ui = class("ChapterRewardIconCell_ui")

--#ui propertys


--#function
function ChapterRewardIconCell_ui:create(owner, viewType, paramTable)
	local ret = ChapterRewardIconCell_ui.new()
	CustomUtility:LoadUi("ChapterRewardIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterRewardIconCell_ui:initLang()
end

function ChapterRewardIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterRewardIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChapterRewardIconCell_ui

