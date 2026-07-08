----------------------------
-- Author: Elex
-- Date: 2017-06-01 20:15:06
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
local ChapterRewardCell_ui = class("ChapterRewardCell_ui")

--#ui propertys


--#function
function ChapterRewardCell_ui:create(owner, viewType)
	local ret = ChapterRewardCell_ui.new()
	CustomUtility:LoadUi("ChapterRewardCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterRewardCell_ui:initLang()
end

function ChapterRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChapterRewardCell_ui

