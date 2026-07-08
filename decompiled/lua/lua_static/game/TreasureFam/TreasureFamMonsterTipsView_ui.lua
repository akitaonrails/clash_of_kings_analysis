----------------------------
-- Author: Elex
-- Date: 2018-05-23 Wednesday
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
local TreasureFamMonsterTipsView_ui = class("TreasureFamMonsterTipsView_ui")

--#ui propertys


--#function
function TreasureFamMonsterTipsView_ui:create(owner, viewType)
	local ret = TreasureFamMonsterTipsView_ui.new()
	CustomUtility:LoadUi("TreasureFamMonsterTipsView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamMonsterTipsView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "4512011")
end

function TreasureFamMonsterTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamMonsterTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamMonsterTipsView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return TreasureFamMonsterTipsView_ui

