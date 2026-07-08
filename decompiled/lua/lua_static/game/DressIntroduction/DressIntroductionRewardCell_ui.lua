----------------------------
-- Author: Elex
-- Date: 2018-03-19 Monday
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
local DressIntroductionRewardCell_ui = class("DressIntroductionRewardCell_ui")

--#ui propertys


--#function
function DressIntroductionRewardCell_ui:create(owner, viewType)
	local ret = DressIntroductionRewardCell_ui.new()
	CustomUtility:LoadUi("DressIntroductionRewardCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DressIntroductionRewardCell_ui:initLang()
end

function DressIntroductionRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DressIntroductionRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DressIntroductionRewardCell_ui

