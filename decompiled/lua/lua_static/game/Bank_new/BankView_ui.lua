----------------------------
-- Author: Elex
-- Date: 2017-10-18 Wednesday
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
local BankView_ui = class("BankView_ui")

--#ui propertys


--#function
function BankView_ui:create(owner, viewType)
	local ret = BankView_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("BankMainView_Lua_1.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BankView_ui:initLang()
end

function BankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BankView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function BankView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function BankView_ui:onStoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStoreButtonClick", pSender, event)
end

function BankView_ui:onBagButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBagButtonClick", pSender, event)
end

function BankView_ui:onRecordButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRecordButtonClick", pSender, event)
end

return BankView_ui

