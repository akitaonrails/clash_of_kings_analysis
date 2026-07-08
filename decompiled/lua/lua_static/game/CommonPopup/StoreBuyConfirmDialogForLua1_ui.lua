----------------------------
-- Author: Elex
-- Date: 2025-07-28 Monday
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
local StoreBuyConfirmDialogForLua1_ui = class("StoreBuyConfirmDialogForLua1_ui")

--#ui propertys


--#function
function StoreBuyConfirmDialogForLua1_ui:create(owner, viewType, paramTable)
	local ret = StoreBuyConfirmDialogForLua1_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StoreBuyConfirmDialogForLua1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StoreBuyConfirmDialogForLua1_ui:initLang()
end

function StoreBuyConfirmDialogForLua1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StoreBuyConfirmDialogForLua1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StoreBuyConfirmDialogForLua1_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function StoreBuyConfirmDialogForLua1_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function StoreBuyConfirmDialogForLua1_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return StoreBuyConfirmDialogForLua1_ui

