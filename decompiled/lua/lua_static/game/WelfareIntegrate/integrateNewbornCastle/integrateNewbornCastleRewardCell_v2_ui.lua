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
local integrateNewbornCastleRewardCell_v2_ui = class("integrateNewbornCastleRewardCell_v2_ui")

--#ui propertys


--#function
function integrateNewbornCastleRewardCell_v2_ui:create(owner, viewType, paramTable)
	local ret = integrateNewbornCastleRewardCell_v2_ui.new()
	CustomUtility:LoadUi("integrateNewbornCastleRewardCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateNewbornCastleRewardCell_v2_ui:initLang()
end

function integrateNewbornCastleRewardCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateNewbornCastleRewardCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateNewbornCastleRewardCell_v2_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return integrateNewbornCastleRewardCell_v2_ui

