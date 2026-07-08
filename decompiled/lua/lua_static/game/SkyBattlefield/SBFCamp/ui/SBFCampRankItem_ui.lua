----------------------------
-- Author: Elex
-- Date: 2024-09-30 Monday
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
local SBFCampRankItem_ui = class("SBFCampRankItem_ui")

--#ui propertys


--#function
function SBFCampRankItem_ui:create(owner, viewType, paramTable)
	local ret = SBFCampRankItem_ui.new()
	CustomUtility:LoadUi("SBFCampRankItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampRankItem_ui:initLang()
end

function SBFCampRankItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampRankItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampRankItem_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

return SBFCampRankItem_ui

