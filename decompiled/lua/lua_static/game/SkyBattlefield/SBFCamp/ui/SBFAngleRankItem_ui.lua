----------------------------
-- Author: Elex
-- Date: 2024-10-09 Wednesday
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
local SBFAngleRankItem_ui = class("SBFAngleRankItem_ui")

--#ui propertys


--#function
function SBFAngleRankItem_ui:create(owner, viewType, paramTable)
	local ret = SBFAngleRankItem_ui.new()
	CustomUtility:LoadUi("SBFAngleRankItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFAngleRankItem_ui:initLang()
end

function SBFAngleRankItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFAngleRankItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFAngleRankItem_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

return SBFAngleRankItem_ui

