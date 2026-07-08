----------------------------
-- Author: Elex
-- Date: 2019-05-11 Saturday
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
local ExpeditionSuperMineView_ui = class("ExpeditionSuperMineView_ui")

--#ui propertys


--#function
function ExpeditionSuperMineView_ui:create(owner, viewType, paramTable)
	local ret = ExpeditionSuperMineView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("ExpeditionSuperMineView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExpeditionSuperMineView_ui:initLang()
end

function ExpeditionSuperMineView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExpeditionSuperMineView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExpeditionSuperMineView_ui:onClickRecall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecall", pSender, event)
end

function ExpeditionSuperMineView_ui:onClickRecallAlly(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecallAlly", pSender, event)
end

function ExpeditionSuperMineView_ui:onClickCloseAlly(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseAlly", pSender, event)
end

function ExpeditionSuperMineView_ui:onClickPlunder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlunder", pSender, event)
end

function ExpeditionSuperMineView_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

return ExpeditionSuperMineView_ui

