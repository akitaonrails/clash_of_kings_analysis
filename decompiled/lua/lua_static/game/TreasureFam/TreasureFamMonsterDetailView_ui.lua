----------------------------
-- Author: Elex
-- Date: 2018-11-19 Monday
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
local TreasureFamMonsterDetailView_ui = class("TreasureFamMonsterDetailView_ui")

--#ui propertys


--#function
function TreasureFamMonsterDetailView_ui:create(owner, viewType, paramTable)
	local ret = TreasureFamMonsterDetailView_ui.new()
	CustomUtility:LoadUi("TreasureFamMonsterDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamMonsterDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
	LabelSmoker:setText(self.m_tagLabel, "169015")
end

function TreasureFamMonsterDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamMonsterDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TreasureFamMonsterDetailView_ui

