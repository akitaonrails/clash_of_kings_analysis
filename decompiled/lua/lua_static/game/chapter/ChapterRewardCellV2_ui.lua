----------------------------
-- Author: Elex
-- Date: 2017-06-02 13:38:56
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
local ChapterRewardCellV2_ui = class("ChapterRewardCellV2_ui")

--#ui propertys


--#function
function ChapterRewardCellV2_ui:create(owner, viewType)
	local ret = ChapterRewardCellV2_ui.new()
	CustomUtility:LoadUi("ChapterRewardCell_v2.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChapterRewardCellV2_ui:initLang()
end

function ChapterRewardCellV2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterRewardCellV2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChapterRewardCellV2_ui

