----------------------------
-- Author: Elex
-- Date: 2026-05-19 Tuesday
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
local Anniversary12BPRewardCell_ui = class("Anniversary12BPRewardCell_ui")

--#ui propertys


--#function
function Anniversary12BPRewardCell_ui:create(owner, viewType, paramTable)
	local ret = Anniversary12BPRewardCell_ui.new()
	CustomUtility:LoadUi("Anniversary12BPRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary12BPRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
end

function Anniversary12BPRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary12BPRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return Anniversary12BPRewardCell_ui

