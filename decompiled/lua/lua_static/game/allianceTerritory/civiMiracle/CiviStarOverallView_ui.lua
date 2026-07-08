----------------------------
-- Author: Elex
-- Date: 2018-08-16 Thursday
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
local CiviStarOverallView_ui = class("CiviStarOverallView_ui")

--#ui propertys


--#function
function CiviStarOverallView_ui:create(owner, viewType, paramTable)
	local ret = CiviStarOverallView_ui.new()
	CustomUtility:LoadUi("CiviStarOverallView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviStarOverallView_ui:initLang()
end

function CiviStarOverallView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviStarOverallView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviStarOverallView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CiviStarOverallView_ui:onReButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReButtonClick", pSender, event)
end

return CiviStarOverallView_ui

