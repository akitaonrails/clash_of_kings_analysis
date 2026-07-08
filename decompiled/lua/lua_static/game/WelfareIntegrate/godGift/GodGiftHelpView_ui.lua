----------------------------
-- Author: Elex
-- Date: 2019-10-14 Monday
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
local GodGiftHelpView_ui = class("GodGiftHelpView_ui")

--#ui propertys


--#function
function GodGiftHelpView_ui:create(owner, viewType, paramTable)
	local ret = GodGiftHelpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GodGiftHelpView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GodGiftHelpView_ui:initLang()
end

function GodGiftHelpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GodGiftHelpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GodGiftHelpView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function GodGiftHelpView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function GodGiftHelpView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return GodGiftHelpView_ui

