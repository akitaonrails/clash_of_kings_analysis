----------------------------
-- Author: Elex
-- Date: 2023-11-10 Friday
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
local StoreBuyConfirmDialogForLuaNew_ui = class("StoreBuyConfirmDialogForLuaNew_ui")

--#ui propertys


--#function
function StoreBuyConfirmDialogForLuaNew_ui:create(owner, viewType, paramTable)
	local ret = StoreBuyConfirmDialogForLuaNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("StoreBuyConfirmDialogForLua_New.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StoreBuyConfirmDialogForLuaNew_ui:initLang()
end

function StoreBuyConfirmDialogForLuaNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StoreBuyConfirmDialogForLuaNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StoreBuyConfirmDialogForLuaNew_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function StoreBuyConfirmDialogForLuaNew_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function StoreBuyConfirmDialogForLuaNew_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function StoreBuyConfirmDialogForLuaNew_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return StoreBuyConfirmDialogForLuaNew_ui

