----------------------------
-- Author: Elex
-- Date: 2024-06-19 Wednesday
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
local SBFSignInRank_ui = class("SBFSignInRank_ui")

--#ui propertys


--#function
function SBFSignInRank_ui:create(owner, viewType, paramTable)
	local ret = SBFSignInRank_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFSignInRank.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFSignInRank_ui:initLang()
end

function SBFSignInRank_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFSignInRank_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFSignInRank_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFSignInRank_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

return SBFSignInRank_ui

