----------------------------
-- Author: Elex
-- Date: 2020-02-28 Friday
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
local FTRewardCell_ui = class("FTRewardCell_ui")

--#ui propertys


--#function
function FTRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FTRewardCell_ui.new()
	CustomUtility:LoadUi("FTRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTRewardCell_ui:initLang()
end

function FTRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FTRewardCell_ui

