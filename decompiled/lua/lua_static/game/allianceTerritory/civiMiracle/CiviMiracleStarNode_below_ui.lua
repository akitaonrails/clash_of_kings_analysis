----------------------------
-- Author: Elex
-- Date: 2018-10-18 Thursday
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
local CiviMiracleStarNode_below_ui = class("CiviMiracleStarNode_below_ui")

--#ui propertys


--#function
function CiviMiracleStarNode_below_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleStarNode_below_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("CiviMiracleStarNode_below.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleStarNode_below_ui:initLang()
end

function CiviMiracleStarNode_below_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleStarNode_below_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleStarNode_below_ui:onControlButton21(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton21", pSender, event)
end

function CiviMiracleStarNode_below_ui:onGetBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetBtn1Click", pSender, event)
end

function CiviMiracleStarNode_below_ui:onGetBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetBtn2Click", pSender, event)
end

function CiviMiracleStarNode_below_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function CiviMiracleStarNode_below_ui:onGetAlliBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAlliBtn1Click", pSender, event)
end

function CiviMiracleStarNode_below_ui:onGetAlliBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetAlliBtn2Click", pSender, event)
end

function CiviMiracleStarNode_below_ui:onGiveButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGiveButtonClick", pSender, event)
end

function CiviMiracleStarNode_below_ui:onMiracleBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMiracleBtnClick", pSender, event)
end

function CiviMiracleStarNode_below_ui:onQijishiBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQijishiBtnClick", pSender, event)
end

return CiviMiracleStarNode_below_ui

