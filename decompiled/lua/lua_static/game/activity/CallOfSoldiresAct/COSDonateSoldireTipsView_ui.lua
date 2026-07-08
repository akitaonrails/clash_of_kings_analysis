----------------------------
-- Author: Elex
-- Date: 2019-06-17 Monday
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
local COSDonateSoldireTipsView_ui = class("COSDonateSoldireTipsView_ui")

--#ui propertys


--#function
function COSDonateSoldireTipsView_ui:create(owner, viewType, paramTable)
	local ret = COSDonateSoldireTipsView_ui.new()
	CustomUtility:LoadUi("COSDonateSoldireTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function COSDonateSoldireTipsView_ui:initLang()
end

function COSDonateSoldireTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function COSDonateSoldireTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function COSDonateSoldireTipsView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function COSDonateSoldireTipsView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function COSDonateSoldireTipsView_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

return COSDonateSoldireTipsView_ui

