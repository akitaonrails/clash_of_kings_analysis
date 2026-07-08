----------------------------
-- Author: Elex
-- Date: 2017-07-12 Wednesday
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
local CivilizationUpgradeView_ui = class("CivilizationUpgradeView_ui")

--#ui propertys


--#function
function CivilizationUpgradeView_ui:create(owner, viewType)
	local ret = CivilizationUpgradeView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(505, true)
	CustomUtility:LoadUi("CivilizationUpgradeView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationUpgradeView_ui:initLang()
end

function CivilizationUpgradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationUpgradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationUpgradeView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function CivilizationUpgradeView_ui:onRightButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButtonClick", pSender, event)
end

function CivilizationUpgradeView_ui:onLeftButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButtonClick", pSender, event)
end

return CivilizationUpgradeView_ui

