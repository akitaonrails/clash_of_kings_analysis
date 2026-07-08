----------------------------
-- Author: Elex
-- Date: 2024-06-13 Thursday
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
local SBFLeaderRankView_ui = class("SBFLeaderRankView_ui")

--#ui propertys


--#function
function SBFLeaderRankView_ui:create(owner, viewType, paramTable)
	local ret = SBFLeaderRankView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFLeaderRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFLeaderRankView_ui:initLang()
end

function SBFLeaderRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFLeaderRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFLeaderRankView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFLeaderRankView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

return SBFLeaderRankView_ui

