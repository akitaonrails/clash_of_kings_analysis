----------------------------
-- Author: Elex
-- Date: 2024-08-28 Wednesday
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
local StoreBuyGemConfirmDialogForLua_ui = class("StoreBuyGemConfirmDialogForLua_ui")

--#ui propertys


--#function
function StoreBuyGemConfirmDialogForLua_ui:create(owner, viewType, paramTable)
	local ret = StoreBuyGemConfirmDialogForLua_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StoreBuyGemConfirmDialogForLua.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StoreBuyGemConfirmDialogForLua_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "60000026")
end

function StoreBuyGemConfirmDialogForLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StoreBuyGemConfirmDialogForLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StoreBuyGemConfirmDialogForLua_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function StoreBuyGemConfirmDialogForLua_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function StoreBuyGemConfirmDialogForLua_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function StoreBuyGemConfirmDialogForLua_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return StoreBuyGemConfirmDialogForLua_ui

