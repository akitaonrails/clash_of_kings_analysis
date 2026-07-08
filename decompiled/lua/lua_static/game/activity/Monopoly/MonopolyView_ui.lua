----------------------------
-- Author: Elex
-- Date: 2022-06-27 Monday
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
local MonopolyView_ui = class("MonopolyView_ui")

--#ui propertys


--#function
function MonopolyView_ui:create(owner, viewType, paramTable)
	local ret = MonopolyView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MonopolyView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonopolyView_ui:initLang()
end

function MonopolyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonopolyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonopolyView_ui:onClickAddTicket(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddTicket", pSender, event)
end

function MonopolyView_ui:onClickTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTask", pSender, event)
end

function MonopolyView_ui:onClickStore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStore", pSender, event)
end

function MonopolyView_ui:onClickPlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlay", pSender, event)
end

function MonopolyView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function MonopolyView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function MonopolyView_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function MonopolyView_ui:onClickSkipAnim(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkipAnim", pSender, event)
end

function MonopolyView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return MonopolyView_ui

