----------------------------
-- Author: Elex
-- Date: 2018-08-03 Friday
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
local FourthAnniversaryRewardCell_ui = class("FourthAnniversaryRewardCell_ui")

--#ui propertys


--#function
function FourthAnniversaryRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FourthAnniversaryRewardCell_ui.new()
	CustomUtility:LoadUi("FourthAnniversaryRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FourthAnniversaryRewardCell_ui:initLang()
end

function FourthAnniversaryRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FourthAnniversaryRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FourthAnniversaryRewardCell_ui

