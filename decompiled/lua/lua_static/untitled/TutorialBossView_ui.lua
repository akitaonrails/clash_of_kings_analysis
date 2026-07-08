----------------------------
-- Author: Elex
-- Date: 2023-07-26 Wednesday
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
local TutorialBossView_ui = class("TutorialBossView_ui")

--#ui propertys


--#function
function TutorialBossView_ui:create(owner, viewType, paramTable)
	local ret = TutorialBossView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TutorialBossView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TutorialBossView_ui:initLang()
end

function TutorialBossView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TutorialBossView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TutorialBossView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function TutorialBossView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return TutorialBossView_ui

