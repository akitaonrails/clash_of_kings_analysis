----------------------------
-- Author: Elex
-- Date: 2017-04-06 16:16:38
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
local GoldBoxEndRankCell_ui = class("GoldBoxEndRankCell_ui")

--#ui propertys


--#function
function GoldBoxEndRankCell_ui:create(owner, viewType)
	local ret = GoldBoxEndRankCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("GoldBoxEndRankCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldBoxEndRankCell_ui:initLang()
end

function GoldBoxEndRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldBoxEndRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GoldBoxEndRankCell_ui

