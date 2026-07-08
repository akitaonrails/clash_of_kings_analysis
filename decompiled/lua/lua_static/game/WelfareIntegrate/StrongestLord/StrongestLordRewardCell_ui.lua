----------------------------
-- Author: Elex
-- Date: 2020-04-24 Friday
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
local StrongestLordRewardCell_ui = class("StrongestLordRewardCell_ui")

--#ui propertys


--#function
function StrongestLordRewardCell_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordRewardCell_ui.new()
	CustomUtility:LoadUi("StrongestLordRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordRewardCell_ui:initLang()
end

function StrongestLordRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordRewardCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

return StrongestLordRewardCell_ui

