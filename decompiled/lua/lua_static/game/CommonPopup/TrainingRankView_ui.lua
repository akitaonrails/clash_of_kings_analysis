----------------------------
-- Author: Elex
-- Date: 2021-01-20 Wednesday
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
local TrainingRankView_ui = class("TrainingRankView_ui")

--#ui propertys


--#function
function TrainingRankView_ui:create(owner, viewType, paramTable)
	local ret = TrainingRankView_ui.new()
	CustomUtility:LoadUi("TrainingRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TrainingRankView_ui:initLang()
end

function TrainingRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TrainingRankView_ui

