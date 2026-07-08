----------------------------
-- Author: Elex
-- Date: 2017-06-05 05:13:16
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
local WorldMineRankPointCell_ui = class("WorldMineRankPointCell_ui")

--#ui propertys


--#function
function WorldMineRankPointCell_ui:create(owner, viewType)
	local ret = WorldMineRankPointCell_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("WorldMineRankPointCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldMineRankPointCell_ui:initLang()
end

function WorldMineRankPointCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldMineRankPointCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldMineRankPointCell_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

return WorldMineRankPointCell_ui

