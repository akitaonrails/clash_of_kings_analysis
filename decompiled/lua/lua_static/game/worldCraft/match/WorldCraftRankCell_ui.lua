----------------------------
-- Author: Elex
-- Date: 2021-04-25 Sunday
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
local WorldCraftRankCell_ui = class("WorldCraftRankCell_ui")

--#ui propertys


--#function
function WorldCraftRankCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftRankCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftRankCell_ui:initLang()
end

function WorldCraftRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftRankCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

return WorldCraftRankCell_ui

