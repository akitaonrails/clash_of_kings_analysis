----------------------------
-- Author: Elex
-- Date: 2020-01-02 Thursday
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
local CiviMiracleDefenceRewardCell_ui = class("CiviMiracleDefenceRewardCell_ui")

--#ui propertys


--#function
function CiviMiracleDefenceRewardCell_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceRewardCell_ui.new()
	CustomUtility:LoadUi("CiviMiracleDefenceRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceRewardCell_ui:initLang()
end

function CiviMiracleDefenceRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceRewardCell_ui:onClickOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOpen", pSender, event)
end

return CiviMiracleDefenceRewardCell_ui

