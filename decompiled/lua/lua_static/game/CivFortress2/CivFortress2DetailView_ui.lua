----------------------------
-- Author: Elex
-- Date: 2018-11-22 Thursday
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
local CivFortress2DetailView_ui = class("CivFortress2DetailView_ui")

--#ui propertys


--#function
function CivFortress2DetailView_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2DetailView_ui.new()
	CustomUtility:LoadUi("CivFortress2DetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortress2DetailView_ui:initLang()
end

function CivFortress2DetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2DetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortress2DetailView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function CivFortress2DetailView_ui:onPlaceButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlaceButtonClick", pSender, event)
end

function CivFortress2DetailView_ui:onMoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreButtonClick", pSender, event)
end

return CivFortress2DetailView_ui

