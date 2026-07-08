----------------------------
-- Author: Elex
-- Date: 2018-05-07 Monday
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
local PermitChooseView_ui = class("PermitChooseView_ui")

--#ui propertys


--#function
function PermitChooseView_ui:create(owner, viewType, paramTable)
	local ret = PermitChooseView_ui.new()
	CustomUtility:LoadUi("PermitChooseView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PermitChooseView_ui:initLang()
end

function PermitChooseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PermitChooseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PermitChooseView_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function PermitChooseView_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

function PermitChooseView_ui:onBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn3Click", pSender, event)
end

function PermitChooseView_ui:onBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn4Click", pSender, event)
end

function PermitChooseView_ui:onBtn5Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn5Click", pSender, event)
end

function PermitChooseView_ui:onBtn6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn6Click", pSender, event)
end

return PermitChooseView_ui

