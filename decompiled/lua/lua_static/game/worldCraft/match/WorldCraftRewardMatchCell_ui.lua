----------------------------
-- Author: Elex
-- Date: 2020-08-27 Thursday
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
local WorldCraftRewardMatchCell_ui = class("WorldCraftRewardMatchCell_ui")

--#ui propertys


--#function
function WorldCraftRewardMatchCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftRewardMatchCell_ui.new()
	CustomUtility:LoadUi("WorldCraftRewardMatchCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftRewardMatchCell_ui:initLang()
end

function WorldCraftRewardMatchCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftRewardMatchCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftRewardMatchCell_ui:onClickMatchArrowButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMatchArrowButton", pSender, event)
end

function WorldCraftRewardMatchCell_ui:onClickCondArrowButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCondArrowButton", pSender, event)
end

return WorldCraftRewardMatchCell_ui

